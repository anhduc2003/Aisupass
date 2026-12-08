package org.supass.ai_su_pass.core.bridge.app_catalog

import android.content.Context
import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/**
 * 已安装应用目录：包名、显示名、版本号与图标。
 *
 * 图标按需从 PackageManager 读取，列表接口不返回图片，避免一次把
 * 几十个应用的图标都塞进通道。
 */
class AppCatalogNative(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val channelName = "aisupass/app_catalog"
        private const val iconSizePx = 96
    }

    private val packageManager = context.packageManager

    fun setUp(messenger: BinaryMessenger) {
        MethodChannel(messenger, channelName).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "listApps" -> result.success(listApps())
            "icon" -> {
                val packageName = call.argument<String>("package")
                result.success(if (packageName == null) null else iconPng(packageName))
            }
            else -> result.notImplemented()
        }
    }

    private fun listApps(): List<Map<String, Any?>> {
        val apps = ArrayList<Map<String, Any?>>()
        for (info in packageManager.getInstalledPackages(0)) {
            val appInfo = info.applicationInfo ?: continue
            if ((appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0) continue
            val label = try {
                packageManager.getApplicationLabel(appInfo).toString()
            } catch (_: Throwable) {
                info.packageName
            }
            apps.add(
                mapOf(
                    "package" to info.packageName,
                    "label" to label,
                    "versionName" to (info.versionName ?: ""),
                ),
            )
        }
        apps.sortWith(compareBy(String.CASE_INSENSITIVE_ORDER) { it["label"] as String })
        return apps
    }

    private fun iconPng(packageName: String): ByteArray? = try {
        val drawable = packageManager.getApplicationIcon(packageName)
        val bitmap = drawableToBitmap(drawable)
        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        out.toByteArray()
    } catch (_: Throwable) {
        null
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable && drawable.bitmap != null) {
            return Bitmap.createScaledBitmap(drawable.bitmap, iconSizePx, iconSizePx, true)
        }
        val bitmap = Bitmap.createBitmap(iconSizePx, iconSizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }
}
