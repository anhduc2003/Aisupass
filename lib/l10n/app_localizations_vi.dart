// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'AiSuPass';

  @override
  String get homeTitle => 'Trang chủ';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsGeneralSection => 'Chung';

  @override
  String get settingsAppearanceSection => 'Giao diện';

  @override
  String get settingsAboutSection => 'Giới thiệu';

  @override
  String get settingsAboutVersionTitle => 'Phiên bản';

  @override
  String get settingsAboutWebsiteTitle => 'Trang chủ';

  @override
  String get updateCheckTitle => 'Kiểm tra cập nhật';

  @override
  String updateCurrentVersion(String version, String buildNumber) {
    return 'Phiên bản hiện tại $version ($buildNumber)';
  }

  @override
  String get updateAvailableTitle => 'Phát hiện phiên bản mới';

  @override
  String updateAvailableVersion(String version) {
    return 'Phiên bản mới $version';
  }

  @override
  String get updateNotesTitle => 'Nội dung cập nhật';

  @override
  String get updateNotesFallback => 'Chưa có ghi chú cập nhật';

  @override
  String get updateNow => 'Cập nhật ngay';

  @override
  String get updateLater => 'Để sau';

  @override
  String get updateLatest => 'Đã là phiên bản mới nhất';

  @override
  String get updateCheckFailed =>
      'Kiểm tra cập nhật thất bại, vui lòng thử lại sau';

  @override
  String get updateNotConfigured => 'Chưa cấu hình điểm cuối cập nhật';

  @override
  String get announcementTitle => 'Thông báo mới nhất';

  @override
  String get announcementClose => 'Đã hiểu';

  @override
  String get announcementTutorial => 'Xem hướng dẫn';

  @override
  String get settingsAboutRepoTitle => 'Địa chỉ mã nguồn mở';

  @override
  String get settingsAboutLicenseTitle => 'Giấy phép mã nguồn mở';

  @override
  String get settingsAboutLicenseSubtitle => 'GNU General Public License v3.0';

  @override
  String get openSourceLicensePageTitle => 'Giấy phép mã nguồn mở';

  @override
  String get licenseDocProjectTitle => 'Giấy phép dự án';

  @override
  String get licenseDocThirdPartyTitle => 'Thông báo bên thứ ba';

  @override
  String get licenseDocApacheTitle => 'Apache-2.0';

  @override
  String get licenseDocGpl2Title => 'GPL-2.0';

  @override
  String get settingsAboutThirdPartyTitle => 'Thông báo bên thứ ba';

  @override
  String get settingsAboutThirdPartySubtitle => 'Nguồn thành phần và giấy phép';

  @override
  String get openSourceLicenseLoadFailed => 'Tải nội dung giấy phép thất bại';

  @override
  String get themeModeTitle => 'Chế độ chủ đề';

  @override
  String get themeModeSystem => 'Theo hệ thống';

  @override
  String get themeModeLight => 'Sáng';

  @override
  String get themeModeDark => 'Tối';

  @override
  String get themeColorTitle => 'Màu chủ đề';

  @override
  String get aiTitle => 'AI';

  @override
  String get activated => 'Đã kích hoạt';

  @override
  String get notActivated => 'Chưa kích hoạt';

  @override
  String get rootTitle => 'ROOT';

  @override
  String get adbTitle => 'ADB';

  @override
  String get statusDetecting => 'Đang kiểm tra';

  @override
  String adbActivatedWithType(String types) {
    return 'Đã kích hoạt ($types)';
  }

  @override
  String get adbTypeWifi => 'Không dây';

  @override
  String get adbTypeUsb => 'Có dây';

  @override
  String get adbWifiOff => 'Gỡ lỗi không dây chưa bật';

  @override
  String get adbGoEnableWifi => 'Đi bật gỡ lỗi không dây';

  @override
  String get adbWifiOffHintFirst =>
      'Bật xong hãy quay lại đây nhập mã ghép nối';

  @override
  String get adbWifiOffHintPaired =>
      'Bật xong sẽ tự động kết nối lại, không cần ghép nối lại';

  @override
  String get adbReconnecting => 'Đang kết nối lại…';

  @override
  String get adbWifiDetectedConnected =>
      'Đã phát hiện gỡ lỗi không dây được bật, đã tự động kết nối';

  @override
  String get listSeparator => ', ';

  @override
  String get refreshTooltip => 'Kiểm tra lại';

  @override
  String get deviceInfoTitle => 'Thông tin thiết bị';

  @override
  String get deviceInfoCopy => 'Sao chép';

  @override
  String get deviceInfoCopied => 'Đã sao chép vào clipboard';

  @override
  String get deviceInfoUnavailable => 'Đọc thông tin thiết bị thất bại';

  @override
  String get deviceOsVersion => 'Phiên bản hệ thống';

  @override
  String get deviceApiLevel => 'API Level';

  @override
  String get deviceModel => 'Model thiết bị';

  @override
  String get deviceCpuAbi => 'Kiến trúc CPU';

  @override
  String get deviceKernelVersion => 'Phiên bản kernel';

  @override
  String get deviceSecurityPatch => 'Bản vá bảo mật Android';

  @override
  String get deviceBaseband => 'Phiên bản baseband';

  @override
  String get deviceBuildNumber => 'Số phiên bản';

  @override
  String get deviceSotaVersion => 'Phiên bản SOTA';

  @override
  String get deviceSelinux => 'SELinux';

  @override
  String get deviceAppVersion => 'Phiên bản ứng dụng';

  @override
  String get settingsAiSection => 'AI';

  @override
  String get aiConfigEntrySubtitle => 'Quản lý nhà cung cấp mô hình và API Key';

  @override
  String get aiConfigTitle => 'Cấu hình AI';

  @override
  String get aiConfigNew => 'Tạo cấu hình mới';

  @override
  String get aiConfigCurrent => 'Đang dùng';

  @override
  String get aiConfigList => 'Danh sách cấu hình';

  @override
  String get aiConfigEmpty =>
      'Chưa có cấu hình AI nào, nhấn + ở góc trên bên phải để tạo mới';

  @override
  String get aiConfigBuiltin => 'Tích hợp sẵn';

  @override
  String get aiConfigBuiltinHint =>
      'Địa chỉ dịch vụ tích hợp sẵn đã cố định, điền API Key rồi làm mới để lấy danh sách mô hình';

  @override
  String get aiConfigGetKey => 'Lấy Key';

  @override
  String get aiBuiltinGetKey => 'Lấy key chỉ với một chạm';

  @override
  String get aiBuiltinGroupUnbound => 'Nhóm: chưa gắn';

  @override
  String aiBuiltinCurrentGroup(String name) {
    return 'Nhóm: $name';
  }

  @override
  String get aiBuiltinLoginTitle => 'Đăng nhập Muxue';

  @override
  String get aiBuiltinLoginDesktopUnsupported =>
      'Trình duyệt tích hợp chỉ dùng được trên Android. Hãy đăng nhập bằng trình duyệt hệ thống, sau đó quay lại đây để nhập API Key thủ công.';

  @override
  String get aiBuiltinOpenSite => 'Mở trang đăng nhập';

  @override
  String get aiBuiltinLoginGuideTitle => 'Đăng ký hoặc đăng nhập tại đây';

  @override
  String get aiBuiltinLoginGuideBody =>
      'Email chỉ hỗ trợ QQ / Gmail / 163; cần đảm bảo tài khoản còn hạn mức; đã có tài khoản thì đăng nhập trực tiếp.';

  @override
  String get aiBuiltinLoginDetected =>
      'Đã nhận diện trạng thái đăng nhập, đang đọc danh sách nhóm';

  @override
  String get aiBuiltinCreating => 'Đang tạo khóa';

  @override
  String get aiBuiltinLoginDoneTitle => 'Đã ghi khóa vào cấu hình tích hợp sẵn';

  @override
  String get aiBuiltinLoginFailedTitle => 'Thao tác chưa hoàn tất';

  @override
  String get aiBuiltinLoginLoadFailed => 'Tải trang thất bại';

  @override
  String get aiBuiltinLoginLoadTimeout =>
      'Tải trang quá thời gian, hãy kiểm tra mạng rồi thử lại';

  @override
  String get aiBuiltinRetry => 'Thử lại';

  @override
  String get aiBuiltinReload => 'Tải lại trang';

  @override
  String get aiBuiltinCancel => 'Hủy';

  @override
  String get aiBuiltinContinue => 'Tiếp tục';

  @override
  String get aiBuiltinPlatformTitle => 'Chọn nhà sản xuất mô hình';

  @override
  String get aiBuiltinPlatformSearchHint => 'Tìm nhà sản xuất';

  @override
  String get aiBuiltinPlatformEmpty =>
      'Chưa có nhà sản xuất nào để chọn, bạn có thể tự điền Key';

  @override
  String aiBuiltinPlatformMeta(int groups, int models) {
    return '$groups nhóm · $models mô hình';
  }

  @override
  String get aiBuiltinGroupTitle => 'Chọn nhóm';

  @override
  String get aiBuiltinGroupSearchHint => 'Tìm nhóm';

  @override
  String get aiBuiltinGroupEmpty =>
      'Chưa có nhóm nào để chọn, hãy quay lại chọn nhà sản xuất khác';

  @override
  String get aiBuiltinMonitorHint =>
      'Độ ổn định giữa các nhóm khác nhau khá nhiều, nên xem trạng thái kênh trước và chọn nhóm có nhiều node xanh (trực tuyến) nhất.';

  @override
  String get aiBuiltinMonitorOpen => 'Xem trạng thái kênh';

  @override
  String get aiBuiltinGroupExclusive => 'Độc quyền';

  @override
  String aiBuiltinGroupMeta(String rate, int count) {
    return 'Hệ số x$rate · $count mô hình';
  }

  @override
  String get aiBuiltinModelTitle => 'Chọn mô hình';

  @override
  String get aiBuiltinModelSearchHint => 'Tìm mô hình';

  @override
  String get aiBuiltinModelEmpty =>
      'Nhóm này chưa có mô hình nào, hãy quay lại chọn nhóm khác';

  @override
  String get aiBuiltinCopyKey => 'Sao chép khóa';

  @override
  String get aiBuiltinKeyCopied => 'Đã sao chép khóa';

  @override
  String get aiBuiltinFinish => 'Hoàn tất';

  @override
  String get aiBuiltinCreateInWeb => 'Tự tạo thủ công trên trang web';

  @override
  String get aiBuiltinWalletTitle => 'Hạn mức tài khoản';

  @override
  String get aiBuiltinWalletBalance => 'Hạn mức hiện tại';

  @override
  String get aiBuiltinWalletLow =>
      'Hạn mức đang thấp, nên nạp thêm sớm, nếu không các lượt gọi sẽ sớm thất bại.';

  @override
  String get aiBuiltinWalletGetCredit => 'Lấy hạn mức';

  @override
  String get aiBuiltinWalletRedeem => 'Đổi mã';

  @override
  String get aiBuiltinWalletRefresh => 'Làm mới hạn mức';

  @override
  String get aiBuiltinWalletFailed => 'Lấy hạn mức thất bại';

  @override
  String get aiBuiltinWalletRelogin => 'Đăng nhập lại';

  @override
  String get aiBuiltinWalletRedeemTitle => 'Đổi mã';

  @override
  String get aiBuiltinWalletRedeemHint => 'Nhập mã đổi thưởng';

  @override
  String get aiBuiltinWalletRedeemConfirm => 'Đổi';

  @override
  String get aiBuiltinWalletRedeemSuccess =>
      'Đổi mã thành công, hạn mức đã được làm mới';

  @override
  String aiBuiltinWalletRedeemFailed(String message) {
    return 'Đổi mã thất bại: $message';
  }

  @override
  String get aiBuiltinChangeGroup => 'Đổi nhóm';

  @override
  String get aiBuiltinChangeGroupNoKey => 'Hãy lấy Key trước rồi mới đổi nhóm';

  @override
  String aiBuiltinChangeGroupSuccess(String name) {
    return 'Đã chuyển sang $name';
  }

  @override
  String aiBuiltinChangeGroupNeedModel(String name) {
    return 'Đã chuyển sang $name, hãy chọn lại mô hình';
  }

  @override
  String aiBuiltinChangeGroupFailed(String message) {
    return 'Đổi nhóm thất bại: $message';
  }

  @override
  String get aiKeyFormatTitle => 'Định dạng khóa có thể không đúng';

  @override
  String get aiKeyFormatBody =>
      'Key bạn điền không bắt đầu bằng sk-, có thể không gọi được bình thường. Nên dùng tính năng lấy key một chạm của Muxue AI thay vì tự tìm khóa.';

  @override
  String get aiKeyFormatGoBuiltin => 'Đến trang cấu hình Muxue AI';

  @override
  String get aiKeyFormatSkip => 'Không cần';

  @override
  String get aiProbeNotOkTitle => 'Phát hiện mã trạng thái không phải 200';

  @override
  String aiProbeNotOkBody(int code) {
    return 'Lần kiểm tra này trả về mã trạng thái $code, kênh của nhóm hiện tại có thể đang gặp sự cố. Bạn có muốn xem trạng thái kênh không?';
  }

  @override
  String get aiProbeSaveAnyway => 'Vẫn lưu';

  @override
  String get aiConfigUse => 'Chuyển dùng';

  @override
  String get aiConfigSwitched => 'Đã chuyển cấu hình';

  @override
  String get aiConfigDelete => 'Xóa';

  @override
  String aiConfigDeleteConfirm(String name) {
    return 'Xác nhận xóa cấu hình “$name”?';
  }

  @override
  String get aiConfigDeleted => 'Đã xóa cấu hình';

  @override
  String get aiConfigEditTitle => 'Sửa cấu hình';

  @override
  String get aiDelete => 'Xóa';

  @override
  String get aiCancel => 'Hủy';

  @override
  String get aiReset => 'Đặt lại';

  @override
  String get aiApiKeyMissing => 'Chưa cấu hình API Key';

  @override
  String get aiModelUnset => 'Chưa chọn mô hình';

  @override
  String get aiConnectionSection => 'Kết nối dịch vụ';

  @override
  String get aiConfigName => 'Tên cấu hình';

  @override
  String get aiConfigNameHint => 'Ví dụ: DeepSeek chính';

  @override
  String get aiBaseUrl => 'Địa chỉ API';

  @override
  String get aiBaseUrlHint => 'https://api.deepseek.com/v1';

  @override
  String get aiApiKey => 'API Key';

  @override
  String get aiApiKeyHint => 'sk-...';

  @override
  String get aiApiType => 'Loại giao thức';

  @override
  String get aiModelName => 'Mô hình';

  @override
  String get aiModelHint => 'Lấy danh sách mô hình trước';

  @override
  String get aiModelRequired => 'Hãy lấy danh sách mô hình trước';

  @override
  String get aiModelPickHint => 'Hãy chọn một mô hình từ danh sách đã lấy';

  @override
  String get aiModelSelect => 'Chọn mô hình';

  @override
  String get aiModelSearch => 'Tìm mô hình';

  @override
  String get aiModelEmpty => 'Không có mô hình nào khớp';

  @override
  String get aiModelLoad => 'Lấy mô hình';

  @override
  String aiModelLoadFailed(String message) {
    return 'Lấy mô hình thất bại: $message';
  }

  @override
  String get aiAdvancedSection => 'Cài đặt nâng cao';

  @override
  String get aiAdvancedHint =>
      'Số token đầu ra tối đa và nhiệt độ; để trống sẽ dùng giá trị mặc định của máy chủ';

  @override
  String get aiMaxTokens => 'Số token đầu ra tối đa';

  @override
  String get aiMaxTokensHint => 'Để trống để dùng giá trị mặc định';

  @override
  String get aiTemperature => 'Nhiệt độ';

  @override
  String get aiTemperatureHint => '0 - 2, để trống để dùng giá trị mặc định';

  @override
  String get aiConnIdle => 'Sẽ tự động xác minh kết nối trước khi lưu';

  @override
  String get aiConnTesting => 'Đang xác minh kết nối…';

  @override
  String aiConnOk(int count) {
    return 'Kết nối bình thường, có $count mô hình khả dụng';
  }

  @override
  String aiConnFailed(String message) {
    return 'Kết nối thất bại: $message';
  }

  @override
  String get aiSave => 'Lưu';

  @override
  String get aiSaveSuccess => 'Đã lưu cấu hình';

  @override
  String aiSaveFailed(String message) {
    return 'Lưu thất bại: $message';
  }

  @override
  String get aiFieldRequired => 'Mục này không được để trống';

  @override
  String get aiInvalidUrl =>
      'Vui lòng nhập địa chỉ bắt đầu bằng http:// hoặc https://';

  @override
  String get aiTestTitle => 'Kiểm tra';

  @override
  String get aiTestHint =>
      'Gửi một tin nhắn thử nghiệm, xem kết quả trả về dạng stream từ máy chủ.';

  @override
  String get aiTestMessageLabel => 'Tin nhắn thử nghiệm';

  @override
  String get aiTestMessageDefault => 'Hi';

  @override
  String get aiTestSend => 'Gửi';

  @override
  String get aiTestStateStreaming => 'Đang chạy';

  @override
  String get aiTestStateSuccess => 'Thành công';

  @override
  String get aiTestStateFailed => 'Thất bại';

  @override
  String get aiTestStateUnknown => 'Không phản hồi';

  @override
  String get aiTestDuration => 'Thời gian';

  @override
  String get aiTestReply => 'Phản hồi';

  @override
  String get aiTestError => 'Lỗi';

  @override
  String get aiTestRaw => 'Kết quả gốc';

  @override
  String get aiTestCopy => 'Sao chép';

  @override
  String get aiTestCopied => 'Đã sao chép vào clipboard';

  @override
  String get aiTestNoKey => 'Vui lòng điền API Key trước';

  @override
  String get aiTestNoModel => 'Vui lòng chọn mô hình trước';

  @override
  String get aiTestChunks => 'đoạn';

  @override
  String get aiTestFirstToken => 'token đầu tiên';

  @override
  String get aiTestNotStreamed => 'không stream';

  @override
  String aiErrorAuth(int code) {
    return 'API Key không hợp lệ hoặc không đủ quyền (HTTP $code)';
  }

  @override
  String get aiErrorNotFound =>
      'Địa chỉ giao diện không tồn tại, hãy kiểm tra lại địa chỉ API (HTTP 404)';

  @override
  String aiErrorHttp(int code, String message) {
    return 'Yêu cầu thất bại (HTTP $code): $message';
  }

  @override
  String aiErrorNetwork(String message) {
    return 'Yêu cầu mạng thất bại: $message';
  }

  @override
  String get chatTitle => 'Trò chuyện';

  @override
  String get chatInputHint =>
      'Mô tả tình trạng thiết bị của bạn, hoặc hỏi trực tiếp';

  @override
  String get chatSend => 'Gửi';

  @override
  String get chatStop => 'Dừng';

  @override
  String get chatNewSession => 'Cuộc trò chuyện mới';

  @override
  String get chatReasoning => 'Quá trình suy luận';

  @override
  String get chatThinking => 'Đang suy nghĩ…';

  @override
  String get chatThought => 'Đã suy luận xong';

  @override
  String get chatToolRunning => 'Đang chạy';

  @override
  String get chatToolSucceeded => 'Hoàn tất';

  @override
  String get chatToolFailed => 'Thực thi thất bại';

  @override
  String get chatToolArguments => 'Tham số';

  @override
  String get chatToolResult => 'Kết quả';

  @override
  String get chatCopied => 'Đã sao chép vào clipboard';

  @override
  String get chatNoticeAwaitingUser =>
      'Đang chờ bạn hoàn tất thao tác phía trên, sau đó sẽ tự động tiếp tục';

  @override
  String get chatNoticeEmptyReply => 'Mô hình không trả về nội dung';

  @override
  String get chatNoticeToolLimit =>
      'Đã đạt giới hạn công cụ cho tin nhắn này; gửi thêm một tin để tiếp tục';

  @override
  String get chatIssueNoConfig => 'Vui lòng cấu hình AI trước';

  @override
  String get chatErrorGoConfig => 'Mở cấu hình AI';

  @override
  String get chatErrorShowRaw => 'Xem phản hồi thô';

  @override
  String get chatErrorHideRaw => 'Ẩn phản hồi thô';

  @override
  String get chatEmptyTitle => 'AISUPASS';

  @override
  String get chatEmptyHint =>
      'Nêu nhu cầu của bạn, tôi sẽ đưa ra phương án leo thang đặc quyền tốt nhất';

  @override
  String get chatSuggestionRom => 'Tìm gói ROM cho máy của tôi';

  @override
  String get chatSuggestionEscalation =>
      'Phân tích phương án leo thang đặc quyền cho máy của tôi';

  @override
  String get chatSuggestionSupport => 'Nhận hỗ trợ kỹ thuật';

  @override
  String get chatSessions => 'Cuộc trò chuyện';

  @override
  String get chatSessionEmpty => 'Chưa có cuộc trò chuyện nào';

  @override
  String get chatGenerating => 'Đang tạo…';

  @override
  String chatSessionReady(String title) {
    return '“$title” đã tạo xong';
  }

  @override
  String get chatUntitled => 'Chưa đặt tên';

  @override
  String get chatRename => 'Đổi tên';

  @override
  String get chatRenameHint => 'Nhập tên cuộc trò chuyện';

  @override
  String get chatDeleteSession => 'Xóa cuộc trò chuyện';

  @override
  String chatDeleteConfirm(String title) {
    return 'Không thể khôi phục sau khi xóa. Xóa “$title”?';
  }

  @override
  String get chatJustNow => 'Vừa xong';

  @override
  String chatMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String chatHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String chatDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String chatToolGroupSummary(int count) {
    return 'Đã thực thi $count công cụ';
  }

  @override
  String chatToolMoreLines(int count) {
    return 'Mở rộng toàn bộ $count dòng';
  }

  @override
  String get chatToolCollapse => 'Thu gọn';

  @override
  String get chatCodeLabel => 'Mã';

  @override
  String get chatCodeExpand => 'Xem toàn bộ';

  @override
  String chatCodeLines(int lines) {
    return '$lines dòng';
  }

  @override
  String get chatImageLabel => 'Hình ảnh';

  @override
  String get chatToolReadDevice => 'Đọc thông tin thiết bị';

  @override
  String get chatToolCheckRoot => 'Kiểm tra trạng thái ROOT';

  @override
  String get chatToolCheckAdb => 'Kiểm tra trạng thái ADB';

  @override
  String get chatToolExecAdbShell => 'Chạy lệnh adb shell';

  @override
  String get chatToolRequestAdbPairing => 'Yêu cầu ghép nối gỡ lỗi không dây';

  @override
  String get chatToolReadStellarStatus => 'Truy vấn trạng thái dịch vụ Stellar';

  @override
  String get chatToolExecStellarShell => 'Chạy lệnh Stellar';

  @override
  String get chatToolWebSearch => 'Tìm kiếm trên mạng';

  @override
  String get chatToolCoolapkLogin => 'Kiểm tra đăng nhập Coolapk';

  @override
  String get chatToolCoolapkSearch => 'Tìm kiếm Coolapk';

  @override
  String get chatToolCoolapkFeedDetail => 'Đọc nội dung bài viết Coolapk';

  @override
  String get chatToolCoolapkFeedAllReplies => 'Đọc toàn bộ bình luận Coolapk';

  @override
  String get chatToolCoolapkOfferDownload => 'Cung cấp liên kết tải Coolapk';

  @override
  String get chatCoolapkNoReplies => 'Bài viết này chưa có bình luận';

  @override
  String get chatCoolapkNoRepliesHint =>
      'API bình luận không trả về nội dung, bạn có thể mở bài viết gốc để xem có phản hồi mới không.';

  @override
  String get chatCoolapkOpenPost => 'Mở Coolapk để xem';

  @override
  String get chatCoolapkOpenFailed =>
      'Chưa cài Coolapk hoặc mở thất bại, đã sao chép liên kết';

  @override
  String get chatCoolapkCaptchaTitle => 'Coolapk yêu cầu xác minh người dùng';

  @override
  String get chatCoolapkCaptchaHint =>
      'Coolapk đã thêm xác minh người dùng cho API nội dung bài viết; chỉ cần vượt qua một lần là đọc được bình thường cả nội dung lẫn bình luận.';

  @override
  String get chatCoolapkCaptchaAction => 'Xác minh ngay';

  @override
  String get chatCoolapkCaptchaPassedTitle => 'Đã vượt qua xác minh người dùng';

  @override
  String get chatCoolapkCaptchaPassedHint =>
      'Đang tiếp tục đọc nội dung bài viết, không cần thao tác thêm.';

  @override
  String get chatCoolapkCaptchaPassedAction => 'Đã xác minh';

  @override
  String chatCoolapkRomFound(int count) {
    return 'Tìm thấy $count địa chỉ tải';
  }

  @override
  String get chatCoolapkDownloadFailed =>
      'Không mở trực tiếp được, đã sao chép liên kết';

  @override
  String get chatCoolapkLoginRequiredTitle => 'Cần đăng nhập Coolapk';

  @override
  String get chatCoolapkLoginRequiredHint =>
      'Nội dung này phải đăng nhập mới đọc được, đăng nhập xong bạn có thể bảo tôi thử lại.';

  @override
  String get chatCoolapkLoginAction => 'Đăng nhập Coolapk';

  @override
  String get coolapkLoginTitle => 'Đăng nhập Coolapk';

  @override
  String get coolapkLoginHint =>
      'Sau khi đăng nhập thành công, token sẽ tự động được đọc; nếu không có phản hồi, hãy bấm nút bên dưới để đọc thủ công.';

  @override
  String get coolapkLoginThirdPartyHint =>
      'Đăng nhập bằng WeChat hoặc Weibo sẽ chuyển sang ứng dụng tương ứng để cấp quyền, xong hãy quay lại đây; nếu không chuyển được, hãy dùng số điện thoại hoặc mật khẩu để đăng nhập.';

  @override
  String get coolapkLoginNotDetected =>
      'Không phát hiện trạng thái đăng nhập hợp lệ, hãy hoàn tất đăng nhập rồi thử lại';

  @override
  String get coolapkLoginCaptureAction => 'Tôi đã đăng nhập, đọc token';

  @override
  String get coolapkLoginClearCookie => 'Xóa cookie đăng nhập';

  @override
  String get coolapkLoginClearCookieConfirm =>
      'Sau khi xóa, bạn cần đăng nhập lại Coolapk.';

  @override
  String get coolapkLoginCookieCleared => 'Đã xóa cookie đăng nhập';

  @override
  String get coolapkLoginSucceeded => 'Đăng nhập Coolapk thành công';

  @override
  String get coolapkCaptchaTitle => 'Xác minh người dùng Coolapk';

  @override
  String get coolapkCaptchaHint =>
      'Kéo thanh trượt để hoàn tất xác minh, xong sẽ tự động quay lại.';

  @override
  String get coolapkCaptchaRetry => 'Tải lại';

  @override
  String get coolapkCaptchaSucceeded =>
      'Xác minh thành công, hãy gửi lại tin nhắn';

  @override
  String get coolapkCaptchaFailed => 'Xác minh thất bại, vui lòng thử lại';

  @override
  String get coolapkCaptchaSaveFailed =>
      'Lưu kết quả xác minh thất bại, vui lòng thử lại';

  @override
  String get coolapkCaptchaCopyError => 'Sao chép thông tin lỗi';

  @override
  String get coolapkCaptchaLoading => 'Đang tải thành phần xác minh…';

  @override
  String get coolapkCaptchaErrorCopied => 'Đã sao chép thông tin lỗi';

  @override
  String get coolapkCaptchaDesktopUnsupported =>
      'Xác minh người dùng cần thực hiện trên thiết bị Android.';

  @override
  String get coolapkLoginCaptureFailed =>
      'Không đọc được token đăng nhập, hãy xác nhận đã đăng nhập rồi thử lại';

  @override
  String get coolapkLoginDesktopUnsupported =>
      'Đăng nhập Coolapk hiện chỉ thực hiện được trên Android; không thể lấy phiên đăng nhập từ nền tảng khác';

  @override
  String get chatToolOpenInBrowser => 'Mở trang bằng trình duyệt';

  @override
  String get chatToolFetchWebPage => 'Lấy mã nguồn trang web';

  @override
  String get chatBrowserPanelTitle => 'Trang web';

  @override
  String get chatBrowserOpen => 'Mở bằng trình duyệt';

  @override
  String get chatBrowserOpenInApp => 'Mở trong ứng dụng';

  @override
  String get chatBrowserBack => 'Quay lại';

  @override
  String get chatBrowserForward => 'Tiến tới';

  @override
  String get chatBrowserReload => 'Tải lại';

  @override
  String get chatBrowserHandoffSource => 'Chuyển trang cho AI';

  @override
  String get chatBrowserHandoffUrl => 'Chỉ gửi lại địa chỉ';

  @override
  String get chatBrowserHandoffFile => 'Chọn tệp đã tải';

  @override
  String get chatBrowserDesktopUnsupported =>
      'Bản máy tính không có trình duyệt tích hợp, hãy mở bằng trình duyệt hệ thống rồi chọn lại tệp';

  @override
  String get chatBrowserEmptyUrl => 'Không có địa chỉ để mở';

  @override
  String get chatBrowserOpenAgain => 'Mở lại';

  @override
  String get chatBrowserCopyLink => 'Sao chép liên kết';

  @override
  String get chatBrowserLinkCopied => 'Đã sao chép liên kết';

  @override
  String get chatBrowserOpenFailed =>
      'Không mở được trình duyệt, có thể sao chép liên kết để tự truy cập';

  @override
  String get chatBrowserLoadFailed => 'Tải trang thất bại';

  @override
  String get chatBrowserLoadTimeout =>
      'Hết thời gian tải: trang có thể chặn WebView tích hợp, hoặc cần đăng nhập, xác minh mới truy cập được. Hãy thử trình duyệt hệ thống';

  @override
  String get chatBrowserRetry => 'Thử lại';

  @override
  String chatBrowserLoadingPercent(int percent) {
    return 'Đang tải $percent%';
  }

  @override
  String get chatAdbPanelTitle => 'Kết nối gỡ lỗi không dây';

  @override
  String get chatAdbPairingPending =>
      'Đã mở gỡ lỗi không dây hệ thống, hoàn tất ghép nối rồi quay lại';

  @override
  String get chatAdbPairingFailed => 'Ghép nối chưa hoàn tất';

  @override
  String chatThoughtFor(String seconds) {
    return 'Đã suy luận ${seconds}s';
  }

  @override
  String chatUsageTokens(int count) {
    return '$count token';
  }

  @override
  String chatElapsed(String seconds) {
    return 'Mất ${seconds}s';
  }

  @override
  String get chatActionCopy => 'Sao chép';

  @override
  String get chatActionShare => 'Chia sẻ';

  @override
  String get chatActionRegenerate => 'Tạo lại';

  @override
  String get chatShareFailed => 'Chia sẻ thất bại, vui lòng thử lại sau';

  @override
  String get chatPromptTitle => 'Prompt thường dùng';

  @override
  String get chatPromptLoading => 'Đang đọc prompt…';

  @override
  String get chatPromptEmpty =>
      'Chưa có prompt thường dùng, nhấn + ở góc trên bên phải để tạo mới';

  @override
  String get chatPromptAdd => 'Tạo prompt mới';

  @override
  String get chatPromptEdit => 'Sửa prompt';

  @override
  String get chatPromptInsert => 'Chèn';

  @override
  String get chatPromptDelete => 'Xóa prompt';

  @override
  String chatPromptDeleteConfirm(String title) {
    return 'Xóa “$title”?';
  }

  @override
  String get chatPromptSaved => 'Đã lưu prompt';

  @override
  String get chatPromptDeleted => 'Đã xóa prompt';

  @override
  String get chatPromptName => 'Tiêu đề';

  @override
  String get chatPromptNameHint => 'Ví dụ: Phân tích môi trường thiết bị';

  @override
  String get chatPromptContent => 'Nội dung';

  @override
  String get chatPromptContentHint => 'Nhập prompt để gửi cho AI';

  @override
  String get chatPromptContentRequired => 'Nội dung prompt không được để trống';

  @override
  String get chatAttachTitle => 'Thêm tệp đính kèm';

  @override
  String get chatAttachFailed => 'Thêm tệp đính kèm thất bại';

  @override
  String chatAttachLimit(int count) {
    return 'Mỗi tin nhắn chỉ được thêm tối đa $count tệp đính kèm';
  }

  @override
  String get chatManualTitle => 'Sổ tay năng lực AI';

  @override
  String get chatManualSubtitle =>
      'Các năng lực và công cụ cục bộ mà trợ lý có thể gọi trong hội thoại';

  @override
  String get chatManualConfirmHint =>
      'Công cụ có thay đổi thiết bị sẽ hỏi xác nhận trước khi thực hiện; công cụ chỉ đọc chạy trực tiếp';

  @override
  String get chatToolDesc_get_device_info =>
      'Đọc thông tin thiết bị như model, phiên bản hệ thống, kernel, bản vá, baseband, ABI và SELinux';

  @override
  String get chatToolDesc_get_root_status =>
      'Kiểm tra tiến trình hiện tại đã có quyền ROOT chưa';

  @override
  String get chatToolDesc_get_adb_status =>
      'Kiểm tra công tắc gỡ lỗi USB và gỡ lỗi không dây đã bật chưa';

  @override
  String get chatToolDesc_adb_shell_exec =>
      'Chạy một lệnh trên adb shell đã kết nối (uid 2000), trả về mã thoát và kết quả';

  @override
  String get chatToolDesc_adb_pairing_request =>
      'Mở bảng ghép nối gỡ lỗi không dây và hướng dẫn hoàn tất ghép nối adb';

  @override
  String get chatToolDesc_stellar_service_status =>
      'Đọc trạng thái khả dụng và danh tính chạy của dịch vụ đặc quyền Stellar';

  @override
  String get chatToolDesc_stellar_shell_exec =>
      'Chạy một lệnh shell qua dịch vụ đặc quyền Stellar, trả về mã thoát và hai luồng kết quả';

  @override
  String get chatToolDesc_web_search =>
      'Tìm kiếm trên mạng công khai bằng Bing, trả về tiêu đề, liên kết và tóm tắt';

  @override
  String get chatToolDesc_coolapk_search =>
      'Tìm bài viết, người dùng và chủ đề trên cộng đồng Coolapk, khách vẫn đọc được, dùng để tra máy thật và kinh nghiệm root';

  @override
  String get chatToolDesc_coolapk_login =>
      'Kiểm tra trạng thái đăng nhập Coolapk; nội dung bài viết và bình luận đầy đủ cần tài khoản, chưa đăng nhập sẽ nhắc người dùng đăng nhập';

  @override
  String get chatToolDesc_coolapk_feed_detail =>
      'Đọc toàn bộ nội dung một bài viết Coolapk, cần đăng nhập; nội dung thường chứa thẳng địa chỉ tải';

  @override
  String get chatToolDesc_coolapk_feed_all_replies =>
      'Đọc toàn bộ bình luận và bình luận lồng của một bài viết Coolapk, cần đăng nhập; dùng khi bài ít người xem có danh sách bình luận nổi bật trống';

  @override
  String get chatToolDesc_coolapk_offer_download =>
      'Đưa cho người dùng các địa chỉ tải tìm thấy trong bài viết hoặc bình luận, kèm thẻ có nút tải và liên kết tới bài gốc';

  @override
  String get chatToolDesc_fetch_web_page =>
      'Lấy mã nguồn gốc của trang chỉ định, đồng thời trả về mã trạng thái và kiểu nội dung';

  @override
  String get chatToolDesc_open_in_browser =>
      'Mở trang bằng trình duyệt tích hợp, có thể trả lại địa chỉ hoặc mã nguồn trang';

  @override
  String get chatToolDesc_escalation_get_device_identity =>
      'Đọc định danh thiết bị và kernel cần cho việc leo thang đặc quyền';

  @override
  String get chatToolDesc_escalation_list_payloads =>
      'Liệt kê danh sách payload leo thang đặc quyền có sẵn';

  @override
  String get chatToolDesc_escalation_resolve_payload =>
      'Khớp payload leo thang phù hợp theo model và kernel';

  @override
  String get chatToolDesc_escalation_list_root_managers =>
      'Liệt kê các trình quản lý ROOT có trên thiết bị';

  @override
  String get chatToolDesc_escalation_get_selected_root_manager =>
      'Đọc trình quản lý ROOT đang được chọn';

  @override
  String get chatToolDesc_escalation_run_payload =>
      'Chạy payload leo thang đặc quyền được chỉ định';

  @override
  String get chatToolDesc_escalation_run_payload_by_id =>
      'Chạy payload leo thang đặc quyền theo số hiệu';

  @override
  String get chatToolDesc_escalation_handoff_root =>
      'Bàn giao root đã lấy được cho trình quản lý đã chọn';

  @override
  String get chatToolDesc_escalation_select_root_manager =>
      'Chọn trình quản lý ROOT dùng cho lần bàn giao tiếp theo';

  @override
  String get chatToolDesc_ghost_key_preflight =>
      'Kiểm tra trước GhostKey: ADB, kernel, cấu hình và thư viện native đã sẵn sàng chưa';

  @override
  String get chatToolDesc_ghost_key_get_run_defaults =>
      'Đọc tham số mặc định khi chạy GhostKey';

  @override
  String get chatToolDesc_ghost_key_save_run_defaults =>
      'Lưu tham số mặc định khi chạy GhostKey';

  @override
  String get chatToolDesc_ghost_key_start =>
      'Khởi động một lượt root tạm thời bằng GhostKey';

  @override
  String get chatToolDesc_ghost_key_status =>
      'Truy vấn trạng thái thực thi hiện tại của GhostKey';

  @override
  String get chatToolDesc_ghost_key_cancel =>
      'Dừng quy trình GhostKey đang chạy';

  @override
  String get chatToolDesc_ghost_lock_preflight =>
      'Kiểm tra trước GhostLock: ADB, uid, seccomp, kernel và mức khớp cấu hình';

  @override
  String get chatToolDesc_ghost_lock_start =>
      'Khởi động một lượt leo thang GhostLock, trả về id phiên';

  @override
  String get chatToolDesc_ghost_lock_status =>
      'Đọc ảnh chụp mới nhất của phiên chạy GhostLock';

  @override
  String get chatToolDesc_ghost_lock_cancel =>
      'Ngừng đọc lượt chạy GhostLock hiện tại, không kết thúc tiến trình trên thiết bị';

  @override
  String get chatToolDesc_ghost_lock_list_imported_profiles =>
      'Liệt kê các cấu hình GhostLock đã nhập';

  @override
  String get chatToolDesc_ghost_lock_list_builtin_releases =>
      'Liệt kê các bản phát hành GhostLock có sẵn';

  @override
  String get chatToolDesc_ghost_lock_read_imported_profile =>
      'Đọc chi tiết một cấu hình đã nhập';

  @override
  String get chatToolDesc_ghost_lock_get_probe_progress =>
      'Truy vấn tiến độ phân tích cấu hình';

  @override
  String get chatToolDesc_ghost_lock_list_extracted_images =>
      'Liệt kê các phân vùng đã trích từ gói image';

  @override
  String get chatToolDesc_ghost_lock_get_profile_config =>
      'Đọc toàn bộ trường của cấu hình hiện tại';

  @override
  String get chatToolDesc_ghost_lock_get_active_source =>
      'Đọc nguồn cấu hình đang có hiệu lực';

  @override
  String get chatToolDesc_ghost_lock_probe_profile =>
      'Phân tích image kernel và tạo tệp cấu hình';

  @override
  String get chatToolDesc_ghost_lock_save_profile => 'Lưu cấu hình hiện tại';

  @override
  String get chatToolDesc_ghost_lock_import_profile_text =>
      'Nhập một đoạn văn bản cấu hình thành cấu hình mới';

  @override
  String get chatToolDesc_ghost_lock_rename_imported_profile =>
      'Đổi tên cấu hình đã nhập';

  @override
  String get chatToolDesc_ghost_lock_remove_imported_profile =>
      'Xóa cấu hình đã nhập';

  @override
  String get chatToolDesc_ghost_lock_export_imported_profile =>
      'Xuất văn bản của cấu hình đã nhập';

  @override
  String get chatToolDesc_ghost_lock_convert_imported_profile =>
      'Chuyển đổi định dạng cấu hình';

  @override
  String get chatToolDesc_ghost_lock_export_local_file =>
      'Xuất cấu hình ra tệp cục bộ';

  @override
  String get chatToolDesc_ghost_lock_update_general_fields =>
      'Sửa các trường thông thường của cấu hình';

  @override
  String get chatToolDesc_ghost_lock_update_advanced_fields =>
      'Sửa các trường nâng cao của cấu hình';

  @override
  String get chatToolDesc_ghost_lock_update_route =>
      'Sửa thông tin route của cấu hình';

  @override
  String get chatToolDesc_ghost_lock_update_fallback =>
      'Sửa các mục dự phòng của cấu hình';

  @override
  String get chatToolDesc_ghost_lock_reset_profile =>
      'Đặt lại cấu hình về giá trị mặc định';

  @override
  String get chatToolDesc_ghost_lock_select_source =>
      'Chọn nguồn cấu hình có hiệu lực';

  @override
  String get chatToolDesc_ghost_lock_render_profile =>
      'Kết xuất và xem trước cấu hình';

  @override
  String get chatToolDesc_ghost_lock_export_profile => 'Xuất cấu hình hiện tại';

  @override
  String get chatToolDesc_ghost_lock_save_modified_profile =>
      'Lưu cấu hình sau khi sửa';

  @override
  String get chatToolDesc_ghost_lock_overwrite_profile =>
      'Ghi đè lên cấu hình hiện có';

  @override
  String get chatToolDesc_ghost_lock_begin_edit_session =>
      'Bắt đầu một phiên sửa cấu hình';

  @override
  String get chatToolDesc_ghost_lock_reload_edit_session => 'Tải lại phiên sửa';

  @override
  String get chatToolDesc_ghost_lock_get_edit_session =>
      'Đọc bản nháp hiện tại của phiên sửa';

  @override
  String get chatToolDesc_ghost_lock_commit_edit_session =>
      'Gửi các thay đổi trong phiên sửa';

  @override
  String get chatToolDesc_ghost_lock_save_edit_session_in_place =>
      'Lưu phiên sửa tại chỗ';

  @override
  String get chatToolDesc_ghost_lock_save_edit_session_as_new =>
      'Lưu phiên sửa thành cấu hình mới';

  @override
  String get chatToolDesc_ghost_lock_export_edit_session =>
      'Xuất nội dung phiên sửa';

  @override
  String get chatToolDesc_ghost_lock_end_edit_session => 'Kết thúc phiên sửa';

  @override
  String get chatToolDesc_dirty_frag_is_armed =>
      'Kiểm tra lần khởi động này đã tiêm DirtyFrag chưa';

  @override
  String get chatToolDesc_dirty_frag_get_run_defaults =>
      'Đọc tham số mặc định khi chạy DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_get_expert_mode =>
      'Kiểm tra chế độ chuyên gia của DirtyFrag có bật không';

  @override
  String get chatToolDesc_dirty_frag_get_boot_autostart =>
      'Kiểm tra tự khởi chạy khi boot của DirtyFrag có bật không';

  @override
  String get chatToolDesc_dirty_frag_get_vr_progress =>
      'Truy vấn tiến độ suy ra offset VR';

  @override
  String get chatToolDesc_dirty_frag_save_run_defaults =>
      'Lưu tham số mặc định khi chạy DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_set_expert_mode =>
      'Bật/tắt chế độ chuyên gia của DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_set_boot_autostart =>
      'Bật/tắt tự khởi chạy khi boot của DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_start =>
      'Khởi động leo thang đặc quyền DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_status =>
      'Truy vấn trạng thái hiện tại của DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_cancel => 'Dừng lượt chạy DirtyFrag';

  @override
  String get chatToolDesc_dirty_frag_derive_vr_offset =>
      'Suy ra offset VR từ gói image hoặc OTA';

  @override
  String get chatToolDesc_kernel_profile_list_imported =>
      'Liệt kê các cấu hình kernel đã nhập';

  @override
  String get chatToolDesc_kernel_profile_list_builtin =>
      'Liệt kê các cấu hình kernel có sẵn';

  @override
  String get chatToolDesc_kernel_profile_read_content =>
      'Đọc toàn bộ nội dung một cấu hình kernel';

  @override
  String get chatToolDesc_kernel_profile_read_editor =>
      'Đọc nội dung hiện tại của trình soạn cấu hình kernel';

  @override
  String get chatToolDesc_kernel_profile_get_active_selection =>
      'Đọc cấu hình kernel đang có hiệu lực';

  @override
  String get chatToolDesc_kernel_profile_import_start =>
      'Bắt đầu nhập và phân tích image kernel';

  @override
  String get chatToolDesc_kernel_profile_import_status =>
      'Truy vấn tiến độ nhập kernel';

  @override
  String get chatToolDesc_kernel_profile_import_cancel => 'Hủy nhập kernel';

  @override
  String get chatToolDesc_kernel_profile_remove => 'Xóa cấu hình kernel';

  @override
  String get chatToolDesc_kernel_profile_save_editor =>
      'Lưu nội dung trình soạn';

  @override
  String get chatToolDesc_kernel_profile_save_editor_as =>
      'Lưu nội dung trình soạn thành cấu hình mới';

  @override
  String get chatToolDesc_kernel_profile_render_editor =>
      'Kết xuất và xem trước nội dung trình soạn';

  @override
  String get chatToolDesc_kernel_profile_select_user_profile =>
      'Chọn cấu hình người dùng có hiệu lực';

  @override
  String get chatToolDesc_kernel_profile_select_builtin_release =>
      'Chọn bản phát hành có sẵn có hiệu lực';

  @override
  String get chatToolDesc_ota_list_catalog =>
      'Liệt kê danh mục gói OTA có sẵn của nhà sản xuất được chỉ định';

  @override
  String get chatToolDesc_run_log_list_runs =>
      'Liệt kê nhật ký chạy trước đây theo thời gian giảm dần';

  @override
  String get chatToolDesc_run_log_read_body => 'Đọc nội dung một nhật ký chạy';

  @override
  String get chatToolDesc_run_log_export_all => 'Xuất toàn bộ nhật ký chạy';

  @override
  String get chatToolDesc_run_log_diagnose =>
      'Chẩn đoán nhật ký chạy thất bại và nêu nguyên nhân';

  @override
  String get chatToolDesc_run_log_delete => 'Xóa một nhật ký chạy';

  @override
  String get chatToolDesc_run_log_clear_all =>
      'Xóa toàn bộ nhật ký chạy, giữ lại bản đang ghi';

  @override
  String get chatToolDesc_local_file_inspect =>
      'Kiểm tra kích thước và định dạng phần đầu của tệp đính kèm ngay trong tiến trình ứng dụng, nhận diện payload, boot, zip và các kiểu container khác';

  @override
  String get chatManualGroupDevice => 'Thiết bị và môi trường';

  @override
  String get chatManualGroupDeviceDesc =>
      'Đọc model, phiên bản hệ thống, kernel, trạng thái ROOT và công tắc ADB';

  @override
  String get chatManualGroupAdb => 'Gỡ lỗi ADB';

  @override
  String get chatManualGroupAdbDesc =>
      'Chạy lệnh adb shell, khởi tạo ghép nối gỡ lỗi không dây';

  @override
  String get chatManualGroupStellar => 'Dịch vụ đặc quyền Stellar';

  @override
  String get chatManualGroupStellarDesc =>
      'Kiểm tra trạng thái khả dụng và danh tính của dịch vụ đặc quyền Stellar';

  @override
  String get chatManualGroupWeb => 'Mạng và duyệt web';

  @override
  String get chatManualGroupWebDesc =>
      'Tìm kiếm trên mạng, lấy mã nguồn trang, mở trang bằng trình duyệt tích hợp';

  @override
  String get chatManualGroupEscalation => 'Leo thang thủ công';

  @override
  String get chatManualGroupEscalationDesc =>
      'Khớp payload kernel, thực hiện leo thang và bàn giao root cho trình quản lý đã chọn';

  @override
  String get chatManualGroupGhostKey => 'Leo thang GhostKey';

  @override
  String get chatManualGroupGhostKeyDesc =>
      'Kiểm tra trước và chạy quy trình root tạm thời GhostKey';

  @override
  String get chatManualGroupGhostLock => 'Leo thang GhostLock';

  @override
  String get chatManualGroupGhostLockDesc =>
      'Kiểm tra trước và chạy quy trình leo thang GhostLock';

  @override
  String get chatManualGroupGhostLockProfile => 'Cấu hình GhostLock';

  @override
  String get chatManualGroupGhostLockProfileDesc =>
      'Đọc, sửa, phân tích, nhập và xuất cấu hình GhostLock';

  @override
  String get chatManualGroupDirtyFrag => 'Leo thang DirtyFrag';

  @override
  String get chatManualGroupDirtyFragDesc =>
      'Khai thác lỗ hổng kernel, gỡ VR và suy ra offset';

  @override
  String get chatManualGroupKernel => 'Cấu hình kernel';

  @override
  String get chatManualGroupKernelDesc =>
      'Nhập và phân tích image kernel, quản lý cấu hình và chọn mục có hiệu lực';

  @override
  String get chatManualGroupOta => 'Tư liệu OTA';

  @override
  String get chatManualGroupOtaDesc =>
      'Tra danh mục OTA lịch sử làm nguồn image kernel';

  @override
  String get chatManualGroupRunLog => 'Nhật ký chạy';

  @override
  String get chatManualGroupRunLogDesc =>
      'Đọc, chẩn đoán, xuất và dọn nhật ký chạy leo thang';

  @override
  String get aiQuickPanelTitle => 'Trợ lý AI';

  @override
  String get aiQuickChatTitle => 'Trò chuyện AI';

  @override
  String get aiQuickChatDesc =>
      'Đọc môi trường thiết bị và trả lời câu hỏi của bạn';

  @override
  String get aiQuickEscalationTitle => 'Leo thang thủ công';

  @override
  String get aiQuickEscalationDesc =>
      'Khớp payload kernel của máy, lấy ROOT thủ công';

  @override
  String get escalationTitle => 'Leo thang thủ công';

  @override
  String get escalationTerminalTitle => 'Terminal';

  @override
  String get escalationTerminalEntry => 'Mở terminal';

  @override
  String get escalationToolSection => 'Cách leo thang';

  @override
  String get escalationKernelSection => 'Cấu hình kernel';

  @override
  String get escalationTerminalClosed =>
      'Phiên shell đã kết thúc, nhập lại sẽ tự động kết nối lại';

  @override
  String escalationShellConnected(int uid) {
    return 'shell đã kết nối (uid=$uid)';
  }

  @override
  String get escalationShellDisconnected =>
      'Chưa kết nối, vui lòng ghép nối gỡ lỗi không dây ở trang chủ trước';

  @override
  String get escalationInvokeFailed => 'Gọi thất bại';

  @override
  String get escalationTimedOutTag => ' (quá thời gian)';

  @override
  String get escalationExploitStarted => 'Tự động khớp payload và leo thang…';

  @override
  String get escalationHandoffSection => 'Bàn giao root';

  @override
  String get escalationHandoffCurrent => 'Bàn giao cho trình quản lý hiện tại';

  @override
  String escalationHandoffRunning(String manager) {
    return 'Đang bàn giao cho $manager…';
  }

  @override
  String escalationHandoffManagerMissing(String manager, String package) {
    return 'Thiết bị chưa cài $manager: không tìm thấy ksud đi kèm (gói $package). Hãy cài $manager rồi thử lại.';
  }

  @override
  String get escalationHandoffNoSu =>
      'Thiết bị không có su, hãy leo thang để lấy root tạm thời rồi bàn giao.';

  @override
  String escalationHandoffFailed(int code) {
    return 'Bàn giao thất bại (mã thoát $code)';
  }

  @override
  String get escalationHandoffFailedNoCode =>
      'Bàn giao thất bại: lệnh không chạy được, không lấy được mã thoát.';

  @override
  String get escalationHandoffReadManagerFailed =>
      'Bàn giao thất bại: không đọc được trình quản lý đã chọn';

  @override
  String get escalationHandoffNoManager =>
      'Thiết bị không có trình quản lý root để bàn giao: hãy cài một trình quản lý có sẵn ksud, chọn nó ở nút nhỏ góc trên bên phải rồi thử lại.';

  @override
  String get escalationMenuTitle => 'Thao tác khác';

  @override
  String get escalationPayloadRootTitle => 'Leo thang bằng payload';

  @override
  String get escalationPayloadAutoMatch => 'Tự động khớp thiết bị hiện tại';

  @override
  String get escalationPayloadAutoMatchDesc =>
      'Tự chọn mục phù hợp theo model và kernel';

  @override
  String get escalationPayloadImport => 'Nhập payload tùy chỉnh';

  @override
  String get escalationPayloadImportTitle => 'Nhập payload tùy chỉnh';

  @override
  String get escalationPayloadImportPickFile => 'Chọn tệp payload';

  @override
  String get escalationPayloadImportName => 'Tên hiển thị';

  @override
  String get escalationPayloadImportNameHint => 'Để trống sẽ dùng tên tệp';

  @override
  String get escalationPayloadImportMode => 'Cách chạy';

  @override
  String get escalationPayloadImportModeHelper => 'Trình trợ giúp tải';

  @override
  String get escalationPayloadImportModeStandalone => 'Chạy trực tiếp';

  @override
  String get escalationPayloadImportModeHelperDesc =>
      'Dành cho payload .so, do trình trợ giúp tích hợp tải và chạy';

  @override
  String get escalationPayloadImportModeStandaloneDesc =>
      'Dành cho tệp thực thi có entry riêng, chạy trực tiếp kèm tham số';

  @override
  String get escalationPayloadImportArguments => 'Tham số khởi chạy';

  @override
  String get escalationPayloadImportArgumentsHint => 'Có thể để trống';

  @override
  String get escalationPayloadImportConfirm => 'Nhập';

  @override
  String get escalationPayloadImportNeedFile => 'Hãy chọn tệp payload trước';

  @override
  String get escalationPayloadImportFileMissing =>
      'Tệp không tồn tại trên máy này';

  @override
  String get escalationPayloadImportFileEmpty => 'Tệp trống';

  @override
  String get escalationPayloadImportPushFailed => 'Đẩy lên thiết bị thất bại';

  @override
  String get escalationPayloadDelete => 'Xóa';

  @override
  String get escalationPayloadDeleteConfirmTitle => 'Xóa payload tùy chỉnh?';

  @override
  String escalationPayloadDeleteConfirmBody(String name) {
    return 'Tệp của “$name” sẽ bị xóa khỏi thiết bị và mục này sẽ bị bỏ khỏi danh sách.';
  }

  @override
  String get escalationPayloadDeleteFailed => 'Xóa thất bại';

  @override
  String escalationPayloadCatalogCount(int count) {
    return 'Tổng $count mục';
  }

  @override
  String get escalationPayloadCatalogEmpty =>
      'Danh mục không có mục payload nào';

  @override
  String get escalationPayloadCatalogSearch =>
      'Tìm model, nhà sản xuất hoặc tên tệp';

  @override
  String get escalationPayloadCatalogNoMatch => 'Không có payload phù hợp';

  @override
  String get escalationPayloadKernelUnknown => 'Không rõ kernel';

  @override
  String get escalationPayloadKernelAgnostic => 'Mọi kernel';

  @override
  String escalationPayloadManualStarted(String name) {
    return 'Đang leo thang bằng $name…';
  }

  @override
  String get escalationPayloadConfirmTitle => 'Leo thang bằng payload này?';

  @override
  String get escalationPayloadConfirmModel => 'Model';

  @override
  String get escalationPayloadConfirmVendor => 'Nhà sản xuất';

  @override
  String get escalationPayloadConfirmKernel => 'Kernel';

  @override
  String get escalationPayloadConfirmLibrary => 'Tệp';

  @override
  String get escalationPayloadConfirmBody =>
      'Payload sẽ thực sự chạy trên thiết bị, có thể gây mất ổn định hoặc khởi động lại. Hãy kiểm tra model và phiên bản kernel khớp nhau trước khi tiếp tục.';

  @override
  String get escalationPayloadConfirmAction => 'Bắt đầu leo thang';

  @override
  String get escalationPayloadNoCandidate =>
      'Thiết bị hiện tại không có payload nào phù hợp trong danh mục';

  @override
  String get escalationPayloadLibraryDirUnavailable =>
      'Thư mục thư viện native không khả dụng: tệp .so chưa được giải nén vào nativeLibraryDir';

  @override
  String get escalationPayloadHelperMissing =>
      'Thiếu trình trợ giúp thực thi hoặc không có quyền chạy';

  @override
  String get escalationPayloadFileMissing => 'Thiếu tệp payload';

  @override
  String get escalationPayloadArgumentsUnresolved =>
      'Không thể bổ sung tham số payload trên thiết bị';

  @override
  String get escalationMenuClear => 'Xóa màn hình';

  @override
  String get escalationDirtyFragTitle => 'Leo thang DirtyFrag';

  @override
  String get escalationDirtyFragFieldManager => 'Trình quản lý';

  @override
  String get escalationDirtyFragFieldKernel => 'Kernel';

  @override
  String get escalationDirtyFragFieldVrDisarm => 'Gỡ VR';

  @override
  String get escalationDirtyFragFieldVrAuto => 'Tự suy ra';

  @override
  String get escalationDirtyFragFieldSoftReboot => 'Khởi động lại mềm';

  @override
  String get escalationDirtyFragToggleOn => 'Bật';

  @override
  String get escalationDirtyFragToggleOff => 'Tắt';

  @override
  String get escalationDirtyFragConfirmAction => 'Bắt đầu';

  @override
  String get escalationDirtyFragConfirmBody =>
      'Trong khi chạy, SELinux sẽ bị đặt sang chế độ dễ dãi và hệ thống có thể mất ổn định trong thời gian ngắn. Khởi động lại là khôi phục.';

  @override
  String get escalationDirtyFragVrDisarmTitle => 'Gỡ VR';

  @override
  String get escalationDirtyFragVrDisarmDesc =>
      'Chỉ máy vivo cần, gỡ lớp bảo vệ VR phía kernel trước';

  @override
  String get escalationDirtyFragVrAutoTitle => 'Tự động suy ra offset';

  @override
  String get escalationDirtyFragVrAutoDesc =>
      'Suy ra offset từ BTF của kernel, chỉ dùng được khi đã bật gỡ VR';

  @override
  String get escalationDirtyFragSoftRebootTitle =>
      'Tự khởi động lại mềm khi thành công';

  @override
  String get escalationDirtyFragSoftRebootDesc =>
      'Khởi động lại một lần khi thành công để module có hiệu lực; nếu bật cùng tự khởi chạy khi boot, khởi động lại thất bại có thể khiến máy không có root sau khi boot';

  @override
  String get escalationDirtyFragVrOffsetLabel => 'Offset thủ công';

  @override
  String get escalationDirtyFragVrOffsetHint =>
      'Giá trị từ 1-256, nhập sai sẽ dừng ngay trước bước bàn giao';

  @override
  String get escalationDirtyFragAlreadyArmed =>
      'Lần khởi động này đã tiêm rồi, phải khởi động lại mới chạy tiếp được';

  @override
  String escalationDirtyFragKernelUnsupported(String kernel) {
    return 'Kernel $kernel không nằm trong danh sách hỗ trợ';
  }

  @override
  String get escalationDirtyFragKernelUnsupportedShort => ' (không hỗ trợ)';

  @override
  String get escalationDirtyFragKernelUnknown => 'không rõ';

  @override
  String get escalationDirtyFragNoManager =>
      'Trước tiên hãy chọn một trình quản lý có sẵn ksud ở nút nhỏ góc trên bên phải';

  @override
  String escalationDirtyFragRunning(String manager) {
    return 'Đang chạy DirtyFrag, trình quản lý đích $manager…';
  }

  @override
  String escalationDirtyFragSucceeded(String manager) {
    return 'Đã nạp module kernel, root đã bàn giao cho $manager';
  }

  @override
  String get escalationDirtyFragNotVulnerable =>
      'Kernel của thiết bị này không có lỗ hổng đó';

  @override
  String get escalationDirtyFragPatchFailed =>
      'Giai đoạn vá thất bại, xem kết quả phía trên';

  @override
  String get escalationDirtyFragVrFailed =>
      'Gỡ VR thất bại, đã dừng trước bước bàn giao';

  @override
  String get escalationDirtyFragBootstrapFailed =>
      'Đã nạp module kernel nhưng giai đoạn bootstrap hoặc ksud thất bại';

  @override
  String get escalationDirtyFragTimedOut =>
      'Hết thời gian chờ dấu hiệu kết thúc, xem kết quả phía trên';

  @override
  String escalationDirtyFragNotStarted(String reason) {
    return 'Phía native không tiếp nhận: $reason';
  }

  @override
  String escalationDirtyFragVrOffsetResolved(String offset) {
    return 'Đã suy ra offset VR: $offset';
  }

  @override
  String get escalationDirtyFragVrExtractAction => 'Trích từ image/OTA';

  @override
  String escalationDirtyFragVrExtractProgress(String phase, int percent) {
    return '$phase $percent%';
  }

  @override
  String get escalationDirtyFragVrExtractPhaseDownload => 'Tải xuống';

  @override
  String get escalationDirtyFragVrExtractPhaseUnpack => 'Giải nén';

  @override
  String get escalationDirtyFragVrExtractEmpty =>
      'Hãy nhập đường dẫn image cục bộ hoặc link OTA trực tiếp vào ô phía trên trước';

  @override
  String escalationDirtyFragVrExtractFailed(String error) {
    return 'Trích xuất thất bại: $error';
  }

  @override
  String get escalationGhostKeyTitle => 'Leo thang GhostKey';

  @override
  String escalationGhostKeyRunning(String manager) {
    return 'Bắt đầu leo thang GhostKey$manager';
  }

  @override
  String get escalationGhostKeyNoAdb => 'adb chưa kết nối';

  @override
  String escalationGhostKeySucceeded(String manager) {
    return 'GhostKey hoàn tất, root tạm thời đã sẵn sàng$manager';
  }

  @override
  String get escalationGhostKeyDegraded =>
      'GhostKey hoàn tất nhưng độ tin cậy ánh xạ tuyến tính thấp';

  @override
  String get escalationGhostKeyCalibFailed => 'Hiệu chuẩn KASLR slide thất bại';

  @override
  String get escalationGhostKeyPageOffsetFailed =>
      'Hiệu chuẩn địa chỉ cơ sở ánh xạ tuyến tính thất bại';

  @override
  String get escalationGhostKeyInjectFailed =>
      'Tiêm thất bại: rootd chưa sẵn sàng';

  @override
  String get escalationGhostKeyVerifyFailed =>
      'Xác minh kênh root tạm thời thất bại';

  @override
  String get escalationGhostKeyKsuFailed =>
      'Root tạm thời đã sẵn sàng, bàn giao cho trình quản lý thất bại';

  @override
  String get escalationGhostKeyTimedOut => 'GhostKey quá thời gian';

  @override
  String escalationGhostKeyNotStarted(String reason) {
    return 'GhostKey chưa khởi động: $reason';
  }

  @override
  String get escalationGhostKeyReasonAlreadyRunning => 'Đang có tác vụ chạy';

  @override
  String get escalationGhostKeyReasonNoAdb => 'Kênh lệnh chưa kết nối';

  @override
  String get escalationGhostKeyReasonNotShell =>
      'Danh tính shell không phải 2000';

  @override
  String get escalationGhostKeyReasonSeccomp => 'shell có bộ lọc seccomp';

  @override
  String get escalationGhostKeyReasonMissingBinary => 'Thiếu tệp payload';

  @override
  String get escalationGhostKeyReasonNoProfile =>
      'Phiên bản kernel hiện tại không có profile tương ứng';

  @override
  String get escalationGhostKeyReasonBadRequest =>
      'Tham số yêu cầu không hợp lệ';

  @override
  String escalationReasonWithCode(String label, String code) {
    return '$label ($code)';
  }

  @override
  String get escalationDirtyFragReasonAlreadyArmed =>
      'Đã có dấu hiệu thường trú';

  @override
  String get escalationDirtyFragReasonBusy => 'Đang có tác vụ chạy';

  @override
  String get escalationDirtyFragReasonNoIpSec =>
      'Hệ thống không có dịch vụ IpSec';

  @override
  String get escalationDirtyFragReasonMissingBinary =>
      'Thiếu trình quản lý hoặc tệp payload';

  @override
  String get escalationDirtyFragReasonStagingFailed =>
      'Triển khai hoặc khởi chạy thất bại';

  @override
  String get escalationDirtyFragReasonBadRequest =>
      'Tham số yêu cầu không hợp lệ';

  @override
  String get escalationGhostKeyFailed => 'GhostKey thất bại';

  @override
  String get escalationGhostKeyConfirmTitle => 'Xác nhận leo thang GhostKey';

  @override
  String get escalationGhostKeyConfirmRisk =>
      'Thao tác này sẽ hiệu chuẩn ánh xạ kernel và tiêm rootd, thiết bị có thể tạm thời không dùng được.';

  @override
  String get escalationGhostKeyConfirmRun => 'Bắt đầu leo thang';

  @override
  String get escalationGhostKeyFieldManager => 'Trình quản lý';

  @override
  String get escalationGhostKeyFieldRelease => 'Phiên bản kernel';

  @override
  String get escalationGhostKeyFieldShellUid => 'shell uid';

  @override
  String get escalationGhostKeyFieldSeccomp => 'seccomp';

  @override
  String get escalationGhostKeyFieldProfile => 'Profile khớp';

  @override
  String get escalationGhostKeyFieldFallback => 'Chấp nhận offset dự phòng';

  @override
  String get escalationGhostKeyValueUnknown => 'Không rõ';

  @override
  String get escalationGhostKeyValueNone => 'Chưa chọn';

  @override
  String get escalationGhostKeyValueYes => 'Có';

  @override
  String get escalationGhostKeyValueNo => 'Không';

  @override
  String get escalationGhostKeyToggleOn => 'Bật';

  @override
  String get escalationGhostKeyToggleOff => 'Tắt';

  @override
  String get escalationGhostKeyProgressTitle => 'Tiến độ';

  @override
  String escalationGhostKeyDurationSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get escalationGhostKeyStageCalibAName => 'Hiệu chuẩn KASLR slide';

  @override
  String get escalationGhostKeyStageCalibBName =>
      'Hiệu chuẩn ánh xạ tuyến tính';

  @override
  String get escalationGhostKeyStageInjectName => 'Tiêm rootd';

  @override
  String get escalationGhostKeyStageVerifyName => 'Xác minh root tạm thời';

  @override
  String get escalationGhostKeyStageKsuName => 'Bàn giao cho trình quản lý';

  @override
  String get escalationGhostKeyStageCalibAHint =>
      'Định vị địa chỉ cơ sở kernel';

  @override
  String get escalationGhostKeyStageCalibBHint =>
      'Hiệu chuẩn ánh xạ tuyến tính';

  @override
  String get escalationGhostKeyStageInjectHint => 'Tiêm và khởi chạy rootd';

  @override
  String get escalationGhostKeyStageVerifyHint => 'Xác minh kênh root';

  @override
  String get escalationGhostKeyStageKsuHint =>
      'Đang bàn giao cho trình quản lý';

  @override
  String get escalationGhostLockTitle => 'Leo thang GhostLock';

  @override
  String get escalationGhostLockFieldManager => 'Trình quản lý';

  @override
  String get escalationGhostLockFieldRelease => 'Kernel';

  @override
  String get escalationGhostLockFieldProfile => 'Bảng kernel';

  @override
  String get escalationGhostLockFieldRoute => 'Route';

  @override
  String get escalationGhostLockFieldSeccomp => 'Seccomp';

  @override
  String get escalationGhostLockFieldKsud => 'ksud';

  @override
  String get escalationGhostLockValueYes => 'Có';

  @override
  String get escalationGhostLockValueNo => 'Không';

  @override
  String get escalationGhostLockValueNone => 'Không';

  @override
  String get escalationGhostLockValueUnknown => 'Không rõ';

  @override
  String get escalationGhostLockSafeModeTitle => 'Chế độ an toàn';

  @override
  String get escalationGhostLockSafeModeDesc =>
      'Đánh dấu tắt các module dưới /data/adb/modules trước khi chạy';

  @override
  String get escalationGhostLockConfirmRun => 'Bắt đầu';

  @override
  String get escalationGhostLockConfirmRisk =>
      'Trong khi chạy, SELinux bị đặt sang chế độ dễ dãi, nếu thất bại có thể giữ nguyên trạng thái đó. Khởi động lại là khôi phục.';

  @override
  String get escalationGhostLockNoAdb =>
      'Gỡ lỗi không dây chưa kết nối, hãy ghép nối trong cài đặt trước';

  @override
  String get escalationGhostLockMissingBinary =>
      'Gói cài đặt thiếu libghostlock.so, hãy cài lại ứng dụng';

  @override
  String escalationGhostLockNoProfile(String release) {
    return 'Bảng kernel không có mục $release và không dùng khớp gần đúng';
  }

  @override
  String escalationGhostLockProfileInvalid(String reason) {
    return 'Phân tích bảng kernel thất bại: $reason';
  }

  @override
  String escalationGhostLockProfileMismatch(String profile, String device) {
    return 'Bảng kernel đã chọn khai báo kernel là $profile, thiết bị hiện tại là $device, hai bên không khớp nên sẽ không áp dụng';
  }

  @override
  String escalationGhostLockProfileMissing(String name) {
    return 'Tài liệu $name đã chọn không tồn tại, có thể đã bị xóa hoặc đổi tên';
  }

  @override
  String get escalationGhostLockSeccompFiltered =>
      'shell hiện tại có bộ lọc seccomp, chuỗi này không gỡ được';

  @override
  String escalationGhostLockRunning(String manager) {
    return 'Đang chạy GhostLock$manager…';
  }

  @override
  String escalationGhostLockSucceeded(String manager) {
    return 'Đã nạp module kernel, $manager đã tiếp quản';
  }

  @override
  String get escalationGhostLockAlreadyRooted =>
      'Module kernel đã tiếp quản từ lần boot này, không chạy lại';

  @override
  String get escalationGhostLockTempRootOnly =>
      'Đã có root tạm thời nhưng module kernel chưa được nạp';

  @override
  String get escalationGhostLockSeccompBlocked =>
      'Tiến trình con đã có root vẫn mang bộ lọc seccomp nên không nạp được module kernel';

  @override
  String get escalationGhostLockKsuFailed =>
      'Nạp module kernel thất bại, xem kết quả ksud phía trên';

  @override
  String get escalationGhostLockW1Failed =>
      'Tắt SELinux thất bại, xem kết quả phía trên';

  @override
  String get escalationGhostLockW2Failed =>
      'Giai đoạn ghi thông tin xác thực thất bại, xem kết quả phía trên';

  @override
  String get escalationGhostLockW3Failed =>
      'Giai đoạn xóa seccomp thất bại, xem kết quả phía trên';

  @override
  String get escalationGhostLockReleaseMismatch =>
      'Bảng kernel không khớp kernel thiết bị, phía native đã thoát';

  @override
  String get escalationGhostLockDirtyRace =>
      'Tranh chấp rơi vào trạng thái bẩn, phía native đã tự dừng tiến trình';

  @override
  String get escalationGhostLockTimedOut =>
      'Hết thời gian chờ tín hiệu kết thúc, đã ngừng đọc; phía thiết bị có thể vẫn đang chạy';

  @override
  String escalationGhostLockNotStarted(String reason) {
    return 'Phía native không tiếp nhận, mã lý do: $reason';
  }

  @override
  String get escalationGhostLockFailed =>
      'Không nhận được dấu hiệu kết thúc nhận diện được, xem kết quả phía trên';

  @override
  String escalationGhostLockFailureCode(String code) {
    return 'Chẩn đoán native: $code';
  }

  @override
  String get escalationGhostLockFailureDeviceDisconnected =>
      'Mất kết nối với thiết bị (có thể thiết bị đã khởi động lại), đã ngừng theo dõi; thử lại sau khi thiết bị trở lại';

  @override
  String get escalationGhostLockFailureLaunch =>
      'Không khởi chạy được tiến trình native, xem kết quả shell phía trên';

  @override
  String get escalationGhostLockFailureProfileWrite =>
      'Ghi bảng kernel vào thư mục tạm trên thiết bị thất bại, hãy xác nhận gỡ lỗi không dây vẫn dùng được';

  @override
  String get escalationGhostLockFailureNotStarted =>
      'Tiến trình native chạy xong không có kết quả nào, đã ngừng theo dõi';

  @override
  String get escalationGhostLockStop => 'Ngừng đọc';

  @override
  String get escalationGhostLockProfileEdit => 'Sửa bảng kernel';

  @override
  String get escalationGhostLockProfileTabGeneral => 'Chung';

  @override
  String get escalationGhostLockProfileTabRoute => 'Route';

  @override
  String get escalationGhostLockProfileTabAdvanced => 'Nâng cao';

  @override
  String get escalationGhostLockProfileNotProvided => 'chưa cung cấp';

  @override
  String get escalationGhostLockProfileInvalidField =>
      'Giá trị này không thỏa quy tắc offset';

  @override
  String get escalationGhostLockProfileOverridden => 'đã sửa';

  @override
  String get escalationGhostLockProfileWriteBack => 'Lưu';

  @override
  String get escalationGhostLockProfileWrittenBack => 'Đã ghi vào tệp hiện tại';

  @override
  String get escalationGhostLockProfileWriteFailed => 'Ghi thất bại';

  @override
  String get escalationGhostLockProfileRejected =>
      'Giá trị này khiến cấu hình không phân tích được, đã hoàn tác';

  @override
  String get escalationGhostLockProfileSaved => 'Đã lưu';

  @override
  String escalationGhostLockProfileSavedAsNew(String name) {
    return 'Đã lưu thành $name';
  }

  @override
  String get escalationGhostLockProfileExport => 'Xuất ra tệp';

  @override
  String get escalationGhostLockProfileSaveAs => 'Lưu thành cấu hình của tôi';

  @override
  String get escalationGhostLockProfileRouteAuto => 'Theo khai báo của profile';

  @override
  String get escalationGhostLockProfileRouteLabel => 'Route';

  @override
  String get escalationGhostLockProfileRouteCurrent => 'Đang có hiệu lực';

  @override
  String get escalationGhostLockProfileFallbackLabel => 'Dự phòng';

  @override
  String get escalationGhostLockProfileFallbackNone => 'Tắt dự phòng';

  @override
  String get escalationGhostLockProfileFallbackDeclared =>
      'Theo khai báo của cấu hình';

  @override
  String get escalationGhostLockProfileNoProfile =>
      'Kernel này không có profile để sửa';

  @override
  String get escalationGhostLockProfileNoWritableDoc =>
      'Không có tài liệu nào để ghi trực tiếp, hãy dùng “Lưu thành cấu hình của tôi” để tạo trước';

  @override
  String get escalationGhostLockProfileSourceLabel => 'Nguồn có hiệu lực';

  @override
  String get escalationGhostLockProfileSourceDevice =>
      'Bảng tích hợp của thiết bị';

  @override
  String get escalationGhostLockProfileSourceBuiltin => 'Bảng tích hợp';

  @override
  String get escalationGhostLockProfileSourceUser => 'Cấu hình của tôi';

  @override
  String escalationGhostLockProfileOverriddenCount(int count) {
    return 'Đã sửa $count mục';
  }

  @override
  String get escalationGhostLockProfileTabGeneralHint =>
      'Tham số thực thi. Rời khỏi ô nhập là có hiệu lực, lần chạy GhostLock sau sẽ dùng giá trị mới; không cần lưu riêng.';

  @override
  String get escalationGhostLockProfileTabRouteHint =>
      'Chọn đường tiêm. Nhấn là có hiệu lực ngay; hình học của ba route khác nhau nên các trường ở trang nâng cao sẽ đổi theo.';

  @override
  String get escalationGhostLockProfileRouteGeometryHint =>
      'Hằng số hình học của mỗi route (như waiter_shift, compact_waiter, waiter_off) chỉ được ghi khi route đó sinh ra từ image. Chuyển sang route mà bảng chưa từng sinh ra thì các trường này sẽ rỗng, lúc chạy có thể thiếu tham số. Muốn đổi route, nên phân tích lại image và chỉ định route ngay khi phân tích.';

  @override
  String get escalationGhostLockProfileTabAdvancedHint =>
      'Trường cấu trúc và offset. Thay đổi có hiệu lực ngay; trường chưa cung cấp hiển thị rỗng, nhập giá trị mới được ghi.';

  @override
  String get escalationGhostLockProfileApplied => 'Đã áp dụng';

  @override
  String get escalationGhostLockProfileWriteBackHint =>
      'Ghi đè cấu hình đang có hiệu lực xuống cục bộ; tài liệu bị ghi đè trực tiếp';

  @override
  String get escalationGhostLockProfileWriteBackDisabled =>
      'Bảng tích hợp không ghi đè được, hãy dùng “Lưu thành”';

  @override
  String get escalationGhostLockProfileSaveAsHint =>
      'Tạo tài liệu người dùng mới, tệp gốc không đổi';

  @override
  String get escalationGhostLockProfileExportHint =>
      'Xuất conf ra tệp hệ thống';

  @override
  String get escalationGhostLockProfileSelectSearch => 'Lọc theo release';

  @override
  String get escalationGhostLockProfileSelectTemplates => 'Mẫu tham khảo';

  @override
  String get escalationGhostLockImportTitle => 'Nhập bảng kernel';

  @override
  String escalationGhostLockImportFailed(String reason) {
    return 'Trích xuất thất bại: $reason';
  }

  @override
  String get escalationGhostLockImportOverwrite =>
      'Đã có mục cùng kernel, ghi đè?';

  @override
  String get escalationGhostLockImportOverwriteAction => 'Ghi đè';

  @override
  String escalationGhostLockImportDone(String release) {
    return 'Đã tạo bảng kernel cho $release';
  }

  @override
  String get escalationGhostLockImportedEmpty => 'Chưa nhập bảng kernel nào';

  @override
  String get escalationGhostLockImportedRemove => 'Xóa';

  @override
  String get escalationGhostLockImportedParseError =>
      'Không phân tích được tệp';

  @override
  String get escalationGhostLockImportedRename => 'Đổi tên';

  @override
  String get escalationGhostLockImportedRenameHint => 'Tên tệp mới';

  @override
  String get escalationGhostLockImportedExport => 'Xuất';

  @override
  String get escalationGhostLockImportedEdit => 'Sửa';

  @override
  String get escalationGhostLockImportedExported => 'Đã xuất';

  @override
  String get escalationGhostLockMoreActions => 'Thao tác khác';

  @override
  String get escalationGhostLockImportText =>
      'Nhập cấu hình có sẵn (conf / hocon / json / txt, chọn nhiều được)';

  @override
  String get escalationGhostLockImportUnsupported =>
      'Không có tệp để nhập: chỉ hỗ trợ conf / hocon / json / txt và phải là văn bản UTF-8';

  @override
  String get settingsGhostKeySection => 'GhostKey';

  @override
  String get settingsGhostKeyAcceptFallbackTitle => 'Chấp nhận offset dự phòng';

  @override
  String get settingsGhostKeyAcceptFallbackDesc =>
      'Tiếp tục tiêm khi độ tin cậy ánh xạ tuyến tính thấp, không dừng';

  @override
  String get settingsBootAutostartSection => 'Leo thang';

  @override
  String get settingsExpertModeTitle => 'Chế độ chuyên gia';

  @override
  String get settingsExpertModeDesc =>
      'Bật để hiện mục tự khởi chạy và tham số chạy';

  @override
  String get settingsBootAutostartTitle => 'Tự chạy DirtyFrag khi boot';

  @override
  String get settingsBootAutostartTitleLocked =>
      'Tự chạy DirtyFrag khi boot (cần bật chế độ chuyên gia trước)';

  @override
  String get settingsBootAutostartDesc =>
      'Tự chạy một lần khi boot, thất bại sẽ tự tắt';

  @override
  String get settingsBootAutostartConfirmTitle =>
      'Xác nhận bật tự khởi chạy khi boot?';

  @override
  String get settingsBootAutostartConfirmBody =>
      'Chạy thất bại ở giai đoạn boot có thể khiến máy khởi động lại liên tục, lúc đó chỉ còn cách vào recovery hoặc reflash lại hệ thống. Hãy xác nhận khi đã hiểu rõ rủi ro này.';

  @override
  String get settingsBootAutostartConfirmAction => 'Tôi đã hiểu, bật';

  @override
  String get escalationCopy => 'Sao chép vùng chọn';

  @override
  String get escalationCopied => 'Đã sao chép văn bản đã chọn';

  @override
  String get escalationCopyEmpty =>
      'Chưa chọn văn bản: nhấn giữ terminal để chọn nội dung rồi sao chép';

  @override
  String escalationOutputTruncated(int bytes) {
    return 'Kết quả quá nhiều, $bytes byte đầu tiên đã bị bỏ (chỉ giữ phần mới nhất)';
  }

  @override
  String escalationExecStartFailed(String reason) {
    return 'Không khởi chạy được lệnh: $reason';
  }

  @override
  String get escalationExecReasonEmpty => 'lệnh rỗng';

  @override
  String get escalationExecReasonNotReady => 'kênh shell chưa kết nối';

  @override
  String get escalationExecReasonStreamFailed =>
      'mở luồng bị từ chối hoặc kết nối đã ngắt';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get errorTitle => 'Không tìm thấy trang';

  @override
  String errorNotFound(String location) {
    return 'Không tìm thấy trang: $location';
  }

  @override
  String get errorBuildFailed => 'Xây dựng route thất bại';

  @override
  String get backToHome => 'Về trang chủ';

  @override
  String get commonLoadFailed => 'Tải thất bại, vui lòng thử lại sau';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get shellPairingStart => 'Ghép nối gỡ lỗi không dây';

  @override
  String get shellPairingNotice =>
      'Nếu thông báo không nhập được mã ghép nối, hãy vào Cài đặt → Chung → Vị trí nhập mã ghép nối và chuyển sang \"Nhập trong thẻ nhỏ\"';

  @override
  String get shellPairingWaitingCode => 'Đang chờ nhập mã ghép nối…';

  @override
  String get shellPairingPairing => 'Đang ghép nối…';

  @override
  String get shellPairingConnecting => 'Đã nhận mã ghép nối, đang kết nối…';

  @override
  String get shellPairingCancel => 'Hủy';

  @override
  String get shellPairingRetry => 'Thử lại';

  @override
  String get settingsShellPairingModeTitle => 'Vị trí nhập mã ghép nối';

  @override
  String get settingsShellPairingModeDesc =>
      'Với máy không hiện được ô nhập mã ghép nối trên thông báo (ví dụ Xiaomi), hãy chuyển sang nhập trong thẻ nhỏ/chia đôi màn hình';

  @override
  String get shellPairingModeNotification => 'Thông báo';

  @override
  String get shellPairingModeCard => 'Nhập trong thẻ nhỏ';

  @override
  String get shellPairingCodeHint => 'Mã ghép nối sáu chữ số';

  @override
  String get shellPairingCodeSubmit => 'Ghép nối';

  @override
  String get shellPairingCardHint =>
      'Trước tiên bấm \"Ghép nối thiết bị bằng mã ghép nối\" trong hệ thống, sau đó nhập sáu chữ số vào đây; nên dùng chia đôi màn hình hoặc cửa sổ nhỏ, rời khỏi ứng dụng sẽ khiến mã mất hiệu lực';

  @override
  String get shellPairingOpenDebugSettings => 'Mở cài đặt gỡ lỗi không dây';

  @override
  String get shellConnected => 'shell đã kết nối';

  @override
  String shellConnectedUid(int uid) {
    return 'shell đã kết nối (uid=$uid)';
  }

  @override
  String get shellDisconnected => 'shell chưa kết nối';

  @override
  String get shellCopy => 'Sao chép';

  @override
  String get shellCopied => 'Đã sao chép vào clipboard';

  @override
  String get shellReasonHostAuthFailed =>
      'Xác thực ghép nối thất bại, vui lòng thử lại';

  @override
  String get shellReasonAuthRevoked =>
      'Thiết bị đã thu hồi cấp quyền, cần ghép nối lại';

  @override
  String get shellReasonHostDisconnected => 'Kết nối đã ngắt';

  @override
  String get shellReasonEndpointNotFound =>
      'Không tìm thấy dịch vụ ghép nối: hãy mở hộp thoại \"Ghép nối thiết bị bằng mã ghép nối\" trong hệ thống trước, rồi nhập lại mã ghép nối';

  @override
  String get shellReasonPairingTimeout =>
      'Ghép nối quá thời gian, vui lòng thử lại';

  @override
  String get shellReasonDeviceRebooted =>
      'Thiết bị khởi động lại khiến kết nối bị gián đoạn';

  @override
  String get shellReasonCancelled => 'Đã hủy ghép nối';

  @override
  String get shellReasonHostPairingFailed =>
      'Ghép nối thất bại, vui lòng thử lại';

  @override
  String get settingsCommandChannelTitle => 'Kênh lệnh';

  @override
  String get settingsCommandChannelDesc =>
      'Đường truyền AI dùng để chạy lệnh, có thể chuyển đổi ở đây';

  @override
  String get commandChannelAdb => 'ADB không dây';

  @override
  String get commandChannelStellar => 'Stellar';

  @override
  String get stellarCardTitle => 'Stellar';

  @override
  String stellarStatusReady(int uid) {
    return 'Dịch vụ đã sẵn sàng (uid=$uid)';
  }

  @override
  String get stellarStatusNotReady => 'Dịch vụ chưa sẵn sàng';

  @override
  String get stellarNotReadyHint =>
      'Dịch vụ chưa khởi động, lệnh và terminal đều chưa dùng được. Nhấn nút bên dưới để khởi động dịch vụ; lần khởi động đầu tiên vẫn cần gỡ lỗi không dây đang khả dụng.';

  @override
  String get stellarStatusTokenMismatch =>
      'Thông tin xác thực của dịch vụ không khớp, không thể xác nhận dịch vụ thuộc về ứng dụng này. Hãy ngắt rồi khởi động lại dịch vụ.';

  @override
  String get stellarStatusProtocolMismatch =>
      'Phát hiện phiên bản dịch vụ cũ, khởi động lại dịch vụ sẽ được thay bằng phiên bản mới.';

  @override
  String get stellarStatusPortTaken =>
      'Cổng 39187 đang bị chương trình khác chiếm dụng, dịch vụ không thể phản hồi.';

  @override
  String get stellarLaunchPortTaken =>
      'Cổng 39187 đang bị chương trình khác chiếm dụng, dịch vụ không khởi động được. Đóng chương trình đang dùng cổng này rồi thử lại.';

  @override
  String get stellarLaunchProtocolMismatch =>
      'Phát hiện phiên bản dịch vụ cũ và không thể tự dừng. Hãy khởi động lại thiết bị rồi khởi động dịch vụ.';

  @override
  String get stellarStartService => 'Khởi động dịch vụ';

  @override
  String get stellarLaunching => 'Đang khởi động dịch vụ…';

  @override
  String get stellarLaunchNoRunner =>
      'Tự động kết nối gỡ lỗi không dây không thành công, dịch vụ không khởi động được. Hãy xác nhận “gỡ lỗi không dây” đã bật rồi thử lại.';

  @override
  String get stellarLaunchLauncherMissing =>
      'Gói cài đặt thiếu tệp khởi chạy, không thể khởi động dịch vụ.';

  @override
  String get stellarLaunchNotAnswering =>
      'Dịch vụ đã nhận yêu cầu khởi động nhưng không phản hồi trong thời gian dự kiến.';

  @override
  String get stellarLaunchAwaitingCode =>
      'Điền mã ghép nối sáu chữ số của gỡ lỗi không dây bên dưới, ứng dụng sẽ tự động kết nối và khởi động dịch vụ.';

  @override
  String get stellarStopService => 'Ngắt dịch vụ';

  @override
  String get stellarStopping => 'Đang dừng dịch vụ…';

  @override
  String get stellarStopFailed =>
      'Dịch vụ không phản hồi yêu cầu ngắt, có thể vẫn đang chạy.';

  @override
  String get escalationTerminalNeedsAdb => 'Chưa kết nối gỡ lỗi không dây.';

  @override
  String get terminalNeedsStellar =>
      'Dịch vụ Stellar chưa khởi chạy, terminal không khả dụng. Hãy khởi chạy dịch vụ từ thẻ Stellar ở trang chủ trước.';

  @override
  String get terminalChannelStellarHint =>
      'Terminal chạy trên dịch vụ đặc quyền Stellar cục bộ, không phụ thuộc vào kết nối gỡ lỗi không dây';

  @override
  String get terminalChannelAdbHint =>
      'Terminal chạy trên pty của ADB không dây, sẽ ngừng hoạt động khi tắt gỡ lỗi không dây';

  @override
  String get rootManagerPillTooltip => 'Chọn trình quản lý root';

  @override
  String get rootManagerTitle => 'Trình quản lý Root';

  @override
  String get rootManagerCurrent => 'Hiện tại';

  @override
  String get rootManagerEmpty => 'Không tìm thấy trình quản lý root.';

  @override
  String rootManagerSwitched(String manager) {
    return 'Đã chuyển sang $manager';
  }

  @override
  String rootManagerSaveFailed(String message) {
    return 'Lưu thất bại: $message';
  }

  @override
  String get kernelProfileTitle => 'Bảng kernel';

  @override
  String get kernelProfileEntrySubtitle =>
      'Tạo tham số kernel cho GhostKey và GhostLock';

  @override
  String get kernelProfilePageDesc =>
      'Khi kernel của thiết bị không có trong bảng dựng sẵn, hãy tạo profile từ boot.img hoặc OTA của máy. Profile tạo ra chỉ được lưu trong thư mục riêng của ứng dụng.';

  @override
  String get kernelProfileTabGhostKey => 'GhostKey đã nhập';

  @override
  String get kernelProfileTabGhostKeyBuiltin => 'GhostKey dựng sẵn';

  @override
  String get kernelProfileTabGhostLock => 'GhostLock đã nhập';

  @override
  String get kernelProfileTabGhostLockBuiltin => 'GhostLock dựng sẵn';

  @override
  String get kernelProfileImportAction => 'Chọn image (img / bin / zip)';

  @override
  String get kernelProfileImportChangeFile => 'Đổi image';

  @override
  String get kernelProfileImportAttachXbl => 'xbl_config.img (tùy chọn)';

  @override
  String get kernelProfileImportAttachUefi => 'uefi.img (tùy chọn)';

  @override
  String get kernelProfileImportAttachVendorBoot =>
      'vendor_boot.img (tùy chọn)';

  @override
  String get kernelProfileImportPhysLabel => 'Địa chỉ nạp vật lý (tùy chọn)';

  @override
  String get kernelProfileImportPhysHint => '0x80000000';

  @override
  String get kernelProfileAdvancedTitle => 'Tùy chọn phân tích nâng cao';

  @override
  String get kernelProfileAdvancedHint =>
      'Thường không cần đổi; đổi xong phải phân tích lại';

  @override
  String get kernelProfileImportKallsyms => 'Tệp kallsyms';

  @override
  String get kernelProfileImportIomem => 'Tệp iomem';

  @override
  String get kernelProfileImportRoute => 'Route';

  @override
  String get kernelProfileImportRouteAuto => 'Tự động đề xuất';

  @override
  String get kernelProfileImportAllowMissing =>
      'Coi ký hiệu thiếu là tùy chọn (xuất ra 0)';

  @override
  String get kernelProfileImportNoDisasm =>
      'Bỏ qua suy luận từ dịch ngược (nhanh hơn, độ chính xác giảm)';

  @override
  String get kernelProfileImportUrlHint => 'Liên kết OTA (HTTP/HTTPS)';

  @override
  String get kernelProfileImportParseAction => 'Phân tích kernel';

  @override
  String get kernelProfileImportNeedInput =>
      'Chọn một image hoặc nhập một liên kết trước';

  @override
  String get kernelProfileImportUnsupportedImage =>
      'Tệp không được hỗ trợ: chỉ chấp nhận image img / bin / zip hoặc gói OTA';

  @override
  String get kernelProfileImportEmptyFile => 'Tệp trống hoặc không đọc được';

  @override
  String get kernelProfileImportInsecureHint =>
      'Bỏ qua xác minh chứng chỉ (dùng khi liên kết trực tiếp tự ký)';

  @override
  String get kernelProfileProbeReady => 'Đã phân tích xong';

  @override
  String get kernelProfileProbeRouteIncomplete =>
      'Cấu trúc route chưa đầy đủ, cấu hình này không thể chạy tới bước ghi:';

  @override
  String get kernelProfileProbeRouteIncompleteHint =>
      'Giai đoạn một của leo thang chỉ thử một lần, thiếu trường sẽ bị từ chối ngay. Bổ sung trường còn thiếu, hoặc chuyển sang một route khác được khai báo đầy đủ trong bảng này ở trang “Route”.';

  @override
  String kernelProfileProbeWarnings(int count) {
    return '$count lưu ý';
  }

  @override
  String get kernelProfileProbeWarningsTitle => 'Lưu ý khi phân tích';

  @override
  String get kernelProfileProbePhys => 'kernel_phys_load';

  @override
  String get kernelProfileProbePhysMissing => 'chưa lấy được';

  @override
  String get kernelProfileProbePhysUnsetHint =>
      'Khi chưa lấy được sẽ ghi null, lúc chạy sẽ dùng giá trị mặc định dựng sẵn theo model SoC; nếu chạy báo lỗi địa chỉ, hãy đính kèm xbl_config.img hoặc tự nhập địa chỉ vật lý.';

  @override
  String get kernelProfileAttachTitle => 'Tệp đính kèm tùy chọn';

  @override
  String get kernelProfileAttachHint =>
      'Dùng để bổ sung kernel_phys_load, thường không cần quan tâm';

  @override
  String get kernelProfileAttachAttachedCount =>
      'Đã đính kèm image, có hiệu lực sau khi phân tích lại';

  @override
  String get kernelProfileAttachAutoHint =>
      'xbl_config, uefi và vendor_boot trong gói sẽ được bộ trích xuất tách ra khi cần; xem phần “Phân vùng trong gói” trong kết quả để biết đã tách được gì.';

  @override
  String get kernelProfileAttachVendorBootHint =>
      'Chỉ cần với thiết bị MediaTek, dùng để bổ sung địa chỉ cơ sở DRAM.';

  @override
  String get kernelProfileAttachPick => 'Chọn';

  @override
  String get kernelProfileAttachReplace => 'Đổi';

  @override
  String get kernelProfileProbePayloadParts => 'Phân vùng trong gói';

  @override
  String get kernelProfileProbeAnalysis => 'Báo cáo kiểm tra kernel';

  @override
  String get kernelProfileProbeAnalysisTitle => 'Báo cáo kiểm tra kernel';

  @override
  String get kernelProfileImportTargetGhostLock => 'GhostLock';

  @override
  String get kernelProfileImportTargetGhostKey => 'GhostKey';

  @override
  String get kernelProfileInputSourceLocal => 'Image cục bộ';

  @override
  String get kernelProfileInputSourceUrl => 'Liên kết OTA';

  @override
  String kernelProfileWriteToTarget(String table) {
    return 'Ghi vào $table';
  }

  @override
  String kernelProfileProbeFailed(String reason) {
    return 'Phân tích thất bại: $reason';
  }

  @override
  String get kernelProfileBtfHint =>
      'Cần kernel có thông tin gỡ lỗi BTF, ROM bên thứ ba hoặc máy đời cũ có thể không lấy được offset struct';

  @override
  String get kernelProfilePasteExample => 'Dán ví dụ';

  @override
  String get kernelProfileWhyBtfTitle => 'Vì sao cần BTF?';

  @override
  String get kernelProfileWhyBtfBody =>
      'Profile tạo ra dựa vào offset byte của từng trường trong struct cred để giả mạo thông tin xác thực, mà các offset này thay đổi theo từng phiên bản kernel nên không thể viết cố định.\n\nNếu image kernel có BTF (bật bằng tùy chọn biên dịch CONFIG_DEBUG_INFO_BTF), có thể đọc thẳng cấu trúc thật của task_struct và cred từ image. Không có BTF thì không lấy được task_cred, task_struct_size, cred_uid, và không thể tạo profile.\n\nNgoài ra liên kết phải hỗ trợ HTTP Range (tải theo đoạn), nếu không sẽ không thể chỉ lấy riêng phân vùng boot. OTA chính hãng của nhà sản xuất và các máy GKI như Pixel thường đáp ứng cả hai điều kiện này.';

  @override
  String get kernelProfileDialogClose => 'Đã hiểu';

  @override
  String get otaCatalogBrowseAction => 'ROM tích hợp sẵn';

  @override
  String get otaCatalogTitle => 'Danh sách ROM tích hợp sẵn';

  @override
  String get otaCatalogSearchHint => 'Tìm model hoặc số phiên bản';

  @override
  String get otaCatalogPickHint =>
      'Chọn một phiên bản bất kỳ để điền liên kết trực tiếp vào ô nhập phía trên';

  @override
  String get otaCatalogEmpty => 'Không có model hoặc phiên bản phù hợp';

  @override
  String otaCatalogVersionCount(int count) {
    return '$count phiên bản';
  }

  @override
  String get otaCatalogBrandGoogle => 'Google';

  @override
  String get otaCatalogBrandRealme => 'realme';

  @override
  String get kernelProfileDetailTitle => 'Chi tiết tham số kernel';

  @override
  String get kernelProfileDetailOverview => 'Thông tin cơ bản';

  @override
  String get kernelProfileDetailOffsets => 'Offset cấu trúc';

  @override
  String get kernelProfileDetailSymbolOffsets => 'Offset ký hiệu';

  @override
  String get kernelProfileDetailSchema => 'Phiên bản bảng';

  @override
  String get kernelProfileDetailKernelMajor => 'Phiên bản chính của kernel';

  @override
  String get kernelProfileDetailRaw => 'Cấu hình gốc';

  @override
  String get kernelProfileDetailVulnType => 'Loại lỗ hổng';

  @override
  String get kernelProfileDetailPageOffset => 'Page offset';

  @override
  String get kernelProfileDetailSource => 'Nguồn nhập';

  @override
  String get kernelProfileDetailCopy => 'Sao chép';

  @override
  String get kernelProfileDetailCopied => 'Đã sao chép cấu hình gốc';

  @override
  String get kernelProfileDetailEmpty =>
      'Không đọc được nội dung, tệp có thể đã bị xóa';

  @override
  String get kernelProfileEditAction => 'Sửa';

  @override
  String get kernelProfileEditTitle => 'Sửa tham số kernel';

  @override
  String get kernelProfileEditBasicSection => 'Offset cơ bản';

  @override
  String get kernelProfileEditAdvancedSection => 'Bố cục nâng cao';

  @override
  String get kernelProfileEditInputHint =>
      'Hỗ trợ số thập lục phân 0x hoặc số thập phân; địa chỉ 64-bit hiển thị dạng không dấu';

  @override
  String get kernelProfileEditReleaseLabel => 'Kernel release (chỉ đọc)';

  @override
  String get kernelProfileEditReleaseHint =>
      'release là khóa khớp chính xác với uname -r, sửa đổi sẽ khiến profile không còn khớp được';

  @override
  String get kernelProfileEditSource => 'Nguồn nhập';

  @override
  String get kernelProfileEditWriteBack => 'Ghi đè vào cấu hình của tôi';

  @override
  String get kernelProfileEditWriteBackHint =>
      'Ghi đè lên tài liệu người dùng hiện tại';

  @override
  String get kernelProfileEditSaveAs => 'Lưu thành cấu hình mới của tôi';

  @override
  String get kernelProfileEditSaveAsHint =>
      'Lưu thành một tài liệu người dùng mới, giữ nguyên tệp gốc';

  @override
  String get kernelProfileEditExport => 'Xuất ra tệp';

  @override
  String get kernelProfileEditExportHint =>
      'Xuất kết quả đã sửa thành tệp .conf cục bộ';

  @override
  String get kernelProfileEditDocument => 'Tài liệu';

  @override
  String get kernelProfileEditSaveFailed => 'Lưu thất bại';

  @override
  String kernelProfileEditSavedAs(String name) {
    return 'Đã lưu thành $name';
  }

  @override
  String get kernelProfileActiveBadge => 'Đang hiệu lực';

  @override
  String get kernelProfileSetActive => 'Đặt làm hiệu lực';

  @override
  String get kernelProfileClearActive => 'Hủy chỉ định';

  @override
  String get kernelProfileActivated => 'Đã đặt làm hiệu lực';

  @override
  String get kernelProfileClearedActive => 'Đã khôi phục khớp tự động';

  @override
  String get kernelProfileEditSaved => 'Đã lưu';

  @override
  String get kernelProfileEditNoChange => 'Không có thay đổi nào cần lưu';

  @override
  String get kernelProfileEditInvalidField => 'Có giá trị không hợp lệ';

  @override
  String kernelProfileEditInvalidFields(String fields) {
    return 'Giá trị không hợp lệ: $fields';
  }

  @override
  String get kernelProfileEditExportFailed => 'Xuất thất bại';

  @override
  String get kernelProfileEditNotEditable =>
      'Bảng kernel này không phải tài liệu do bạn nhập, không thể sửa';

  @override
  String get kernelProfilePhaseLocate => 'Định vị gói OTA';

  @override
  String get kernelProfilePhaseRead => 'Đang tải image';

  @override
  String kernelProfileBytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get kernelProfilePhaseParse => 'Đang phân tích kernel';

  @override
  String get kernelProfilePhaseSave => 'Đang ghi profile';

  @override
  String get kernelProfilePhaseDone => 'Hoàn tất';

  @override
  String kernelProfileImportSuccess(String release) {
    return 'Đã tạo profile: $release';
  }

  @override
  String get kernelProfileImportFailed => 'Nhập thất bại';

  @override
  String get kernelProfileErrorCopy => 'Sao chép thông tin lỗi';

  @override
  String get kernelProfileErrorCopied => 'Đã sao chép thông tin lỗi';

  @override
  String kernelProfileMissingFields(String fields) {
    return 'Thiếu trường bắt buộc: $fields';
  }

  @override
  String get kernelProfileImportedSection => 'Bảng kernel';

  @override
  String get kernelProfileImportedEmpty => 'Chưa nhập profile nào';

  @override
  String get kernelProfileBuiltinEmpty => 'Bảng dựng sẵn trống';

  @override
  String get kernelProfileDeviceKernel => 'Kernel thiết bị';

  @override
  String get kernelProfileEditParams => 'Sửa tham số';

  @override
  String get kernelProfileMyProfilesTitle => 'Cấu hình của tôi';

  @override
  String get kernelProfileBuiltinTitle => 'Bảng dựng sẵn';

  @override
  String get kernelProfileBuiltinHint => 'Đóng gói kèm ứng dụng, chỉ đọc';

  @override
  String get kernelProfileTemplateHint =>
      'Khung trống chỉ để xem cấu trúc trường, không thể áp dụng trực tiếp';

  @override
  String get kernelProfileMatchesDevice => 'Khớp với kernel máy này';

  @override
  String kernelProfileShowMore(int count) {
    return 'Hiện thêm (còn $count mục)';
  }

  @override
  String get kernelProfileStepPick => 'Chọn bảng kernel';

  @override
  String get kernelProfileStepReview => 'Xác nhận nguồn';

  @override
  String get kernelProfileStepApply => 'Áp dụng';

  @override
  String get kernelProfileStepNext => 'Tiếp theo';

  @override
  String get kernelProfileStepBack => 'Quay lại';

  @override
  String get kernelProfileApplyAction => 'Áp dụng';

  @override
  String get kernelProfileApplied => 'Đã chuyển bảng kernel hiệu lực';

  @override
  String get kernelProfileApplyNotEffective =>
      'Bảng kernel đã chọn không khớp với kernel thiết bị, lần này sẽ không có hiệu lực';

  @override
  String get kernelProfileEditorNotEditable =>
      'Kernel này không có profile nào có thể sửa';

  @override
  String get kernelProfilePickAgain => 'Chọn lại một bản khác';

  @override
  String get kernelProfileEditAfterApply => 'Đi chỉnh tham số';

  @override
  String get kernelProfileEditAfterApplyHint =>
      'Tham số chỉ có thể sửa sau khi đã hiệu lực: hoàn tất bước này rồi mới vào trình sửa để đổi giá trị.';

  @override
  String get kernelProfilePickHint =>
      'Chọn một bảng kernel để kích hoạt; dòng đánh dấu “Đang hiệu lực” là bản đang được dùng.';

  @override
  String get kernelProfileKeySelectHint =>
      'Chạm vào chấm bên trái để chuyển bảng kernel hiệu lực; khi chưa chỉ định, hệ thống dùng tài liệu cùng release được nhập gần nhất.';

  @override
  String get kernelProfileReviewHint =>
      'Xác nhận nguồn bên dưới. Sau khi áp dụng, trình sửa sẽ chỉnh bản này.';

  @override
  String get kernelProfileDeclaredKernel =>
      'Kernel được khai báo trong cấu hình';

  @override
  String get kernelProfileReviewMatch =>
      'Khớp với kernel thiết bị, có thể chạy';

  @override
  String get kernelProfileReviewMismatch =>
      'Không khớp với kernel thiết bị, chạy sẽ bị từ chối';

  @override
  String get kernelProfileGhostKeyEntry => 'Bảng kernel GhostKey';

  @override
  String get kernelProfileGhostLockEntry => 'Bảng kernel GhostLock';

  @override
  String get kernelProfileImportEntry => 'Nhập bảng kernel';

  @override
  String get kernelImageExport => 'Xuất image';

  @override
  String kernelImageExportCount(int count) {
    return 'Xuất image ($count)';
  }

  @override
  String get kernelImageExportHint =>
      'Lưu các image đã tách ra khi phân tích vào thư mục “Tải xuống” của máy, tiện dùng lại hoặc sao lưu.';

  @override
  String get kernelImageExportEmpty => 'Không có image nào để xuất';

  @override
  String kernelImageExportSaved(String name) {
    return 'Đã lưu $name';
  }

  @override
  String get kernelImageExportFailed => 'Xuất thất bại';

  @override
  String get kernelProfileRemove => 'Xóa';

  @override
  String get kernelProfileRemoveConfirmTitle => 'Xóa profile này?';

  @override
  String kernelProfileRemoveConfirmBody(String release) {
    return '$release sẽ bị xóa. Nếu máy này không còn profile nào khác khớp, bạn sẽ cần nhập lại.';
  }

  @override
  String get kernelProfileErrorEmptyPath => 'Không lấy được đường dẫn tệp';

  @override
  String get kernelProfileErrorNotFound =>
      'Tệp không tồn tại hoặc không đọc được';

  @override
  String get kernelProfileErrorTooLarge => 'Tệp quá lớn, không thể phân tích';

  @override
  String get kernelProfileErrorNotBootImage => 'Đây không phải một boot.img';

  @override
  String get kernelProfileErrorDecode => 'Giải nén kernel thất bại';

  @override
  String get kernelProfileErrorIncomplete =>
      'Kết quả phân tích chưa đầy đủ, chưa được lưu';

  @override
  String get kernelProfileErrorIo => 'Đọc hoặc ghi tệp thất bại';

  @override
  String get kernelProfileErrorNoBtf =>
      'Kernel của ROM này không có thông tin gỡ lỗi BTF, không thể suy ra offset cấu trúc';

  @override
  String get kernelProfileErrorBadUrl =>
      'Liên kết không hợp lệ, cần địa chỉ HTTP hoặc HTTPS';

  @override
  String get kernelProfileErrorDownload => 'Tải hoặc giải nén OTA thất bại';

  @override
  String kernelProfileErrorDetail(String detail) {
    return 'Chi tiết: $detail';
  }

  @override
  String get kernelProfileErrorOom =>
      'Thiếu bộ nhớ, quá trình phân tích bị ngắt';

  @override
  String get kernelProfileErrorUnknown => 'Lỗi không xác định';

  @override
  String get ghostKeyRunResultRunning => 'Đang chạy';

  @override
  String get ghostKeyRunResultSuccess => 'Thành công';

  @override
  String get ghostKeyRunResultFailed => 'Thất bại';

  @override
  String get ghostKeyRunResultStopped => 'Đã dừng';

  @override
  String get ghostKeyRunResultInterrupted => 'Gián đoạn';

  @override
  String ghostKeyDurationSeconds(int seconds) {
    return '$seconds giây';
  }

  @override
  String ghostKeyDurationMinutesSeconds(int minutes, int seconds) {
    return '$minutes phút $seconds giây';
  }

  @override
  String get ghostKeyRunLogTitle => 'Nhật ký chạy';

  @override
  String get ghostKeyRunLogEntrySubtitle =>
      'Xem chi tiết các lần chạy trước và chẩn đoán lỗi';

  @override
  String ghostKeyRunLogCount(int count) {
    return 'Tổng $count lần · mới nhất ở trên';
  }

  @override
  String get ghostKeyRunLogEmpty => 'Chưa có nhật ký chạy';

  @override
  String get ghostKeyRunLogExportAll => 'Xuất tất cả';

  @override
  String get ghostKeyRunLogExportAllFileName => 'run-logs-all.log';

  @override
  String get ghostKeyRunLogClearAll => 'Xóa toàn bộ nhật ký';

  @override
  String get ghostKeyRunLogCleared => 'Đã xóa nhật ký chạy';

  @override
  String ghostKeyRunLogDetailTitle(int runId) {
    return 'Lần chạy #$runId';
  }

  @override
  String get ghostKeyRunLogCopy => 'Sao chép';

  @override
  String get ghostKeyRunLogCopied => 'Đã sao chép vào clipboard';

  @override
  String get ghostKeyRunLogSaveAs => 'Lưu thành';

  @override
  String get ghostKeyRunLogSaved => 'Đã lưu';

  @override
  String get ghostKeyRunLogDeleteThis => 'Xóa lần chạy này';

  @override
  String ghostKeyRunLogDiagTitlePrefix(String title) {
    return 'Chẩn đoán: $title';
  }

  @override
  String ghostKeyRunLogDiagCausePrefix(String cause) {
    return 'Nguyên nhân có thể: $cause';
  }

  @override
  String ghostKeyRunLogDiagSuggestionPrefix(String suggestion) {
    return 'Gợi ý: $suggestion';
  }

  @override
  String get ghostKeyDiagCalibANoSlideCandidateTitle =>
      'Giải offset KASLR thất bại: không tìm thấy địa chỉ gốc kernel đáng tin trong các địa chỉ ứng viên';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateCause1 =>
      'Kernel vừa hoàn tất OTA / vừa khởi động lại, bố cục runtime không khớp với giả định của profile';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateCause2 =>
      'Profile đã nhập không khớp với phiên bản kernel hiện tại (phiên bản boot.img không trùng)';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateCause3 =>
      'Tải nền của thiết bị bất thường, mẫu k_itimer bị nhiễu';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateCause4 =>
      'Cửa sổ lấy mẫu tracefs không bắt được bản ghi k_itimer nào (SELinux chặn / Shizuku thiếu quyền / tải nền quá thấp)';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateSuggestion1 =>
      'Khởi động lại thiết bị rồi thử lại';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateSuggestion2 =>
      'Xác nhận profile tương ứng với phiên bản kernel hiện tại (xem dòng thông tin thiết bị)';

  @override
  String get ghostKeyDiagCalibANoSlideCandidateSuggestion3 =>
      'Nếu liên tục thất bại, hãy lưu nhật ký chạy để tiện kiểm tra';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsTitle =>
      'Giải offset KASLR thất bại: đầu dò đa kích thước không thu được bản ghi cấp phát k_itimer nào';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsCause1 =>
      'Sự kiện kmem_cache_alloc của tracefs chưa được bật (bị SELinux chặn, hoặc Shizuku cấp quyền / mount bất thường)';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsCause2 =>
      'Kích thước struct k_itimer của máy này không nằm trong tập ứng viên 0x108 / 0x100 / 0x110 / 0x118, không kích thước nào khớp được bản ghi';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsCause3 =>
      'Tải hệ thống trong cửa sổ lấy mẫu quá thấp, điểm gọi timer chưa được kích hoạt đủ';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsSuggestion1 =>
      'Xác nhận Shizuku đã được cấp quyền và tracefs có thể ghi (Cài đặt → Tùy chọn nhà phát triển)';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsSuggestion2 =>
      'Khởi động lại thiết bị rồi thử lại, để việc lấy mẫu hoàn tất trong một lần khởi động';

  @override
  String get ghostKeyDiagCalibANoKitimerRecordsSuggestion3 =>
      'Nếu vẫn thất bại, hãy lưu nhật ký chạy (gồm dòng [calib_a] và arm_kmem_cache_alloc) để tiện kiểm tra';

  @override
  String get ghostKeyDiagCalibATracefsUnusableTitle =>
      'tracefs không khả dụng: mount/đọc sự kiện theo dõi kernel thất bại';

  @override
  String get ghostKeyDiagCalibATracefsUnusableCause1 =>
      'Chính sách SELinux chặn ghi vào tracefs';

  @override
  String get ghostKeyDiagCalibATracefsUnusableCause2 =>
      'Shizuku cấp quyền bất thường (chưa khởi động hoặc quyền bị thu hồi)';

  @override
  String get ghostKeyDiagCalibATracefsUnusableCause3 =>
      'Một số ROM đã cắt bớt node tracefs';

  @override
  String get ghostKeyDiagCalibATracefsUnusableSuggestion1 =>
      'Xác nhận Shizuku đang chạy và đã cấp quyền cho ứng dụng này';

  @override
  String get ghostKeyDiagCalibATracefsUnusableSuggestion2 =>
      'Kiểm tra xem gỡ lỗi USB (gỡ lỗi không dây) trong Tùy chọn nhà phát triển có khả dụng không';

  @override
  String get ghostKeyDiagCalibATracefsUnusableSuggestion3 =>
      'Khởi động lại Shizuku rồi thử lại; nếu vẫn thất bại, hãy lưu nhật ký để kiểm tra';

  @override
  String get ghostKeyDiagCalibBNoMatchingRecordsTitle =>
      'Giải page offset thất bại: địa chỉ gốc từ hiệu chuẩn A không khớp thực tế';

  @override
  String get ghostKeyDiagCalibBNoMatchingRecordsCause1 =>
      'KASLR slide của hiệu chuẩn A không chính xác (lỗi ở bước trước, cần xử lý hiệu chuẩn A trước)';

  @override
  String get ghostKeyDiagCalibBNoMatchingRecordsCause2 =>
      'Bố cục bộ nhớ kernel thay đổi giữa hai lần hiệu chuẩn';

  @override
  String get ghostKeyDiagCalibBNoMatchingRecordsSuggestion1 =>
      'Khởi động lại thiết bị để hai lần hiệu chuẩn hoàn tất trong cùng một lần khởi động';

  @override
  String get ghostKeyDiagCalibBNoMatchingRecordsSuggestion2 =>
      'Chạy lại toàn bộ quy trình (không bỏ qua riêng bước hiệu chuẩn)';

  @override
  String get ghostKeyDiagCalibBInsufficientSamplesTitle =>
      'Mẫu không đủ: số mẫu kích hoạt quá ít, không thể giải page offset';

  @override
  String get ghostKeyDiagCalibBInsufficientSamplesCause1 =>
      'Tải nền hệ thống quá thấp, điểm gọi timer chưa được kích hoạt đủ';

  @override
  String get ghostKeyDiagCalibBInsufficientSamplesCause2 =>
      'Thiết bị vừa khởi động nguội, các dịch vụ runtime chưa khởi chạy xong';

  @override
  String get ghostKeyDiagCalibBInsufficientSamplesSuggestion1 =>
      'Để thiết bị ở trạng thái sử dụng nhẹ (ví dụ phát nhạc) rồi thử lại';

  @override
  String get ghostKeyDiagCalibBInsufficientSamplesSuggestion2 =>
      'Chạy thêm một lần, thường thì lần thứ hai sẽ có đủ mẫu hơn';

  @override
  String get ghostKeyDiagInjectResidualProcessTitle =>
      'Có tiến trình còn sót từ lần trước: tiến trình này vẫn giữ trang bộ nhớ đã giải phóng, tiếp tục tiêm sẽ làm kernel sập';

  @override
  String get ghostKeyDiagInjectResidualProcessCause1 =>
      'Lần leo thang trước chưa hoàn tất bước dọn dẹp (bị buộc thoát giữa chừng / mất điện)';

  @override
  String get ghostKeyDiagInjectResidualProcessSuggestion1 =>
      'Bắt buộc phải khởi động lại thiết bị rồi mới thử lại (tắt tiến trình còn sót không giải quyết được vấn đề)';

  @override
  String get ghostKeyDiagInjectRootdNotReadyTitle =>
      'Lỗ hổng đã được kích hoạt nhưng kênh root chưa được thiết lập: rootd quá thời gian chưa sẵn sàng';

  @override
  String get ghostKeyDiagInjectRootdNotReadyCause1 =>
      'Kernel thiết bị đã vá một phần (backport) cho lỗ hổng này, khiến cửa sổ UAF không ổn định';

  @override
  String get ghostKeyDiagInjectRootdNotReadyCause2 =>
      'Tải hệ thống làm lệch thời điểm của điều kiện tranh chấp (race)';

  @override
  String get ghostKeyDiagInjectRootdNotReadySuggestion1 =>
      'Khởi động lại thiết bị rồi thử thêm 1-2 lần';

  @override
  String get ghostKeyDiagInjectRootdNotReadySuggestion2 =>
      'Nếu lần nào cũng quá thời gian ở cùng một vị trí, có thể kernel đã được vá; hãy ghi lại model và phiên bản kernel để phản hồi';

  @override
  String get ghostKeyDiagInjectOffsetTableMissingTitle =>
      'Bảng offset kernel chưa được tải: thao tác tiêm thiếu dữ liệu profile';

  @override
  String get ghostKeyDiagInjectOffsetTableMissingCause1 =>
      'Chưa nhập profile, hoặc file profile đã nhập bị hỏng';

  @override
  String get ghostKeyDiagInjectOffsetTableMissingCause2 =>
      'Profile không khớp với kernel hiện tại nên bị engine từ chối';

  @override
  String get ghostKeyDiagInjectOffsetTableMissingSuggestion1 =>
      'Nhập lại profile tương ứng với phiên bản kernel (trích xuất từ boot.img)';

  @override
  String get ghostKeyDiagInjectTaskLeakFailedTitle =>
      'Rò rỉ địa chỉ task_struct thất bại: không tìm thấy bản ghi cấp phát slab của task_struct trong cửa sổ quét';

  @override
  String get ghostKeyDiagInjectTaskLeakFailedCause1 =>
      'Kích thước cache của task_struct không khớp với sizeof(task_struct) theo BTF: cache được tạo bằng kmem_cache_create_usercopy(\"task_struct\", arch_task_struct_size, 0x40, ...), trong đó arch_task_struct_size là biến runtime mà nhà sản xuất có thể mở rộng thêm bằng android_arch_task_struct_size= (tối đa 0x400)';

  @override
  String get ghostKeyDiagInjectTaskLeakFailedCause2 =>
      'Sự kiện kmem_cache_alloc chưa được bật (tracefs không ghi được / bị SELinux từ chối)';

  @override
  String get ghostKeyDiagInjectTaskLeakFailedCause3 =>
      'fork rơi vào CPU không được đọc (việc quét theo đúng số lõi thực tế nên về lý thuyết không xảy ra)';

  @override
  String get ghostKeyDiagInjectTaskLeakFailedSuggestion1 =>
      'Khởi động lại thiết bị rồi thử lại';

  @override
  String get ghostKeyDiagInjectTaskLeakFailedSuggestion2 =>
      'Trong nhật ký, [task] raw=0 nghĩa là sự kiện chưa được bật; raw>0 nhưng hits=0 nghĩa là cửa sổ kích thước không đúng, hãy lưu lại dòng [task] sizes= để tiện kiểm tra';

  @override
  String get ghostKeyDiagVerifyFailedTitle =>
      'Xác minh root tạm thời thất bại: sau khi kênh leo thang được thiết lập, kiểm tra su không đạt';

  @override
  String get ghostKeyDiagVerifyFailedCause1 =>
      'Việc ghi đè thông tin xác thực ở giai đoạn tiêm chưa hoàn chỉnh (điều kiện tranh chấp ở bước trước chỉ thành công một phần)';

  @override
  String get ghostKeyDiagVerifyFailedCause2 =>
      'Tiến trình con xác minh bị SELinux hoặc chính sách hệ thống chặn';

  @override
  String get ghostKeyDiagVerifyFailedSuggestion1 =>
      'Khởi động lại thiết bị rồi chạy lại toàn bộ quy trình';

  @override
  String get ghostKeyDiagVerifyFailedSuggestion2 =>
      'Kiểm tra trạng thái SELinux (Cài đặt → Tùy chọn nhà phát triển), không ép chuyển sang Permissive';

  @override
  String get ghostKeyDiagKsuAlreadyLiveTitle =>
      'Module kernel đang thường trú: module cũ vẫn còn trong bộ nhớ, late-load bị bỏ qua';

  @override
  String get ghostKeyDiagKsuAlreadyLiveCause1 =>
      'Module kernel được tiêm từ lần leo thang trước vẫn còn hoạt động';

  @override
  String get ghostKeyDiagKsuAlreadyLiveSuggestion1 =>
      'Khởi động lại thiết bị rồi chạy lại, trình quản lý mới nhận ra lần tiếp quản mới';

  @override
  String get ghostKeyDiagKsuAlreadyLiveSuggestion2 =>
      'Nếu chỉ cần dùng root thì không cần chạy lại — hiện đã ở trạng thái root tạm thời';

  @override
  String get ghostKeyDiagKsuModuleAbsentTitle =>
      'KSU late-load thất bại: module không xuất hiện trong /proc/modules';

  @override
  String get ghostKeyDiagKsuModuleAbsentCause1 =>
      'Phiên bản trình quản lý root / ksud trên thiết bị quá cũ, KMI không khớp';

  @override
  String get ghostKeyDiagKsuModuleAbsentCause2 =>
      'Đường dẫn nạp module bị kernel giới hạn';

  @override
  String get ghostKeyDiagKsuModuleAbsentSuggestion1 =>
      'Cập nhật trình quản lý root trên thiết bị lên phiên bản mới nhất';

  @override
  String get ghostKeyDiagKsuModuleAbsentSuggestion2 =>
      'Thử lại một lần; nếu liên tục thất bại, hãy lưu nhật ký và ghi chú phiên bản trình quản lý';

  @override
  String get ghostKeyDiagKsuKsudMissingTitle =>
      'Không tìm thấy ksud: trình quản lý root đang chọn không có ksud khả dụng';

  @override
  String get ghostKeyDiagKsuKsudMissingCause1 =>
      'Chưa cài trình quản lý root, hoặc chưa chọn nó trong khung nhỏ ở góc trên bên phải';

  @override
  String get ghostKeyDiagKsuKsudMissingCause2 =>
      'ksud của trình quản lý đó không tương thích với kiến trúc hiện tại, hoặc thư viện của nó đã bị hỏng';

  @override
  String get ghostKeyDiagKsuKsudMissingSuggestion1 =>
      'Hãy cài một trình quản lý root và chọn nó trong khung nhỏ ở góc trên bên phải, sau đó chạy lại quy trình';

  @override
  String get ghostKeyDiagHostShizukuUnavailableTitle =>
      'Môi trường Shizuku gặp sự cố: tiến trình chủ không thể khởi chạy quy trình leo thang';

  @override
  String get ghostKeyDiagHostShizukuUnavailableCause1 =>
      'Dịch vụ Shizuku chưa khởi động (chưa bật gỡ lỗi không dây hoặc adb chưa kết nối)';

  @override
  String get ghostKeyDiagHostShizukuUnavailableCause2 =>
      'Người dùng đã từ chối cấp quyền Shizuku cho ứng dụng này';

  @override
  String get ghostKeyDiagHostShizukuUnavailableSuggestion1 =>
      'Mở ứng dụng Shizuku và đảm bảo dịch vụ đang chạy (dùng gỡ lỗi không dây hoặc adb đều được)';

  @override
  String get ghostKeyDiagHostShizukuUnavailableSuggestion2 =>
      'Yêu cầu cấp quyền lại trong ứng dụng này và cho phép';

  @override
  String get ghostKeyDiagFallbackExit2Title =>
      'Quy trình dừng (exit=2): giải offset KASLR thất bại và không khớp với bất kỳ mẫu lỗi con nào đã biết';

  @override
  String get ghostKeyDiagFallbackExit2Cause1 =>
      'Hiệu chuẩn A không giải được địa chỉ gốc kernel đáng tin từ mẫu k_itimer (điểm lỗi phổ biến nhất)';

  @override
  String get ghostKeyDiagFallbackExit2Cause2 =>
      'Bố cục kernel hiện tại không khớp với profile đã chọn (vừa OTA/khởi động lại, hoặc phiên bản profile không trùng, khiến offset timer_link/cred_link sai)';

  @override
  String get ghostKeyDiagFallbackExit2Cause3 =>
      'Việc lấy mẫu tracefs bị gián đoạn do môi trường gặp sự cố (SELinux chặn / Shizuku mất quyền / tải hệ thống bất thường)';

  @override
  String get ghostKeyDiagFallbackExit2Cause4 =>
      'Hoặc lần thất bại này thuộc biến thể mới mà bộ chẩn đoán chưa xử lý (mã thoát là 2 nhưng chuỗi nhật ký không khớp quy tắc nào)';

  @override
  String get ghostKeyDiagFallbackExit2Suggestion1 =>
      'Khởi động lại thiết bị rồi thử lại — KASLR thay đổi mỗi lần khởi động, nên chạy lại thường giải quyết được';

  @override
  String get ghostKeyDiagFallbackExit2Suggestion2 =>
      'Xác nhận đang chạy bản build mới nhất (1.1.5), và profile được trích xuất từ boot.img của chính máy, bản release khớp chính xác với kernel hiện tại';

  @override
  String get ghostKeyDiagFallbackExit2Suggestion3 =>
      'Đừng chỉ thử lại: hãy lưu toàn bộ nội dung trang “Nhật ký chạy” (đặc biệt là các dòng có [calib_a] / [calib_b]) để tiện xác định vấn đề tương thích kernel';

  @override
  String ghostKeyDiagFallbackGenericTitle(int exit) {
    return 'Quy trình dừng (exit=$exit): không khớp với mẫu lỗi đã biết nào';
  }

  @override
  String get ghostKeyDiagFallbackGenericCause1 =>
      'Cửa sổ tranh chấp nhạy về thời gian không trúng, hoặc môi trường gặp sự cố tạm thời';

  @override
  String get ghostKeyDiagFallbackGenericSuggestion1 =>
      'Đừng chỉ thử lại: hãy sao chép và lưu toàn bộ nội dung trang “Nhật ký chạy” để tiện xác định vấn đề tương thích kernel';

  @override
  String get ghostKeyDiagFallbackGenericSuggestion2 =>
      'Nếu liên tục thất bại, hãy khởi động lại thiết bị rồi thử lại; nếu vẫn thất bại, hãy lưu nhật ký chạy để tiện kiểm tra';

  @override
  String get settingsFollowAuthorSection => 'Theo dõi tác giả';

  @override
  String get settingsCreatorPlatformsTitle => 'Nền tảng của tác giả';

  @override
  String get settingsTutorialTitle => 'Hướng dẫn sử dụng';

  @override
  String get settingsTutorialSubtitle =>
      'Xem video hướng dẫn trên các nền tảng của tác giả';

  @override
  String get settingsCommunityGroupTitle => 'Nhóm trao đổi';

  @override
  String get settingsCommunityGroupSubtitle =>
      'Tham gia nhóm trao đổi để được hỗ trợ';

  @override
  String get settingsCreatorPlatformsIntro =>
      'Chọn một nền tảng để theo dõi nội dung và cập nhật mới nhất của tác giả.';

  @override
  String get settingsWechatTitle => 'WeChat Channel';

  @override
  String get settingsFeatureWishTitle => 'Đề xuất tính năng';

  @override
  String get settingsFeatureWishSubtitle =>
      'Ủng hộ tác giả và đề xuất tính năng mới';

  @override
  String get featureWishDialogDesc =>
      'Quét mã để ủng hộ tác giả, sau đó gửi ý tưởng tính năng của bạn trên GitHub.';

  @override
  String get featureWishIssueButton => 'Gửi Issue tính năng';

  @override
  String get featureWishNetworkTip =>
      'Vui lòng mở bằng môi trường mạng phù hợp';

  @override
  String get platformFacebook => 'Facebook';

  @override
  String get platformTiktok => 'TikTok';

  @override
  String get platformDouyin => 'Douyin';

  @override
  String get platformBilibili => 'Bilibili';

  @override
  String get platformYoutube => 'YouTube';

  @override
  String get chatPromptExpandTooltip => 'Mở rộng prompt';

  @override
  String get chatPromptExpandTitle => 'Mở rộng prompt';

  @override
  String get chatPromptExpandSubtitle =>
      'Viết lại yêu cầu thành prompt chi tiết để AI hiểu đúng và làm gọn hơn.';

  @override
  String get chatPromptExpandWorking => 'Đang mở rộng…';

  @override
  String get chatPromptExpandApply => 'Dùng bản này';

  @override
  String get chatPromptExpandRetry => 'Tạo lại';

  @override
  String get chatPromptExpandLocalNote =>
      'AI chưa sẵn sàng nên đang dùng mẫu có sẵn.';

  @override
  String get chatPromptExpandFailedNote =>
      'Không gọi được mô hình nên đang dùng mẫu có sẵn.';

  @override
  String get promptExpandSectionGoal => 'Mục tiêu';

  @override
  String get promptExpandSectionContext => 'Cần kiểm tra trên thiết bị trước';

  @override
  String get promptExpandSectionSteps => 'Cách làm';

  @override
  String get promptExpandSectionConstraints => 'Ràng buộc';

  @override
  String get promptExpandSectionOutput => 'Cách trả lời';

  @override
  String get promptExpandContextDevice =>
      'Model, phiên bản Android, kernel và mức vá bảo mật của thiết bị đang chạy ứng dụng.';

  @override
  String get promptExpandContextChannel =>
      'Trạng thái ROOT và kênh lệnh đang dùng (ADB hoặc Stellar).';

  @override
  String get promptExpandStepInspect =>
      'Đọc các thông tin cần thiết bằng công cụ trước khi kết luận.';

  @override
  String get promptExpandStepVerify =>
      'Đối chiếu kết quả với nguồn phù hợp (OTA, cộng đồng, tài liệu) và nêu rõ nguồn.';

  @override
  String get promptExpandStepAnswer =>
      'Chốt phương án phù hợp nhất với thiết bị này và nêu bước tiếp theo.';

  @override
  String get promptExpandConstraintTools =>
      'Chỉ kết luận từ kết quả công cụ, không đoán.';

  @override
  String get promptExpandConstraintNoExternal =>
      'Không đề xuất công cụ hay phương pháp nằm ngoài danh sách công cụ có sẵn.';

  @override
  String get promptExpandConstraintBrief =>
      'Không lan man, không nhắc lại yêu cầu.';

  @override
  String get promptExpandOutputConclusion => 'Kết luận trước, chi tiết sau.';

  @override
  String get promptExpandOutputEvidence =>
      'Nêu đã kiểm tra gì và còn thiếu gì.';

  @override
  String get aiPresetTitle => 'Mẫu nhà cung cấp miễn phí';

  @override
  String get aiPresetHint =>
      'Chọn mẫu sẽ điền sẵn địa chỉ, giao thức và mô hình gợi ý; bạn chỉ cần thêm API Key. Hạn mức do nhà cung cấp quy định, nút làm mới sẽ lấy danh sách mô hình hiện tại.';

  @override
  String get aiPresetGetKey => 'Lấy API Key';

  @override
  String get aiPresetKindFreeNoCard => 'Miễn phí, không cần thẻ';

  @override
  String get aiPresetKindFreeTier => 'Hạn mức miễn phí';

  @override
  String get aiPresetKindSelfHosted => 'Cổng tự host';

  @override
  String get aiPresetLocalHint =>
      'Chạy 9router trên máy tính và kết nối Kiro trước, rồi thay localhost bằng IP LAN của máy tính, ví dụ http://192.168.1.10:20128/v1';

  @override
  String aiPresetLimits(String limits) {
    return 'Hạn mức: $limits';
  }

  @override
  String get chatSkillsTitle => 'Kỹ năng & tài liệu';

  @override
  String get chatSkillsEntrySubtitle =>
      'Bổ sung kỹ năng và tài liệu cho trò chuyện';

  @override
  String chatSkillsEntryActive(int count) {
    return 'Đang bật $count mục';
  }

  @override
  String get chatSkillsEnabledSwitch => 'Dùng trong trò chuyện';

  @override
  String chatSkillsSummary(int count, String size) {
    return '$count mục đang bật, khoảng $size ngữ cảnh';
  }

  @override
  String get chatSkillsDisabledHint =>
      'Đang tắt, trò chuyện không nhận nội dung kỹ năng nào';

  @override
  String get chatSkillsSection => 'Tất cả mục';

  @override
  String get chatSkillsEmpty =>
      'Chưa có mục nào. Nhấn + để thêm kỹ năng có sẵn, nhập file .md hoặc dán link.';

  @override
  String get chatSkillsAdd => 'Thêm';

  @override
  String get chatSkillsAddBuiltin => 'Kỹ năng có sẵn';

  @override
  String get chatSkillsAddBuiltinHint =>
      'Bộ quy trình sẵn: suy luận, chẩn đoán, review';

  @override
  String get chatSkillsAddFile => 'Nhập file .md';

  @override
  String get chatSkillsAddFileHint =>
      'Chọn được nhiều file, lưu thành tài liệu tham chiếu';

  @override
  String get chatSkillsAddLink => 'Nhập từ link';

  @override
  String get chatSkillsAddLinkHint => 'Dán link trang GitHub hoặc link raw';

  @override
  String get chatSkillsAddLinkField => 'Link file';

  @override
  String get chatSkillsAddLinkAction => 'Nhập';

  @override
  String get chatSkillsLinkInvalid => 'Link không hợp lệ, cần http hoặc https';

  @override
  String chatSkillsLinkFailed(String error) {
    return 'Tải thất bại: $error';
  }

  @override
  String chatSkillsFileFailed(String name) {
    return 'Không đọc được $name';
  }

  @override
  String chatSkillsImportSuccess(int count) {
    return 'Đã nhập $count mục';
  }

  @override
  String get chatSkillsBuiltinAdded => 'Đã thêm';

  @override
  String get chatSkillsDeleted => 'Đã xoá';

  @override
  String get chatSkillsDelete => 'Xoá';

  @override
  String chatSkillsTooMany(int count) {
    return 'Chỉ giữ tối đa $count mục, xoá bớt rồi thêm';
  }

  @override
  String chatSkillsTooLarge(int kb) {
    return 'Nội dung vượt $kb KB, hãy rút gọn trước';
  }

  @override
  String get chatSkillsEmptyContent => 'File không có nội dung đọc được';

  @override
  String chatSkillsLoadFailed(String error) {
    return 'Đọc thất bại: $error';
  }

  @override
  String chatSkillsMeta(String kind, String size) {
    return '$kind · $size';
  }

  @override
  String get chatSkillKindSkill => 'Kỹ năng';

  @override
  String get chatSkillKindDocument => 'Tài liệu';

  @override
  String get chatAgentsTitle => 'Agent thông minh';

  @override
  String get chatAgentsAdd => 'Thêm agent';

  @override
  String get chatAgentsSection => 'Danh sách agent';

  @override
  String get chatAgentsNone => 'Không dùng agent';

  @override
  String get chatAgentsNoneHint => 'Trả lời theo mặc định của ứng dụng';

  @override
  String get chatAgentsHint =>
      'Agent quyết định vai trò và quy trình cho cả hội thoại; kỹ năng và tài liệu vẫn được ghép thêm.';

  @override
  String chatAgentsActive(String name) {
    return 'Đang dùng: $name';
  }

  @override
  String get chatAgentsEmpty =>
      'Chưa có agent nào. Nhấn + để thêm agent có sẵn, nhập file .md hoặc dán link.';

  @override
  String get chatAgentsView => 'Xem nội dung';

  @override
  String get chatAgentsDelete => 'Xoá agent';

  @override
  String get chatAgentsDeleted => 'Đã xoá agent';

  @override
  String get chatAgentsManage => 'Quản lý agent';

  @override
  String get chatAgentsEntrySubtitle =>
      'Chọn vai trò và quy trình cho hội thoại';

  @override
  String get chatAgentsAddBuiltin => 'Agent có sẵn';

  @override
  String get chatAgentsAddBuiltinHint =>
      'ReAct, sửa lỗi, kiểm tra máy, nghiên cứu';

  @override
  String get chatSkillKindAgent => 'Agent';

  @override
  String get chatAgentsComposerTooltip => 'Chọn agent';

  @override
  String get susfsTitle => 'SusFS';

  @override
  String get susfsSectionTitle => 'Công cụ ROOT';

  @override
  String get susfsEntrySubtitle => 'Xem và điều khiển susfs';

  @override
  String get susfsRefresh => 'Làm mới';

  @override
  String susfsProbeFailed(String error) {
    return 'Đọc thất bại: $error';
  }

  @override
  String get susfsAvailable => 'SusFS đã sẵn sàng';

  @override
  String get susfsUnavailable => 'Không thấy SusFS';

  @override
  String get susfsProbeError => 'Kênh lệnh chưa sẵn sàng';

  @override
  String get susfsEnabled => 'Đang bật';

  @override
  String get susfsDisabled => 'Đang tắt';

  @override
  String get susfsBinary => 'ksu_susfs';

  @override
  String get susfsKernelVersion => 'Bản kernel';

  @override
  String get susfsToolVersion => 'Bản công cụ';

  @override
  String get susfsCommands => 'Lệnh hỗ trợ';

  @override
  String get susfsMissingHint =>
      'Kernel này chưa có susfs, hoặc chưa cài module ksu_susfs. Muốn điều khiển cần kernel đã vá susfs và module userspace cung cấp ksu_susfs.';

  @override
  String get susfsToggles => 'Bật/tắt nhanh';

  @override
  String get susfsEnableLog => 'Ghi log';

  @override
  String get susfsHideMounts => 'Ẩn mount cho mọi tiến trình';

  @override
  String get susfsAvcSpoof => 'Giả log AVC';

  @override
  String get susfsOn => 'Bật';

  @override
  String get susfsOff => 'Tắt';

  @override
  String get susfsUnameSpoof => 'Giả chuỗi uname';

  @override
  String get susfsUnameHint =>
      'Nhập kernel release và version muốn giả, có hiệu lực tới khi khởi động lại.';

  @override
  String get susfsUnameRelease => 'uname release';

  @override
  String get susfsUnameVersion => 'uname version';

  @override
  String get susfsApply => 'Áp dụng';

  @override
  String get susfsSusPath => 'Ẩn đường dẫn';

  @override
  String get susfsPathHint =>
      'Điền đường dẫn tuyệt đối; chỉ ẩn khỏi tiến trình không có root.';

  @override
  String get susfsPathField => 'Đường dẫn';

  @override
  String get susfsConfirmTitle => 'Chạy bằng root?';

  @override
  String susfsConfirmBody(String command) {
    return 'Sẽ chạy: $command';
  }

  @override
  String get susfsApplied => 'Đã chạy xong';

  @override
  String get susfsRawShow => 'ksu_susfs show';

  @override
  String get susfsRawUsage => 'Danh sách lệnh (help)';

  @override
  String get fridaTitle => 'Frida';

  @override
  String get fridaEntrySubtitle =>
      'Quản lý frida-server, chạy script hook, xem log';

  @override
  String get fridaRefresh => 'Làm mới';

  @override
  String fridaProbeFailed(String error) {
    return 'Không dò được Frida: $error';
  }

  @override
  String get fridaAvailable => 'frida-server đã sẵn sàng';

  @override
  String get fridaMissing => 'Không thấy frida-server';

  @override
  String get fridaMissingHint =>
      'Chép frida-server đúng kiến trúc máy vào /data/local/tmp, chmod 755 rồi quay lại trang này làm mới. Ứng dụng không tự tải hay đóng gói binary: một binary lạ chạy bằng root là trao cả máy cho người khác.';

  @override
  String get fridaRunning => 'Đang chạy';

  @override
  String get fridaStopped => 'Chưa chạy';

  @override
  String get fridaStart => 'Khởi động';

  @override
  String get fridaStop => 'Dừng';

  @override
  String get fridaServerPath => 'frida-server';

  @override
  String get fridaVersion => 'Phiên bản';

  @override
  String get fridaPid => 'PID';

  @override
  String get fridaInjectPath => 'frida-inject';

  @override
  String get fridaInjectMissing =>
      'Không thấy frida-inject, cần nó để tiêm script vào tiến trình đích.';

  @override
  String get fridaTarget => 'Gói / tiến trình đích';

  @override
  String get fridaScript => 'Script (.js)';

  @override
  String get fridaTemplateJava => 'Mẫu Java';

  @override
  String get fridaTemplateNative => 'Mẫu native';

  @override
  String get fridaRun => 'Chạy script';

  @override
  String get fridaConfirmTitle => 'Xác nhận chạy';

  @override
  String get fridaConfirmBody =>
      'Thao tác này khởi động frida-server bằng root hoặc tiêm script vào tiến trình đích. Chỉ dùng trên ứng dụng bạn sở hữu hoặc được phép kiểm thử.';

  @override
  String get fridaOutput => 'Kết quả';

  @override
  String get fridaLogs => 'Log gần đây';

  @override
  String get fridaLoadLogs => 'Lấy log';

  @override
  String get fridaNeedTarget => 'Nhập tên gói hoặc tiến trình trước.';

  @override
  String get fridaScriptEmpty => 'Script đang trống.';

  @override
  String get fridaAutoInstall => 'Tự cài Frida';

  @override
  String get fridaAutoInstallTitle => 'Cài Frida từ GitHub chính thức';

  @override
  String get fridaAutoInstallBody =>
      'Sẽ tải frida-server và frida-inject đúng kiến trúc máy (khoảng 40–60 MB) từ release chính thức github.com/frida/frida, giải nén ngay trong ứng dụng, ghi vào /data/local/tmp và chmod 755. Cần mạng; binary là bản chính thức, không chỉnh sửa.';

  @override
  String get fridaInstallDetect => 'Đang dò kiến trúc thiết bị…';

  @override
  String get fridaInstallResolve => 'Đang tìm bản Frida mới nhất…';

  @override
  String fridaInstallDownloading(String name, String percent) {
    return 'Đang tải $name ($percent)';
  }

  @override
  String fridaInstallDecompressing(String name) {
    return 'Đang giải nén $name…';
  }

  @override
  String fridaInstallPushing(String name) {
    return 'Đang ghi vào thiết bị: $name';
  }

  @override
  String fridaInstallDone(String version, String arch) {
    return 'Đã cài frida-server $version ($arch)';
  }

  @override
  String fridaInstallFailed(String error) {
    return 'Cài đặt thất bại: $error';
  }

  @override
  String get fridaInstallUnknownArch =>
      'Không nhận ra kiến trúc CPU của thiết bị nên chưa cài gì.';

  @override
  String get fridaInstallNotElf =>
      'Tệp tải về không phải binary Frida hợp lệ nên đã dừng cài.';

  @override
  String get fridaInstallPushTimeout =>
      'Ghi vào thiết bị quá thời gian chờ, tệp có thể chưa trọn vẹn. Thử lại.';

  @override
  String fridaInstallDownloadFailed(String error) {
    return 'Tải thất bại: $error';
  }

  @override
  String fridaInstallPushFailed(String error) {
    return 'Ghi vào thiết bị thất bại: $error';
  }

  @override
  String get channelNotReadyHint =>
      'Trang này cần kênh lệnh: bật Gỡ lỗi không dây và ghép nối, hoặc bật dịch vụ Stellar ở trang chủ, rồi quay lại bấm làm mới.';

  @override
  String get channelOpenHome => 'Mở trang chủ';

  @override
  String get fridaPickTarget => 'Chọn app đang chạy';

  @override
  String get fridaTargetsTitle => 'Tiến trình đang chạy';

  @override
  String get fridaNoTargets =>
      'Không thấy tiến trình ứng dụng nào. Mở app rồi thử lại.';

  @override
  String get fridaForeground => 'đang mở';

  @override
  String get fridaLaunchApp => 'Mở app';

  @override
  String get stellarAutostartTitle => 'Tự chạy khi khởi động máy';

  @override
  String get stellarAutostartHint =>
      'Ghi script root vào /data/adb/service.d để Stellar tự bật sau mỗi lần khởi động; không phải ghép lại ADB mỗi lần.';

  @override
  String get stellarAutostartInstalled =>
      'Đã cài — máy sẽ tự bật Stellar sau lần khởi động kế tiếp.';

  @override
  String get stellarAutostartRemoved => 'Đã gỡ script tự chạy.';

  @override
  String stellarAutostartFailed(String error) {
    return 'Không ghi được script tự chạy: $error';
  }

  @override
  String get stellarAutostartNoChannel =>
      'Chưa có kênh lệnh nên chưa đọc/ghi được script. Ghép ADB hoặc bật Stellar một lần rồi thử lại.';

  @override
  String get binaryLabTitle => 'Phân tích tệp';

  @override
  String get binaryLabEntrySubtitle => 'Đọc, tìm chuỗi, vá và giải mã .so/.lua';

  @override
  String get binaryLabPath => 'Đường dẫn tệp trên máy';

  @override
  String get binaryLabProbe => 'Dò tệp';

  @override
  String get binaryLabStrings => 'Tìm chuỗi';

  @override
  String get binaryLabPattern => 'Mẫu (regex)';

  @override
  String get binaryLabHex => 'Đọc hex';

  @override
  String get binaryLabOffset => 'Offset';

  @override
  String get binaryLabLength => 'Độ dài';

  @override
  String get binaryLabBytes => 'Byte hex';

  @override
  String get binaryLabPatch => 'Vá byte';

  @override
  String get binaryLabDecode => 'Giải mã';

  @override
  String get binaryLabKey => 'Khoá (text / hex / text:…)';

  @override
  String get binaryLabTextLoad => 'Đọc text';

  @override
  String get binaryLabTextSave => 'Lưu text';

  @override
  String get binaryLabEditor => 'Nội dung text (.lua)';

  @override
  String get binaryLabNeedPath => 'Nhập đường dẫn tệp trước.';

  @override
  String get binaryLabDisasm => 'Disassemble';

  @override
  String get toolchainTitle => 'Toolchain Java/C++/Rust';

  @override
  String get toolchainEntrySubtitle => 'Xem và cài công cụ build cho terminal';

  @override
  String get toolchainRefresh => 'Làm mới';

  @override
  String get toolchainJava => 'Java';

  @override
  String get toolchainCpp => 'C / C++';

  @override
  String get toolchainRust => 'Rust';

  @override
  String get toolchainMissing => 'thiếu';

  @override
  String get toolchainInstall => 'Cài qua Termux';

  @override
  String get toolchainNote =>
      'App không đóng gói JDK/rustc (hàng trăm MB); cài qua Termux một lần rồi terminal dùng lại. Thiếu Termux thì cài từ F-Droid.';

  @override
  String toolchainInstalled(String tool) {
    return 'Đã cài $tool';
  }

  @override
  String get toolchainInstallFailed =>
      'Cài thất bại — xem log trong cửa sổ kết quả.';

  @override
  String get toolchainNoTermux =>
      'Chưa có Termux — cài Termux từ F-Droid trước.';

  @override
  String get settingsGithubSection => 'GitHub';

  @override
  String get githubTitle => 'GitHub';

  @override
  String get githubEntrySubtitle =>
      'Quản lý repo, duyệt tệp và commit ngay trong app';

  @override
  String get githubSignInTitle => 'Kết nối GitHub';

  @override
  String get githubSignInSubtitle =>
      'Dán personal access token để quản lý repository và sửa tệp ngay trong app.';

  @override
  String get githubTokenLabel => 'Personal access token';

  @override
  String get githubTokenHint => 'ghp_… hoặc github_pat_…';

  @override
  String get githubSignInAction => 'Kết nối';

  @override
  String get githubSigningIn => 'Đang kiểm tra token…';

  @override
  String get githubTokenScopeTitle => 'Quyền cần cấp';

  @override
  String get githubTokenScopeBody =>
      'Classic token: chọn scope repo (và delete_repo nếu muốn xoá repository). Fine-grained token: cấp Contents (Read and write), Metadata (Read) và Administration (Read and write) cho các repository bạn muốn quản lý.';

  @override
  String get githubTokenPrivacy =>
      'Token được lưu trong kho bảo mật của thiết bị và chỉ gửi tới api.github.com.';

  @override
  String get githubCreateToken => 'Tạo token trên GitHub';

  @override
  String get githubOpenTokenPageFailed => 'Không mở được liên kết';

  @override
  String get githubSignOut => 'Ngắt kết nối';

  @override
  String githubRepositoryCount(int count) {
    return '$count repository';
  }

  @override
  String get githubSearchHint => 'Tìm repository của bạn';

  @override
  String get githubFilterAll => 'Tất cả';

  @override
  String get githubFilterPublic => 'Công khai';

  @override
  String get githubFilterPrivate => 'Riêng tư';

  @override
  String get githubSortUpdated => 'Mới cập nhật';

  @override
  String get githubSortName => 'Tên A→Z';

  @override
  String get githubSortCreated => 'Mới tạo';

  @override
  String get githubSortTooltip => 'Sắp xếp';

  @override
  String get githubRefresh => 'Làm mới';

  @override
  String get githubCreateRepo => 'Tạo repository';

  @override
  String get githubNoRepos =>
      'Chưa có repository nào. Tạo repository đầu tiên để bắt đầu.';

  @override
  String get githubNoReposMatch => 'Không có repository khớp tìm kiếm.';

  @override
  String get githubLoadMoreFailed => 'Không tải thêm được. Chạm để thử lại.';

  @override
  String get githubPrivate => 'Riêng tư';

  @override
  String get githubPublic => 'Công khai';

  @override
  String get githubArchived => 'Lưu trữ';

  @override
  String get githubRepoNameLabel => 'Tên repository';

  @override
  String get githubRepoNameHint => 'my-project';

  @override
  String get githubRepoDescriptionLabel => 'Mô tả (tuỳ chọn)';

  @override
  String get githubRepoPrivateLabel => 'Repository riêng tư';

  @override
  String get githubRepoPrivateHint => 'Chỉ bạn và người được mời thấy.';

  @override
  String get githubRepoAutoInitLabel => 'Khởi tạo với README';

  @override
  String get githubCreateAction => 'Tạo';

  @override
  String get githubSave => 'Lưu';

  @override
  String get githubCancel => 'Huỷ';

  @override
  String get githubRepoNameInvalid =>
      'Tên chỉ gồm chữ, số, dấu chấm, gạch ngang hoặc gạch dưới (tối đa 100 ký tự).';

  @override
  String githubRepoCreated(String name) {
    return 'Đã tạo $name';
  }

  @override
  String githubCreateRepoFailed(String reason) {
    return 'Tạo repository thất bại: $reason';
  }

  @override
  String get githubTabOverview => 'Tổng quan';

  @override
  String get githubTabFiles => 'Tệp';

  @override
  String get githubTabCommits => 'Commit';

  @override
  String get githubOpenOnGithub => 'Mở trên GitHub';

  @override
  String get githubCopyCloneUrl => 'Sao chép URL clone';

  @override
  String get githubCloneUrlCopied => 'Đã sao chép URL clone';

  @override
  String get githubCopyPath => 'Sao chép đường dẫn';

  @override
  String get githubPathCopied => 'Đã sao chép đường dẫn';

  @override
  String get githubEditRepo => 'Sửa thông tin';

  @override
  String get githubDeleteRepo => 'Xoá repository';

  @override
  String get githubDeleteRepoTitle => 'Xoá repository?';

  @override
  String githubDeleteRepoBody(String name) {
    return 'Thao tác này xoá vĩnh viễn $name trên GitHub và không thể hoàn tác.';
  }

  @override
  String githubDeleteRepoConfirmLabel(String name) {
    return 'Gõ $name để xác nhận';
  }

  @override
  String get githubDeleteAction => 'Xoá vĩnh viễn';

  @override
  String get githubRepoDeleted => 'Đã xoá repository';

  @override
  String githubDeleteRepoFailed(String reason) {
    return 'Xoá repository thất bại: $reason';
  }

  @override
  String get githubRepoDescEmpty => 'Chưa có mô tả.';

  @override
  String get githubReadmeEmpty => 'Repository chưa có README.';

  @override
  String get githubReadmeFailed => 'Không tải được README.';

  @override
  String get githubDetails => 'Thông tin';

  @override
  String get githubVisibility => 'Hiển thị';

  @override
  String get githubLanguage => 'Ngôn ngữ';

  @override
  String get githubIssuesCount => 'Issue đang mở';

  @override
  String get githubSize => 'Dung lượng';

  @override
  String get githubHomepage => 'Trang chủ';

  @override
  String get githubOwner => 'Chủ sở hữu';

  @override
  String get githubNotSet => 'Chưa đặt';

  @override
  String get githubDangerZone => 'Vùng nguy hiểm';

  @override
  String get githubDangerZoneHint =>
      'Xoá repository sẽ xoá toàn bộ mã nguồn, issue và lịch sử.';

  @override
  String get githubEditRepoTitle => 'Sửa thông tin repository';

  @override
  String get githubSaved => 'Đã lưu thay đổi';

  @override
  String githubSaveFailed(String reason) {
    return 'Lưu thất bại: $reason';
  }

  @override
  String get githubRepoHomepageLabel => 'Trang chủ (tuỳ chọn)';

  @override
  String get githubArchivedLabel => 'Lưu trữ repository';

  @override
  String get githubArchivedHint => 'Repository lưu trữ chỉ đọc.';

  @override
  String get githubBranch => 'Nhánh';

  @override
  String get githubBranchTooltip => 'Chọn nhánh';

  @override
  String githubBranchesFailed(String reason) {
    return 'Không tải được nhánh: $reason';
  }

  @override
  String get githubEmptyDirectory => 'Thư mục trống.';

  @override
  String get githubAddFile => 'Thêm tệp';

  @override
  String get githubAddFileTitle => 'Tạo tệp mới';

  @override
  String get githubFilePathLabel => 'Đường dẫn tệp';

  @override
  String get githubFilePathHint => 'docs/readme.md';

  @override
  String get githubFilePathInvalid => 'Đường dẫn không hợp lệ.';

  @override
  String githubDirectoryFailed(String reason) {
    return 'Không tải được thư mục: $reason';
  }

  @override
  String get githubFileMenuDelete => 'Xoá';

  @override
  String get githubFileMenuOpen => 'Mở trên GitHub';

  @override
  String githubFileLoadFailed(String reason) {
    return 'Không tải được tệp: $reason';
  }

  @override
  String get githubFileBinary => 'Tệp nhị phân không thể sửa trong app.';

  @override
  String get githubFileTooLarge =>
      'Tệp quá lớn để sửa qua GitHub API (giới hạn 1 MB).';

  @override
  String get githubFileNotEditable => 'Không thể sửa tệp này trong app.';

  @override
  String get githubFileNewTitle => 'Tệp mới';

  @override
  String get githubFilePreview => 'Xem trước';

  @override
  String get githubCommitMessageLabel => 'Nội dung commit';

  @override
  String get githubCommitAction => 'Commit';

  @override
  String githubCommitSuccess(String sha) {
    return 'Đã commit $sha';
  }

  @override
  String githubCommitFailed(String reason) {
    return 'Commit thất bại: $reason';
  }

  @override
  String githubFileDeleted(String path) {
    return 'Đã xoá $path';
  }

  @override
  String get githubDeleteFileTitle => 'Xoá tệp?';

  @override
  String githubDeleteFileBody(String path, String branch) {
    return '$path sẽ bị xoá khỏi nhánh $branch.';
  }

  @override
  String get githubDeleteFileAction => 'Xoá tệp';

  @override
  String get githubUnsavedTitle => 'Bỏ thay đổi?';

  @override
  String get githubUnsavedBody =>
      'Bạn có thay đổi chưa commit. Rời trang sẽ mất các thay đổi này.';

  @override
  String get githubStay => 'Ở lại';

  @override
  String get githubLeave => 'Rời đi';

  @override
  String githubLinesCount(int count) {
    return '$count dòng';
  }

  @override
  String githubCharsCount(int count) {
    return '$count ký tự';
  }

  @override
  String githubCommitsFailed(String reason) {
    return 'Không tải được commit: $reason';
  }

  @override
  String get githubNoCommits => 'Chưa có commit.';

  @override
  String get githubRecentCommits => 'Commit gần đây';

  @override
  String get githubErrorUnauthorized =>
      'Token không hợp lệ hoặc đã hết hạn. Hãy ngắt kết nối và đăng nhập lại.';

  @override
  String get githubErrorForbidden => 'Token không đủ quyền cho thao tác này.';

  @override
  String get githubErrorNotFound => 'Không tìm thấy repository hoặc tệp.';

  @override
  String get githubErrorRateLimited =>
      'Đã chạm giới hạn API GitHub. Thử lại sau.';

  @override
  String githubErrorRateLimitedUntil(String time) {
    return 'Đã chạm giới hạn API GitHub. Thử lại sau $time.';
  }

  @override
  String get githubErrorConflict =>
      'Tệp đã thay đổi ở nơi khác. Tải lại rồi thử lại.';

  @override
  String githubErrorValidation(String reason) {
    return 'GitHub từ chối yêu cầu: $reason';
  }

  @override
  String get githubErrorNetwork =>
      'Không kết nối được GitHub. Kiểm tra mạng rồi thử lại.';

  @override
  String get githubErrorTooLarge => 'Tệp vượt giới hạn 1 MB của GitHub API.';

  @override
  String get githubErrorInvalidResponse => 'Phản hồi GitHub không hợp lệ.';

  @override
  String githubErrorUnknown(String reason) {
    return 'Đã xảy ra lỗi: $reason';
  }

  @override
  String get githubRetry => 'Thử lại';

  @override
  String get githubTimeJustNow => 'vừa xong';

  @override
  String githubTimeMinutes(int count) {
    return '$count phút trước';
  }

  @override
  String githubTimeHours(int count) {
    return '$count giờ trước';
  }

  @override
  String githubTimeDays(int count) {
    return '$count ngày trước';
  }

  @override
  String githubTimeMonths(int count) {
    return '$count tháng trước';
  }

  @override
  String githubTimeYears(int count) {
    return '$count năm trước';
  }

  @override
  String get githubTimeUnknown => 'không rõ';

  @override
  String get githubLoading => 'Đang tải…';

  @override
  String githubSignInFailed(String reason) {
    return 'Kết nối thất bại: $reason';
  }

  @override
  String get githubReadOnly => 'Chỉ đọc';

  @override
  String get githubAccountTooltip => 'Tài khoản GitHub';

  @override
  String get githubTokenVisible => 'Hiện token';

  @override
  String get githubTokenHidden => 'Ẩn token';

  @override
  String get githubCommitTitle => 'Commit thay đổi';

  @override
  String get githubCommitMessageRequired =>
      'Nội dung commit không được để trống.';

  @override
  String get githubDefaultBranchLabel => 'Nhánh mặc định';

  @override
  String get githubReadmeTitle => 'README';

  @override
  String get githubChatPickRepo => 'Chọn repo';

  @override
  String get githubChatChipTooltip => 'AI sẽ đọc và sửa repo này';

  @override
  String get githubChatSheetTitle => 'Repo cho AI trong chat';

  @override
  String get githubChatSignInHint =>
      'Đăng nhập GitHub trong Cài đặt → GitHub để chọn repository cho AI.';

  @override
  String get githubChatSignIn => 'Mở Cài đặt GitHub';

  @override
  String get githubChatSearch => 'Tìm repository';

  @override
  String get githubChatReposFailed =>
      'Không tải được repository — kiểm tra đăng nhập và mạng.';

  @override
  String get githubChatNoRepos => 'Không có repository nào khớp.';

  @override
  String get githubChatClear => 'Bỏ chọn repo';

  @override
  String get il2cppTitle => 'IL2CPP Dumper';

  @override
  String get il2cppSectionTitle => 'IL2CPP Dumper';

  @override
  String get il2cppEntrySubtitle => 'Chọn app và bóc tách metadata IL2CPP';

  @override
  String get il2cppIntro =>
      'Chọn một ứng dụng Unity IL2CPP đã cài; app đọc APK ngay trên máy để tìm libil2cpp.so và global-metadata.dat, rồi dump kiểu dữ liệu, phương thức, field và chuỗi. Mọi thao tác diễn ra trên thiết bị; chỉ phân tích ứng dụng bạn có quyền.';

  @override
  String get il2cppNoTarget => 'Chưa chọn ứng dụng';

  @override
  String get il2cppPickApp => 'Bấm để chọn ứng dụng cần phân tích';

  @override
  String get il2cppProbe => 'Phân tích';

  @override
  String get il2cppDump => 'Dump';

  @override
  String get il2cppDumpTitle => 'Dump metadata';

  @override
  String get il2cppClose => 'Đóng';

  @override
  String get il2cppApk => 'APK';

  @override
  String get il2cppMetadata => 'Metadata';

  @override
  String get il2cppVersion => 'Phiên bản';

  @override
  String get il2cppTypes => 'Kiểu dữ liệu';

  @override
  String get il2cppMethods => 'Phương thức';

  @override
  String get il2cppFields => 'Trường';

  @override
  String get il2cppImages => 'Assembly';

  @override
  String get il2cppLib => 'libil2cpp.so';

  @override
  String get il2cppCompressed => 'Nén';

  @override
  String get il2cppUncompressed => 'Giải nén';

  @override
  String get il2cppSearchHint => 'Tìm class / method';

  @override
  String get il2cppSearch => 'Tìm';

  @override
  String get il2cppMatched => 'Kết quả';

  @override
  String get il2cppAppsTitle => 'Chọn ứng dụng';

  @override
  String get il2cppAppsSearch => 'Tìm package';

  @override
  String get il2cppAppsFailed => 'Không đọc được danh sách ứng dụng.';

  @override
  String get il2cppAppsEmpty => 'Không có ứng dụng nào khớp.';

  @override
  String get il2cppPickAppChip => 'Chọn app';

  @override
  String get il2cppChipTooltip => 'Ứng dụng IL2CPP mục tiêu cho AI';

  @override
  String get il2cppEmptyPick => 'Chọn app IL2CPP';

  @override
  String get il2cppSelected => 'Đã chọn ứng dụng IL2CPP';

  @override
  String get il2cppNoneOption => 'Không chọn ứng dụng';

  @override
  String get il2cppClear => 'Bỏ chọn ứng dụng';

  @override
  String get il2cppCleared => 'Đã bỏ chọn ứng dụng IL2CPP';
}
