package org.supass.ai_su_pass.core.adb

import android.os.SystemClock
import android.util.Log
import io.github.muntashirakon.adb.AdbStream
import org.supass.ai_su_pass.core.shell.ShellChannel
import org.supass.ai_su_pass.core.shell.ShellProtocol
import org.supass.ai_su_pass.core.shell.ShellResult
import org.supass.ai_su_pass.core.shell.ShellStatus
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.net.InetSocketAddress
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicReference

internal class AdbShellChannel(
    private val manager: AdbConnectionManager,
    private val history: AdbPairingHistory,
) : ShellChannel {

    override val source: String get() = SOURCE

    /** 连接建立时探测一次身份并缓存；[uid] 本身不再执行命令。 */
    @Volatile
    private var identity: Long = UNKNOWN_UID

    /** 最近一次配对/连接失败的原因类名，供上层写证据。 */
    @Volatile
    var lastError: String? = null
        private set

    /**
     * 正在跑的一次性 [exec] 数量。
     *
     * 只服务一个判断——[probe] 在命令执行中要让路：那条命令的读写本身就是链路
     * 活着的证据，此时插一条探测只会两边抢时间。
     *
     * 流式会话（[ExecJob]，终端）**不**计入这里：pty 会话可以挂很久，而它的读
     * 线程卡在 `read` 上时，连接早就半死了也收不到任何事件。把长会话当作「链路
     * 活着」的证据，等于让心跳永远失效，症状是界面显示已连接、每条命令都报
     * 「通道未连接」。
     */
    private val activeExecs = AtomicInteger(0)

    /** 建链串行化：exec 的自愈与看门狗的心跳可能同时触发重连。 */
    private val relinkLock = Any()

    /** 最近一次自愈重连的时间与结果，用来给连续失败加冷却。 */
    @Volatile
    private var lastRelinkAt = 0L

    @Volatile
    private var lastRelinkFailed = false

    /** 登记一条即将执行的一次性命令；返回撤销句柄，重复调用只生效一次。 */
    fun trackExec(): () -> Unit {
        activeExecs.incrementAndGet()
        val released = AtomicBoolean(false)
        return {
            if (released.compareAndSet(false, true)) activeExecs.decrementAndGet()
        }
    }

    /**
     * 真的跑一条命令来确认链路可用。
     *
     * [status] 只读本端 socket 的状态，对端已经消失的半开连接照样是 `READY`；
     * 换 Wi-Fi、锁屏省电、进程被系统冻结之后，最常见的失败形态就是这条「看起来
     * 还连着、发出去没有回音」。这里发一条 `true`，拿不到退出帧就当场把这根
     * 已经死掉的连接丢掉，让下一次 [exec] 重新建链。
     */
    fun probe(timeoutMs: Long = PROBE_TIMEOUT_MS): Boolean {
        // 有一次性命令正在跑就不探：那条流的读写本身就是心跳。
        // 流式会话不在此列，见 [activeExecs] 的说明。
        if (activeExecs.get() > 0) return true
        if (status() != ShellStatus.READY) return false
        if (attemptProbe(timeoutMs)) return true
        // 单次失败可能只是设备忙：再用更宽的窗口确认一次，别把好连接判死。
        if (attemptProbe(PROBE_RETRY_TIMEOUT_MS)) return true
        if (activeExecs.get() > 0) return true
        Log.w(TAG, "probe failed twice, treating the link as dead")
        dropStaleLink()
        return false
    }

    /** 发一条 `true` 验证链路；退出码为 0 才算可用。 */
    private fun attemptProbe(timeoutMs: Long): Boolean {
        val attempt = execOnce("true", timeoutMs, null)
        if (attempt.result.exitCode == 0) return true
        Log.w(
            TAG,
            "probe attempt failed exit=${attempt.result.exitCode} " +
                "streamOpened=${attempt.streamOpened} " +
                "err='${attempt.result.stderr.take(LOG_SNIPPET)}'",
        )
        return false
    }

    /** 链路可用就返回 true，否则先悄悄重建一次——不配对、不弹通知。 */
    fun ensureLinked(budgetMs: Long = DISCOVERY_TIMEOUT_MS): Boolean {
        if (probe(PROBE_TIMEOUT_MS)) return true
        return relinkWithCooldown(budgetMs)
    }

    /**
     * 带冷却的自愈重连。
     *
     * 链路断着的时候，提权预检、聊天工具、终端会连着发好几条命令；每条都独立
     * 去重建一次链路，就会把「掉线」拖成「卡半分钟没反应」。一分钟内的连续失败
     * 只保留一次真正的尝试，其余直接失败返回，让上层立刻看到「没连上」。
     */
    private fun relinkWithCooldown(budgetMs: Long): Boolean {
        val now = SystemClock.elapsedRealtime()
        if (lastRelinkFailed && now - lastRelinkAt < RELINK_COOLDOWN_MS) {
            Log.d(TAG, "relink skipped: cooling down after a failed attempt")
            return false
        }
        val linked = reconnectSilently(budgetMs)
        lastRelinkAt = SystemClock.elapsedRealtime()
        lastRelinkFailed = !linked
        return linked
    }

    /**
     * 丢掉已经死掉的连接并重建。
     *
     * 必须先 [dropStaleLink]：库里的 `connect()` 在已连接时直接返回 false，
     * 不清掉旧 socket 就永远连不上新的。
     */
    private fun reconnectSilently(budgetMs: Long): Boolean = synchronized(relinkLock) {
        // 命令执行线程（exec）与心跳线程（linkExecutor）都会走到这里：
        // 库里的 connect() 不是为并发建链设计的，同一时刻只允许一轮。
        dropStaleLink()
        runCatching { connectDiscovered(budgetMs) }.getOrDefault(false)
    }

    /** 丢掉本地这根连接（磁盘凭据不动），顺带把缓存的 uid 复位。 */
    private fun dropStaleLink() {
        manager.disconnectQuietly()
        manager.releaseLinkLock()
        identity = UNKNOWN_UID
    }

    override fun status(): ShellStatus =
        if (runCatching { manager.isConnected }.getOrDefault(false)) {
            ShellStatus.READY
        } else {
            ShellStatus.NOT_CONNECTED
        }

    override val uid: Long get() = identity

    /**
     * 生成/读取磁盘上的配对密钥。
     *
     * 配对与连接复用同一套密钥，所以必须在 [pair] 之前成功；
     * 单独暴露出来是为了让失败能归到「凭据不可用」而不是笼统的配对失败。
     */
    fun prepare(): Boolean = runCatching { manager.ensureCredentials() }.getOrDefault(false)

    /** 短超时探测配对端口是否可达，避免地址填错时白等 TLS 握手超时。 */
    fun canReach(host: String, port: Int): Boolean = manager.canReach(host, port)

    /**
     * 用 mDNS 发现配对端点（`adb-tls-pairing`）。
     *
     * 供通知栏输入模式使用：用户只输 6 位码，地址与端口由系统广播自动发现，
     * 不需要从弹窗里抄 IP，也就不需要切屏。
     */
    fun discoverPairingEndpoint(timeoutMs: Long): InetSocketAddress? =
        manager.discoverPairingEndpoint(timeoutMs)

    /**
     * 启动持续发现并立刻返回句柄。
     *
     * 通知栏模式必须用这个：发现要和「等用户输码」并行，等码到再发现时系统配对
     * 对话框多半已经关闭，`_adb-tls-pairing._tcp` 已停止广播。
     */
    fun startPairingDiscovery(): PairingDiscovery = manager.startPairingDiscovery()

    /**
     * 配对：把 6 位配对码换成设备对本机公钥的信任。
     *
     * 注意配对端口与连接端口不是同一个，配对成功后还要重新发现连接端点。
     */
    fun pair(host: String, port: Int, code: String): Boolean {
        lastError = null
        return runCatching { manager.pairDevice(host, port, code) }
            .onFailure { lastError = it.javaClass.simpleName }
            .getOrDefault(false)
    }

    /**
     * 建立连接，顺序是「上次连过的地址 → mDNS 发现 → 库自带发现」。
     *
     * 为什么要记住端点：无线调试的连接端口在设备重启或重新开关无线调试之前不会变，
     * 而复用上次地址通常 1 秒内就能握手完成；交给库去发现则要等 mDNS 广播解析，
     * 1 到 15 秒不等。重连是高频动作（心跳、掉线自愈、进终端页），这里省下的是用户
     * 每次都要盯着的等待。
     */
    fun connectDiscovered(timeoutMs: Long = DISCOVERY_TIMEOUT_MS): Boolean {
        lastError = null
        // 预算是调用方的，不能自己砍死：配对刚成功那一步给的就是 15 秒，
        // 早期版本把它切成 6 秒，慢设备上 mDNS 还没解析完就被判失败。
        val budget = timeoutMs.coerceAtLeast(MIN_DISCOVERY_BUDGET_MS)
        val deadline = SystemClock.elapsedRealtime() + budget

        // 每一段都用「还剩多少」作为上限，避免三个阶段各自满额超时。
        fun remaining(): Long =
            (deadline - SystemClock.elapsedRealtime()).coerceAtLeast(MIN_PHASE_BUDGET_MS)

        // 0. 回环优先：应用和 adbd 在同一台设备上，`127.0.0.1:<连接端口>`
        //    同样能完成 TLS 握手。走通一次就把历史地址记成回环，Wi-Fi 换网、
        //    mDNS 抖动、锁屏省电都不再影响后续重连。
        if (history.hasRememberedEndpoint && tryLoopback(history.lastPort)) return true

        // 1. 上次建链成功的地址：绝大多数重连都停在这一步。
        //    先做一次短超时的 TCP 可达性探测：地址过期（换了 Wi-Fi、端口变了）时
        //    直接跳过，别让库的 15 秒连接超时白等一轮。
        if (history.hasRememberedEndpoint &&
            manager.canReach(history.lastHost, history.lastPort, REACH_TIMEOUT_MS) &&
            linkWith(history.lastHost, history.lastPort, remember = false)
        ) {
            return true
        }

        // 2. 自己发现连接端点：拿得到地址，才能把它记下来给下次用。
        val discovered = runCatching { manager.discoverConnectEndpoint(remaining()) }.getOrNull()
        if (discovered != null) {
            // 先拿同一个端口试回环：adbd 常把 TLS 服务绑在全部网卡上，
            // 成功后记住的就是回环地址，下次连 Wi-Fi 都不用等。
            if (tryLoopback(discovered.port)) return true
            if (linkWith(discovered.hostString, discovered.port, remember = true)) return true
        }

        // 3. 兜底：库自己的发现 + TLS。个别 ROM 的 NsdManager 只对库那种调用方式返回结果，
        //    走到这里说明前面的自发现没拿到端点，不能直接放弃。
        val linked = runCatching { manager.connectDiscovered(remaining()) }
            .onFailure { lastError = it.javaClass.simpleName }
            .getOrDefault(false)
        if (!linked) {
            onLinkFailure()
            return false
        }
        return afterLinked(host = "", port = 0)
    }

    /** 已知地址时直接连接（没有 mDNS）。成功则把地址记下来。 */
    fun connectDirect(host: String, port: Int): Boolean {
        lastError = null
        return linkWith(host, port, remember = true)
    }

    /**
     * 用回环地址连同一个端口。
     *
     * 先做 1 秒级 TCP 探测再握手：端口只在 Wi-Fi 网卡上监听时会立刻拒绝，
     * 不会让库的 15 秒连接超时白等一轮。
     */
    private fun tryLoopback(port: Int): Boolean {
        if (port !in 1..65535) return false
        if (!manager.canReach(LOOPBACK_HOST, port, REACH_TIMEOUT_MS)) return false
        return linkWith(LOOPBACK_HOST, port, remember = true)
    }

    /**
     * 连一个具体地址，并确认设备真的信任本机。
     *
     * 只有 TLS 通不算成功：还要能开出 shell 拿到 uid，否则后续每条命令都会失败，
     * 早失败才能让调用方换下一个地址。
     */
    private fun linkWith(host: String, port: Int, remember: Boolean): Boolean {
        val startedAt = SystemClock.elapsedRealtime()
        // 上一轮失败可能留下半开连接：库在「已连接」时直接返回 false，不清掉就永远连不上。
        // 没有连接时不动手，免得把别处刚建好的链路顺手掐掉。
        if (runCatching { manager.isConnected }.getOrDefault(false)) manager.disconnectQuietly()
        val linked = runCatching { manager.connectDevice(host, port) }
            .onFailure { lastError = it.javaClass.simpleName }
            .getOrDefault(false)
        Log.i(
            TAG,
            "linkWith $host:$port -> $linked (${SystemClock.elapsedRealtime() - startedAt}ms) " +
                "remember=$remember",
        )
        if (!linked) {
            onLinkFailure()
            return false
        }
        return afterLinked(host.takeIf { remember } ?: "", port.takeIf { remember } ?: 0)
    }

    /**
     * 建链之后的固定动作：取身份、记历史。
     *
     * 取不到身份**不拆链路**：TLS 已经建成、设备也信任本机，`id -u` 没回来多半只是
     * 设备正忙或 adbd 刚起来慢一拍。拆掉它反而把一次可用连接变成「连接失败」，
     * 真正的死活交给下一条命令与心跳去验证。
     */
    private fun afterLinked(host: String, port: Int): Boolean {
        // 链路已经可用：按住 Wi-Fi，锁屏/省电时不再把射频降档断开。
        manager.holdLinkLock()
        identity = probeIdentity()
        if (identity <= 0L) {
            Log.w(TAG, "linked but identity probe failed, keeping the link")
        }
        history.markConnected(host, port)
        return true
    }

    /** 判定是否为「设备撤销授权」；是则复位配对历史，下次必须重新配对。 */
    private fun onLinkFailure() {
        if (lastError == AdbConnectionManager.AUTH_FAILED_EXCEPTION) history.markRevoked()
    }

    /** 断开但保留磁盘凭据；下次连接会重新读密钥。 */
    fun disconnect() {
        manager.disconnectQuietly()
        manager.releaseLinkLock()
        identity = UNKNOWN_UID
    }

    /**
     * 执行一条命令，链路掉了就自己接回来。
     *
     * 三层处理，全部只在「命令确实没跑起来」时才动手：
     * 1. socket 层已经断开（[status] 非 READY）→ 先静默重连，再执行；
     * 2. 开流阶段就失败（[Attempt.streamOpened] 为 false）→ 说明这条连接已经死了，
     *    重连后**重试一次**。重试是安全的：流都没开出来，命令一个字节都没跑；
     * 3. 命令跑起来了（哪怕最后没拿到退出帧）→ 绝不重试，避免把有副作用的命令
     *    执行两遍。
     */
    override fun exec(command: String, timeoutMs: Long, stdin: ByteArray?): ShellResult {
        val release = trackExec()
        try {
            if (status() != ShellStatus.READY && !relinkWithCooldown(RECONNECT_BUDGET_MS)) {
                return notStarted("channel not ready")
            }

            val first = execOnce(command, timeoutMs, stdin)
            if (!shouldRetryAfterDrop(first, timeoutMs)) return first.result

            Log.w(
                TAG,
                "exec never opened its stream, reconnecting once " +
                    "(err='${first.result.stderr.take(LOG_SNIPPET)}')",
            )
            if (!relinkWithCooldown(RECONNECT_BUDGET_MS)) return first.result
            return execOnce(command, timeoutMs, stdin).result
        } finally {
            release()
        }
    }

    /**
     * 这一次失败是不是「连接已经死了」造成的。
     *
     * 判据要严：只有开流之前就失败（一个字节都没跑）才允许重试；超时、以及任何
     * 已经读到输出的情况一律不重试——那些情况命令已经作用到设备上了。
     */
    private fun shouldRetryAfterDrop(attempt: Attempt, timeoutMs: Long): Boolean {
        if (attempt.streamOpened) return false
        if (attempt.result.timedOut) return false
        if (attempt.result.exitCode != ShellProtocol.EXIT_NOT_STARTED) return false
        if (attempt.result.durationMs > RETRY_FAST_FAILURE_MS) return false
        // 超时预算太短时重连会把调用方本来就不宽裕的时间吃光，不值得。
        return timeoutMs == 0L || timeoutMs >= MIN_RETRY_TIMEOUT_MS
    }

    private fun notStarted(reason: String): ShellResult =
        ShellResult(ShellProtocol.EXIT_NOT_STARTED, "", reason, 0L, false)

    /** 一次执行的结果，外加「流有没有开出来」——重试判据就看它。 */
    private data class Attempt(val result: ShellResult, val streamOpened: Boolean)

    /** 执行一次，不做任何重连；重连逻辑全部收敛在 [exec]。 */
    private fun execOnce(command: String, timeoutMs: Long, stdin: ByteArray?): Attempt {
        val startedAt = SystemClock.elapsedRealtime()
        if (status() != ShellStatus.READY) {
            return Attempt(notStarted("channel not ready"), false)
        }

        val out = ByteArrayOutputStream()
        val err = ByteArrayOutputStream()
        // 还没收到 kIdExit 时为 -1；收到即写入真实退出码。
        val exitCode = AtomicInteger(ShellProtocol.EXIT_NOT_STARTED)
        val streamRef = AtomicReference<AdbStream?>(null)
        val failure = AtomicReference<String?>(null)

        val worker = Thread({
            try {
                val stream = openShellStream(command)
                streamRef.set(stream)
                // 写 stdin 单独一条线程：`AdbStream.write` 会等在写窗口上，可能长时间阻塞。
                Thread({ pumpStdin(stream, stdin) }, "adb-shell-stdin").apply {
                    isDaemon = true
                    start()
                }
                readFrames(stream, out, err, exitCode)
            } catch (t: Throwable) {
                // 超时被 close()、设备掉线、开流被拒都走这里，统一记为失败原因。
                failure.compareAndSet(null, t.javaClass.simpleName)
            } finally {
                // 关流同时负责踢醒还卡在 write 上的 stdin 线程。
                runCatching { streamRef.get()?.close() }
            }
        }, "adb-shell-exec").apply {
            isDaemon = true
            start()
        }

        worker.join(timeoutMs)
        val timedOut = worker.isAlive
        if (timedOut) {
            // 超时：先关流让读写线程退出，再收尸；不重试，避免把危险命令跑第二遍。
            runCatching { streamRef.get()?.close() }
            worker.join(STREAM_JOIN_MS)
        }

        val outText = textOf(out)
        val errText = textOf(err)
        val durationMs = SystemClock.elapsedRealtime() - startedAt

        if (timedOut) {
            return Attempt(
                ShellResult(
                    exitCode = exitCode.get(),
                    stdout = outText,
                    stderr = listOfNotNull(
                        errText.takeIf { it.isNotEmpty() },
                        "timeout ${timeoutMs}ms",
                    ).joinToString("\n"),
                    durationMs = durationMs,
                    timedOut = true,
                ),
                streamOpened = streamRef.get() != null,
            )
        }

        val code = exitCode.get()
        if (code == ShellProtocol.EXIT_NOT_STARTED) {
            // 流正常关闭却始终没收到 kIdExit：adbd 那边命令根本没跑起来（开流被拒、
            // 设备掉线、连接被掐）。这里原本完全静默，上层只看到 -1，无从判断原因。
            val notes = listOfNotNull(
                failure.get(),
                errText.takeIf { it.isNotEmpty() } ?: "exit frame missing",
            ).joinToString("\n")
            Log.w(
                TAG,
                "exec missing exit frame failure=${failure.get() ?: "-"} " +
                    "out='${outText.take(LOG_SNIPPET)}' err='${errText.take(LOG_SNIPPET)}'",
            )
            return Attempt(
                ShellResult(ShellProtocol.EXIT_NOT_STARTED, outText, notes, durationMs, false),
                streamOpened = streamRef.get() != null,
            )
        }

        return Attempt(
            ShellResult(code, outText, errText, durationMs, false),
            streamOpened = streamRef.get() != null,
        )
    }

    /**
     * 在已连接的 ADB 上开一条 shell 流（`raw`，无 pty）。
     *
     * 开流本身可能失败（对端拒绝、连接已断），调用方必须把它当成
     * 「命令没跑起来」而不是「命令跑失败」。
     */
    internal fun openShellStream(command: String): AdbStream =
        manager.openStream("${ShellProtocol.SERVICE_PREFIX}$command")

    /**
     * 在已连接的 ADB 上开一条带 pty 的 shell 流。
     *
     * 只给流式会话（[ExecJob]）用：远端 `sh` 拿到控制终端后才会自己回显、
     * 自己处理行编辑与 `^C`，页面也就不必再做一套假的。一次性 [exec] 继续走
     * [openShellStream]，因为提权流程要按分离的 stdout 文本做判定。
     */
    internal fun openPtyStream(command: String): AdbStream =
        manager.openStream("${ShellProtocol.PTY_SERVICE_PREFIX}$command")

    /**
     * 读取并解析 shell protocol v2 的帧，直到收到退出帧或流出错/关闭。
     *
     * stdout 与 stderr 必须**同时**被消费：adbd 侧两路共用一个 socket，
     * 只读一路会让另一路塞满缓冲、整条流一起卡死。
     */
    private fun readFrames(
        stream: AdbStream,
        out: ByteArrayOutputStream,
        err: ByteArrayOutputStream,
        exitCode: AtomicInteger,
    ) {
        val input: InputStream = stream.openInputStream()
        val header = ByteArray(ShellProtocol.HEADER_SIZE)
        val chunk = ByteArray(ShellProtocol.BUFFER_SIZE)

        while (true) {
            // 读到 -1 说明对端已关流；此时再读会抛 IOException，必须直接退出。
            if (!readFully(input, header, ShellProtocol.HEADER_SIZE)) return

            val id = header[0].toInt() and 0xFF
            val length = (header[1].toInt() and 0xFF) or
                ((header[2].toInt() and 0xFF) shl 8) or
                ((header[3].toInt() and 0xFF) shl 16) or
                ((header[4].toInt() and 0xFF) shl 24)
            if (length < 0 || length > ShellProtocol.MAX_FRAME_BYTES) {
                throw IOException("bad frame id=$id length=$length")
            }

            when (id) {
                ShellProtocol.ID_STDOUT, ShellProtocol.ID_STDERR -> {
                    val sink = if (id == ShellProtocol.ID_STDOUT) out else err
                    var remaining = length
                    while (remaining > 0) {
                        val want = minOf(remaining, chunk.size)
                        val read = input.read(chunk, 0, want)
                        if (read < 0) return
                        synchronized(sink) { sink.write(chunk, 0, read) }
                        remaining -= read
                    }
                }

                ShellProtocol.ID_EXIT -> {
                    // 退出帧长度是 1 字节（AOSP 客户端就是取 data()[0]），值 0..255。
                    // 被信号杀死时是 128 + signal。
                    val payload = ByteArray(length)
                    if (!readFully(input, payload, length)) return
                    if (length >= 1) exitCode.set(payload[0].toInt() and 0xFF)
                    return
                }

                else -> {
                    // 未知/本端不关心的帧（如 kIdWindowSizeChange）整体丢弃，
                    // 但必须把 payload 读掉，否则下一帧头会错位。
                    if (!skip(input, length)) return
                }
            }
        }
    }

    /**
     * 把 stdin 写进 `kIdStdin` 帧，最后统一发 `kIdCloseStdin`。
     *
     * 无论有没有 stdin 都发 EOF：否则任何读 stdin 的命令都会一直阻塞到超时，
     * 而不是像 `exec < /dev/null` 那样立刻拿到 EOF。
     */
    private fun pumpStdin(stream: AdbStream, stdin: ByteArray?) {
        try {
            val output = stream.openOutputStream()
            if (stdin != null && stdin.isNotEmpty()) {
                var offset = 0
                while (offset < stdin.size) {
                    val len = minOf(stdin.size - offset, ShellProtocol.MAX_STDIN_CHUNK)
                    val frame = ShellProtocol.buildFrame(ShellProtocol.ID_STDIN, stdin, offset, len)
                    output.write(frame, 0, frame.size)
                    offset += len
                }
            }
            val eof = ShellProtocol.buildFrame(ShellProtocol.ID_CLOSE_STDIN, null, 0, 0)
            output.write(eof, 0, eof.size)
            output.flush()
        } catch (t: Throwable) {
            // 进程已退出 / 超时关流 / 写窗口不再打开，都是正常收尾，
            // 不能覆盖读线程给出的主结果。
            Log.d(TAG, "stdin pump stopped: ${t.javaClass.simpleName}")
        }
    }

    /** 读满 [length] 字节；流提前关闭返回 false。 */
    private fun readFully(input: InputStream, buffer: ByteArray, length: Int): Boolean {
        var offset = 0
        while (offset < length) {
            val read = input.read(buffer, offset, length - offset)
            if (read < 0) return false
            offset += read
        }
        return true
    }

    /** 丢弃 [length] 字节的 payload；流提前关闭返回 false。 */
    private fun skip(input: InputStream, length: Int): Boolean {
        var remaining = length
        val scratch = ByteArray(minOf(length, ShellProtocol.BUFFER_SIZE))
        while (remaining > 0) {
            val want = minOf(remaining, scratch.size)
            val read = input.read(scratch, 0, want)
            if (read < 0) return false
            remaining -= read
        }
        return true
    }

    /** 取身份：`id -u` 是 shell 用户 2000、root 模式 0。 */
    private fun probeIdentity(): Long {
        val result = execOnce("id -u", ID_TIMEOUT_MS, null).result
        val uid = result.stdout.trim().toLongOrNull() ?: UNKNOWN_UID
        if (uid == UNKNOWN_UID) {
            // 连接已建立但取不到身份，说明 shell 流能开、命令却没回显，
            // 后续所有 exec 都会失败，这里必须留下现场。
            Log.w(
                TAG,
                "probeIdentity failed exit=${result.exitCode} " +
                    "out='${result.stdout.take(LOG_SNIPPET)}' err='${result.stderr}'",
            )
        }
        return uid
    }

    private fun textOf(sink: ByteArrayOutputStream): String =
        synchronized(sink) { String(sink.toByteArray(), Charsets.UTF_8) }

    private companion object {
        /** 与其他配对组件共用同一标签，便于一次过滤整条链路。 */
        const val TAG = "AdbShell"

        const val SOURCE = "adb"
        const val UNKNOWN_UID = -1L

        // 线格式（帧 id、长度上限、分包大小）统一在 [ShellProtocol]，
        // 一次性 exec 与流式 [ExecJob] 共用同一份，避免两边各写一份改漏。

        /** 日志里截取输出片段的长度，避免一条日志刷满屏幕。 */
        const val LOG_SNIPPET = 200
        const val STREAM_JOIN_MS = 300L
        const val ID_TIMEOUT_MS = 5_000L

        /** mDNS 发现 `adb-tls-connect` 的等待上限。 */
        const val DISCOVERY_TIMEOUT_MS = 15_000L

        /** 建链预算的下限，防止调用方传 0 或极小值把三段发现卡死。 */
        const val MIN_DISCOVERY_BUDGET_MS = 3_000L

        /** 每段发现至少留这么多，否则最后一段会被前面耗光。 */
        const val MIN_PHASE_BUDGET_MS = 1_500L

        /** 心跳探测的超时：一条 `true` 正常在几十毫秒内回来。 */
        const val PROBE_TIMEOUT_MS = 4_000L

        /** 探测失败后的确认窗口，比第一次宽。 */
        const val PROBE_RETRY_TIMEOUT_MS = 6_000L

        /** 命令执行途中静默重连的预算；只用来接回已经配对过的设备。 */
        const val RECONNECT_BUDGET_MS = 6_000L

        /** 开流失败后判定为「连接已死」的耗时上限，超过就按真超时处理。 */
        const val RETRY_FAST_FAILURE_MS = 1_500L

        /** 低于这个预算的命令不重试：重连会把调用方的时间吃光。 */
        const val MIN_RETRY_TIMEOUT_MS = 3_000L

        /** 连续自愈失败的冷却窗口，防止一串命令各等一轮重连。 */
        const val RELINK_COOLDOWN_MS = 3_000L

        /**
         * 本机回环地址。
         *
         * 无线调试的 TLS 连接端口通常也监听在全部网卡上；走回环后链路与
         * Wi-Fi 换网、休眠、mDNS 抖动解耦。端口只在 Wi-Fi 网卡上监听时，
         * 这里会快速失败并回退到发现的地址。
         */
        const val LOOPBACK_HOST = "127.0.0.1"

        /** 复用记住的地址前的可达性探测上限，过期地址要在这一步露馅。 */
        const val REACH_TIMEOUT_MS = 1_500
    }
}
