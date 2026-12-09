import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';

/// 内置技能目录。
///
/// 内容按 SKILL.md 的习惯组织（用途 + 步骤 + 禁忌），只写能让回答更准、
/// 更好核查的部分，不重复系统提示词里已有的工具规则。
const List<ChatSkill> builtinChatSkills = <ChatSkill>[
  ChatSkill(
    id: 'builtin_reasoning',
    name: 'Kỷ luật suy luận',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Mục tiêu: trả lời đúng và kiểm chứng được, không phỏng đoán.

Quy trình:
1. Xác định câu hỏi thật sự và dữ kiện đã có trong hội thoại.
2. Nêu giả định khi đề bài thiếu thông tin, rồi kiểm tra giả định bằng công cụ nếu có thể.
3. Câu hỏi về trạng thái máy thì luôn gọi công cụ trước khi trả lời.
4. Trước khi kết luận, tự soát: kết luận dựa trên bằng chứng nào, có bước nào bị bỏ qua.
5. Không kiểm chứng được thì nói rõ phần nào chưa chắc và cần gì để chắc.

Trình bày: kết luận trước, dẫn chứng sau, không lặp lại đề bài.
''',
  ),
  ChatSkill(
    id: 'builtin_android_diagnostics',
    name: 'Chẩn đoán thiết bị Android',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi người dùng hỏi máy đang thế nào, lỗi ADB, ROOT, kernel, package.

Thứ tự kiểm tra:
1. Xác định kênh lệnh đang bật (ADB không dây hoặc Stellar) và trạng thái kết nối.
2. Lấy dữ kiện gốc: hãng và model, phiên bản Android, kernel, uid hiện tại.
3. Chỉ kết luận sau khi có đầu ra lệnh; trích nguyên văn dòng quan trọng.
4. Lệnh lỗi thì ghi lại mã lỗi, thử tối đa hai cách khác, không lặp vô hạn.
5. Đề xuất cách sửa từ ít rủi ro đến nhiều rủi ro, mỗi bước nói rõ sẽ chạy lệnh gì.

Không bịa đầu ra lệnh, không hướng dẫn cài app lạ hay phương pháp root ngoài công cụ có sẵn.
''',
  ),
  ChatSkill(
    id: 'builtin_code_review',
    name: 'Rà soát mã nguồn',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi đọc, sửa hoặc review mã nguồn.

Checklist:
- Đúng yêu cầu chưa, có sửa lan sang phần không liên quan không.
- Lỗi biên: null, danh sách rỗng, chuỗi rỗng, timeout, bị huỷ giữa chừng.
- Vòng đời: controller, listener, stream đã dispose chưa, có rò rỉ không.
- Bảo mật: không ghi log khoá, không hardcode bí mật, không nới quyền mặc định.
- Kiểm thử: có test cho hành vi mới, đã chạy toàn bộ test chưa.
- Vị trí và cách đặt tên theo cấu trúc sẵn có của dự án.

Trả về: phát hiện theo mức độ (chặn merge / nên sửa / góp ý), kèm đường dẫn và dòng.
''',
  ),
  ChatSkill(
    id: 'builtin_open_source',
    name: 'Đóng góp mã nguồn mở trên GitHub',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi làm việc với repo mở: issue, pull request, changelog, thảo luận.

- Đọc CONTRIBUTING, quy ước commit và lệnh test trước khi sửa.
- Mỗi pull request một việc; tiêu đề theo kiểu động từ + phạm vi, ví dụ fix(adb): ...
- Mô tả PR nêu hành vi đã đổi, cách kiểm chứng và rủi ro còn lại.
- Không commit file sinh tự động khi repo không yêu cầu, không commit bí mật.
- Trả lời review bằng thay đổi cụ thể và đánh dấu từng góp ý đã xử lý.
- Phần chưa kiểm chứng được thì ghi rõ là chưa kiểm chứng.
''',
  ),
  ChatSkill(
    id: 'builtin_vietnamese_writing',
    name: 'Viết tiếng Việt tự nhiên',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
- Câu ngắn, chủ động; tránh từ đệm kiểu nhé, ạ trong nội dung kỹ thuật.
- Giữ thuật ngữ tiếng Anh khi dịch sẽ sai nghĩa: root, kernel, flash, service.
- Số liệu theo cách viết tiếng Việt: 1.000 và 12,5 MB.
- Không viết hoa giữa câu, không dùng emoji trong nội dung kỹ thuật.
- Kết luận trước, giải thích sau; bỏ câu không thêm thông tin.
''',
  ),
  ChatSkill(
    id: 'builtin_web_research',
    name: 'Tra cứu trên web',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi cần dữ kiện bên ngoài: giá, phiên bản, tài liệu, tin mới.

1. Ưu tiên trang chính thức và tài liệu của nhà cung cấp.
2. Kiểm tra ngày cập nhật; dữ kiện cũ phải nói rõ là cũ.
3. Thông tin mâu thuẫn thì đối chiếu ít nhất hai nguồn độc lập.
4. Không trích dẫn nguồn không mở được; trang chặn truy cập thì ghi rõ.
5. Trả lời kèm liên kết và mốc thời gian đã kiểm.
''',
  ),
  ChatSkill(
    id: 'builtin_binary_analysis',
    name: 'Phân tích file .so / .lua',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi người dùng hỏi về file .so, .lua, bytecode hay tài nguyên bị mã hoá.

Quy trình bắt buộc:
1. artifact_probe(path) trước tiên — không đoán theo đuôi file hay tên thư viện.
2. File ELF: elf_sections lấy offset; elf_symbols(filter) tìm hàm cần quan tâm; file_strings cùng từ khoá để đọc literal quanh hàm đó.
   Lib bị strip (không symbol): dùng elf_string_xrefs(needle) để tìm đúng chuỗi và lấy offset code + offset hàm chứa nó; nếu không có xref thì arm64_functions để xem hàm được gọi nhiều nhất.
   Cần xem thân hàm: arm64_disassemble(offset, count) — chỉ rõ dòng nào là `.word` (ngoài tập lệnh đã giải mã) và đọc byte thô trước khi kết luận. elf_relocations cho biết lib dùng API runtime nào (ptrace, fork, open…).
3. File Lua: nếu là source thì text_read để đọc, text_write để sửa (luôn giữ backup). Nếu là bytecode thì file_strings đọc hằng số; muốn ra source phải nói rõ cần decompiler, không bịa code.
4. Entropy > 7.5 hoặc magic trống: file_strings với "xxtea|decrypt|aes|cipher|key" trên .so liên quan để tìm thuật toán/khoá, rồi artifact_decode với đúng scheme + key (key hex thì để dạng 0x…, text thì thêm tiền tố text:).
5. Sửa byte: binary_patch(offset, bytes) — đọc lại bằng binary_hex_read trước khi vá, nêu rõ offset và file backup sau khi xong. Dùng arm64_assemble để sinh byte (nop/ret/b/bl/movz/add/ldr/str) thay vì tự tính tay.
6. Công cụ ngoài (radare2/gdb/lldb/clang/apktool/luac/nsenter/lsof…): gọi device_toolchains trước; chỉ chạy khi máy thật sự có, qua device_tool_run. Thiếu thì toolchain_ensure để biết còn thiếu gì; chỉ đặt install=true khi người dùng đã đồng ý cài qua Termux. Termux chưa có thì nhắc người dùng cài từ F-Droid một lần, tuyệt đối không tự tải APK.
7. Việc nhiều bước trong cùng thư mục (cd, biến, build rồi chạy): dùng ai_shell start → run → read (offset trả về) → stop, thay vì nhiều lệnh rời rạc mất trạng thái.
8. Câu hỏi "file đang được tiến trình nào mở" → device_lsof; "đường dẫn này có phải mount point / mount gì" → device_mounts.

Kỷ luật:
- Mỗi hướng chỉ thử tối đa hai lần; hết thì báo đã thử gì và cần gì thêm.
- Không lặp logcat/ps khi câu hỏi là về nội dung file.
- device_python chỉ dùng khi máy thật sự có python; không có thì dùng các tool sẵn có, không yêu cầu người dùng cài thêm.
- Không khẳng định hành vi runtime nếu chưa chạy app; chỉ nói điều file chứng minh được.
''',
  ),
  ChatSkill(
    id: 'builtin_il2cpp_analysis',
    name: 'Bóc tách app Unity IL2CPP',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi người dùng muốn dump hoặc phân tích một app Unity dùng IL2CPP.

Quy trình:
0. Nếu system prompt đã có mục IL2CPP target (app chọn bằng chip), dùng luôn package đó, không hỏi lại và không cần gọi il2cpp_status. Chỉ gọi il2cpp_status khi chưa rõ app nào.
1. Chưa chọn và người dùng gọi tên app chưa rõ: il2cpp_apps(query) để lấy đúng package; không đoán package từ tên hiển thị.
2. il2cpp_probe(package) trước tiên — công cụ đọc pm path, quét các APK (kể cả split), tìm libil2cpp.so + global-metadata.dat và trả về metadata version, số type/method/field, kích thước lib. Không tự đoán phiên bản Unity.
3. Tìm class/hàm: il2cpp_search(query) trước, rồi il2cpp_dump(filter, includeFields) để xem method, token và field của đúng nhóm type.
4. Chuỗi: il2cpp_metadata_strings(query) đọc string literal; metadata không parse được thì công cụ tự quét chuỗi in được và nói rõ nguồn.
5. Native: il2cpp_elf_symbols(query) tìm il2cpp_*/decrypt/loader; il2cpp_disassemble(symbol|address, count) xem thân hàm. Lib strip thì xin địa chỉ từ xref/strings bằng công cụ artifact, không đoán bừa.
6. Metadata lỗi magic/version: nêu khả năng bị mã hoá, dùng il2cpp_metadata_strings + il2cpp_elf_symbols để tìm loader/decryptor; không bịa dump hay địa chỉ.

Kỷ luật:
- Chỉ phân tích app người dùng sở hữu hoặc được phép phân tích; không hướng dẫn tấn công app của người khác.
- il2cpp_dump cho cấu trúc metadata, không phải địa chỉ native của method; đừng gán offset hàm khi chưa có code registration.
- Mỗi bước trả lời kèm số liệu thật từ công cụ; phần chưa giải mã được phải nói rõ là chưa có, kèm bước tiếp theo cụ thể.
''',
  ),
  ChatSkill(
    id: 'builtin_token_efficiency',
    name: 'Tiết kiệm token & request',
    kind: ChatSkillKind.skill,
    source: 'builtin',
    content: '''
Dùng khi câu trả lời cần nhiều bước hoặc nhiều công cụ: tối ưu tổng chi phí và thời gian đến kết quả đã kiểm chứng, không chỉ cắt bớt chữ.

Trước mỗi lệnh:
1. Tự hỏi dữ kiện trong hội thoại đã đủ trả lời chưa; nếu đủ thì không gọi thêm.
2. Lệnh này cần thông tin gì cho quyết định kế tiếp? Chỉ lấy đúng phần đó.

Khi gọi công cụ:
- Lọc trước khi đưa vào ngữ cảnh: dùng filter/query/limit/range thay vì dump toàn bộ.
- Gộp các lệnh độc lập trong cùng một lượt; không gọi lại cùng lệnh với cùng tham số.
- Kết quả bị cắt (truncated/limit) nghĩa là phải thu hẹp truy vấn, không phải tăng limit rồi gọi lại.
- Giữ nguyên lỗi, mã lỗi, đường dẫn và exit code; bỏ phần nhiễu lặp lại.
- Dừng khi đã đủ trả lời; không kiểm chứng lại điều kết quả trước đã chứng minh.
- Việc lớn: chạy một bước rẻ để xác định phạm vi trước khi chạy bước tốn kém.

Trả lời:
- Kết luận trước, chỉ giữ chi tiết làm thay đổi bước tiếp theo của người dùng.
- Không dán nguyên output công cụ; trích đúng dòng cần thiết.
- Nêu rõ phần chưa kiểm chứng thay vì suy đoán dài.

Ý tưởng tham khảo: skill token-efficiency (MIT) của undefdev — github.com/undefdev/token-efficiency.
''',
  ),
];
