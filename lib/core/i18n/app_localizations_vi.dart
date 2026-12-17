// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get productName => 'CryptoPilot';

  @override
  String get productTagline => 'Hệ thống hỗ trợ giao dịch crypto';

  @override
  String get commonLoading => 'Đang tải…';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonClose => 'Đóng';

  @override
  String msg01(String field) {
    return 'Trường $field là bắt buộc.';
  }

  @override
  String get msg02 => 'Vui lòng nhập địa chỉ email hợp lệ.';

  @override
  String get msg03 =>
      'Mật khẩu dài 8-64 ký tự, gồm chữ hoa, chữ thường và chữ số.';

  @override
  String get msg04 => 'Email này đã được đăng ký.';

  @override
  String msg05(String email) {
    return 'Đã tạo tài khoản. Vui lòng kiểm tra $email để xác minh tài khoản.';
  }

  @override
  String get msg07 => 'Liên kết không hợp lệ hoặc đã hết hạn.';

  @override
  String get msg08 => 'Email hoặc mật khẩu không đúng. Vui lòng kiểm tra lại.';

  @override
  String msg09(String minutes) {
    return 'Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau $minutes phút.';
  }

  @override
  String msg10(String status) {
    return 'Tài khoản của bạn đã bị $status. Vui lòng liên hệ bộ phận hỗ trợ.';
  }

  @override
  String get msg11 =>
      'Vui lòng xác minh email trước khi đăng nhập. Gửi lại email xác minh?';

  @override
  String get msg12 =>
      'Nếu email đã được đăng ký, liên kết đặt lại mật khẩu đã được gửi.';

  @override
  String get msg13 => 'Mật khẩu đã được thay đổi. Vui lòng đăng nhập lại.';

  @override
  String get msg14 => 'Đã lưu thành công.';

  @override
  String msg46(String time) {
    return 'Vui lòng chờ $time trước khi yêu cầu gửi lại email xác minh.';
  }

  @override
  String get msg48 =>
      'Hồ sơ Mạo hiểm cho phép rủi ro mỗi lệnh và đòn bẩy cao hơn, có thể dẫn tới thua lỗ lớn. Tiếp tục?';

  @override
  String msg15(String field, String min, String max) {
    return '$field phải nằm trong khoảng $min đến $max.';
  }

  @override
  String get msg41 => 'Không tìm thấy kết quả.';

  @override
  String msg32(String size) {
    return 'Loại hoặc dung lượng tệp không được hỗ trợ (tối đa $size).';
  }

  @override
  String get msg33 => 'Bài viết của bạn đã được đăng.';

  @override
  String get msg34 => 'Cảm ơn bạn, báo cáo đã được gửi.';

  @override
  String get msg42 =>
      'Thông tin trên CryptoPilot chỉ để tham khảo và học tập, không phải lời khuyên đầu tư.';

  @override
  String msg43(String code) {
    return 'Đã có lỗi xảy ra. Vui lòng thử lại. (Mã: $code)';
  }

  @override
  String get msg44 => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String msg50(String seconds) {
    return 'Quá nhiều yêu cầu. Vui lòng thử lại sau $seconds giây.';
  }

  @override
  String get errorNetwork =>
      'Không kết nối được máy chủ. Hãy kiểm tra kết nối mạng và thử lại.';

  @override
  String get errorTimeout => 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.';

  @override
  String get errorUnknownReference => '—';

  @override
  String get errorInvalidRequest =>
      'Máy chủ không chấp nhận yêu cầu này: có giá trị bị thiếu hoặc không hợp lệ.';

  @override
  String get errorDemoFundsShort =>
      'Số dư khả dụng trên tài khoản demo không đủ cho lệnh này.';

  @override
  String get msg58 =>
      'Cặp này đang được dùng trên tài khoản demo: hãy đóng vị thế hoặc lệnh đang mở, hoặc kết thúc plan khác trên cặp này, rồi kích hoạt lại.';

  @override
  String get statusLocked => 'khóa';

  @override
  String get statusBanned => 'cấm';

  @override
  String get authEmailLabel => 'Địa chỉ email';

  @override
  String get authEmailField => 'email';

  @override
  String get authPasswordLabel => 'Mật khẩu';

  @override
  String get authPasswordField => 'mật khẩu';

  @override
  String get authNewPasswordLabel => 'Mật khẩu mới';

  @override
  String get authNewPasswordField => 'mật khẩu mới';

  @override
  String get authConfirmPasswordLabel => 'Xác nhận mật khẩu';

  @override
  String get authConfirmPasswordField => 'xác nhận mật khẩu';

  @override
  String get authShowPassword => 'Hiện mật khẩu';

  @override
  String get authHidePassword => 'Ẩn mật khẩu';

  @override
  String get authRememberMe => 'Giữ đăng nhập trong 30 ngày';

  @override
  String get authForgotLink => 'Quên mật khẩu?';

  @override
  String get authLoginTitle => 'Đăng nhập';

  @override
  String get authLoginSubtitle =>
      'Chào mừng bạn quay lại. Đăng nhập để tiếp tục.';

  @override
  String get authLoginSubmit => 'Đăng nhập';

  @override
  String get authNoAccount => 'Bạn mới dùng CryptoPilot?';

  @override
  String get authCreateAccountLink => 'Tạo tài khoản miễn phí';

  @override
  String get authRegisterTitle => 'Tạo tài khoản';

  @override
  String get authRegisterSubtitle =>
      'Miễn phí trọn đời. Không cần thẻ tín dụng.';

  @override
  String get authDisplayNameLabel => 'Tên hiển thị';

  @override
  String get authDisplayNameField => 'tên hiển thị';

  @override
  String get authDisclaimerConsent =>
      'Tôi hiểu rằng CryptoPilot chỉ hỗ trợ ra quyết định giao dịch, không thực hiện lệnh thật và không đưa ra lời khuyên tài chính.';

  @override
  String get authDisclaimerField => 'xác nhận';

  @override
  String get authRegisterSubmit => 'Tạo tài khoản miễn phí';

  @override
  String get authHaveAccount => 'Đã có tài khoản?';

  @override
  String get authSignInLink => 'Đăng nhập';

  @override
  String get authCheckMailTitle => 'Kiểm tra hộp thư';

  @override
  String authCheckMailBody(String email) {
    return 'Liên kết xác minh đã được gửi tới $email, có hiệu lực trong 24 giờ.';
  }

  @override
  String get authCheckMailHint =>
      'Mở liên kết trong email trên bất kỳ thiết bị nào, rồi đăng nhập tại đây.';

  @override
  String get authGoToSignIn => 'Đến trang đăng nhập';

  @override
  String get authResendVerification => 'Gửi lại email xác minh';

  @override
  String get authResendSent =>
      'Nếu địa chỉ đã đăng ký và chưa xác minh, liên kết mới đang được gửi tới.';

  @override
  String authResendIn(int seconds) {
    return 'Gửi lại sau ${seconds}s';
  }

  @override
  String waitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giây',
    );
    return '$_temp0';
  }

  @override
  String waitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phút',
    );
    return '$_temp0';
  }

  @override
  String waitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giờ',
    );
    return '$_temp0';
  }

  @override
  String get authRulesTitle => 'Yêu cầu mật khẩu';

  @override
  String get authRuleLength => '8–64 ký tự';

  @override
  String get authRuleLowercase => 'Có chữ thường';

  @override
  String get authRuleUppercase => 'Có chữ hoa';

  @override
  String get authRuleDigit => 'Có chữ số';

  @override
  String get authPasswordsDiffer => 'Mật khẩu xác nhận không khớp.';

  @override
  String get authForgotTitle => 'Quên mật khẩu';

  @override
  String get authForgotSubtitle =>
      'Nhập email của tài khoản, chúng tôi sẽ gửi liên kết đặt lại mật khẩu.';

  @override
  String get authForgotSubmit => 'Gửi liên kết đặt lại';

  @override
  String get authForgotSentTitle => 'Kiểm tra email';

  @override
  String get authForgotSentBody =>
      'Mở liên kết trong email để chọn mật khẩu mới. Liên kết có hiệu lực trong 30 phút.';

  @override
  String get authBackToSignIn => 'Quay lại đăng nhập';

  @override
  String get authResetTitle => 'Đặt lại mật khẩu';

  @override
  String get authResetSubtitle => 'Chọn mật khẩu mới cho tài khoản của bạn.';

  @override
  String get authResetSubmit => 'Đặt mật khẩu mới';

  @override
  String get authRequestNewLink => 'Yêu cầu liên kết mới';

  @override
  String get authSessionExpiredTitle => 'Phiên đăng nhập đã hết hạn';

  @override
  String get splashUnavailableTitle => 'Không kết nối được CryptoPilot';

  @override
  String get adminTitle => 'Trang quản trị nằm trên web';

  @override
  String get adminBody =>
      'Ứng dụng này dành cho Trader. Mở trang quản trị trên trình duyệt để quản lý CryptoPilot.';

  @override
  String get adminOpenConsole => 'Mở trang quản trị trên web';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navMarkets => 'Thị trường';

  @override
  String get navAlerts => 'Cảnh báo';

  @override
  String get navPlans => 'Plan';

  @override
  String get navJournal => 'Nhật ký';

  @override
  String get navAccount => 'Tài khoản';

  @override
  String get tabComingTitle => 'Có trong bản cập nhật tới';

  @override
  String get tabComingBody =>
      'Tab này đang được xây dựng. Trong lúc chờ, hãy dùng website CryptoPilot.';

  @override
  String get openOnWeb => 'Mở trên web';

  @override
  String get accountTitle => 'Tài khoản';

  @override
  String get accountNotifications => 'Thông báo';

  @override
  String get accountNotificationsHint => 'Thông báo trong ứng dụng luôn bật.';

  @override
  String get accountNotifyEmail => 'Email';

  @override
  String get accountNotifyPush => 'Push';

  @override
  String get accountAppearance => 'Giao diện';

  @override
  String get accountDemoTrading => 'Giao dịch demo';

  @override
  String get accountLearnShare => 'Học và chia sẻ';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get accountLanguage => 'Ngôn ngữ';

  @override
  String get profileTitle => 'Hồ sơ và bảo mật';

  @override
  String get profileTabProfile => 'Hồ sơ';

  @override
  String get profileTabSecurity => 'Bảo mật';

  @override
  String get profileIdentityTitle => 'Tài khoản';

  @override
  String get communityMyPage => 'Trang của tôi';

  @override
  String get memberEditProfile => 'Sửa hồ sơ';

  @override
  String get editProfileTitle => 'Sửa hồ sơ';

  @override
  String get editProfileDescription =>
      'Những gì cộng đồng thấy trên trang của bạn.';

  @override
  String get editProfileAvatar => 'Ảnh đại diện';

  @override
  String get editProfileBanner => 'Ảnh bìa';

  @override
  String get editProfileBio => 'Giới thiệu';

  @override
  String get editProfileBioHint => 'Vài dòng về bạn và cách bạn giao dịch';

  @override
  String get editProfileLink => 'Link';

  @override
  String get editProfileLinkHint => 'https://x.com/tencuaban';

  @override
  String get editProfileLinkInvalid =>
      'Hãy nhập một link bắt đầu bằng https://';

  @override
  String get editProfileNameElsewhere => 'Tên hiển thị được đổi trong';

  @override
  String get editProfileSettings => 'Cài đặt hồ sơ';

  @override
  String get profileAvatar => 'Ảnh đại diện';

  @override
  String get profileAvatarUpload => 'Tải lên';

  @override
  String get profileAvatarChange => 'Thay đổi';

  @override
  String get profileAvatarRemove => 'Xóa';

  @override
  String get profileAvatarFormats => 'JPG, PNG hoặc WEBP.';

  @override
  String get profileAvatarSaved => 'Đã cập nhật ảnh đại diện.';

  @override
  String get profileAvatarRemoved => 'Đã xóa ảnh đại diện.';

  @override
  String profileAvatarUploading(int percent) {
    return 'Đang tải lên… $percent%';
  }

  @override
  String get profileEmailHint => 'Không thể đổi email đăng nhập tại đây.';

  @override
  String get profileDefaultsTitle => 'Thiết lập giao dịch mặc định';

  @override
  String get profileDefaultsHint =>
      'Vốn và % rủi ro mặc định được điền sẵn khi tạo plan giao dịch mới.';

  @override
  String get profileCapitalLabel => 'Vốn mặc định (USDT)';

  @override
  String get profileCapitalField => 'Vốn mặc định';

  @override
  String get profileRiskPercentLabel => 'Rủi ro mặc định mỗi lệnh (%)';

  @override
  String get profileRiskPercentField => 'Rủi ro mặc định mỗi lệnh';

  @override
  String get profileRiskPercentHint =>
      'Từ 0,1 đến 10 %. Để trống sẽ dùng giá trị của hồ sơ rủi ro.';

  @override
  String get profileStyleLabel => 'Phong cách giao dịch';

  @override
  String get profileStyleHint =>
      'Chọn bộ tham số điểm setup cho các màn hình phân tích.';

  @override
  String get profileStyleNone => 'Chưa chọn';

  @override
  String get profileStyleScalping => 'Scalping';

  @override
  String get profileStyleDay => 'Day trading';

  @override
  String get profileStyleSwing => 'Swing';

  @override
  String get profileStylePosition => 'Dài hạn';

  @override
  String get profileSave => 'Lưu thay đổi';

  @override
  String get profileRiskTitle => 'Hồ sơ rủi ro';

  @override
  String get profileRiskHint =>
      'Chỉ dùng cho quản lý vốn và cảnh báo của plan, không bao giờ dùng cho điểm setup.';

  @override
  String get profileRiskCurrent => 'Hồ sơ hiện tại';

  @override
  String get profileRiskConservative => 'Thận trọng';

  @override
  String get profileRiskBalanced => 'Cân bằng';

  @override
  String get profileRiskAggressive => 'Mạo hiểm';

  @override
  String get profileRiskPerTrade => 'Rủi ro mỗi lệnh';

  @override
  String get profileMaxLeverage => 'Đòn bẩy Futures tối đa';

  @override
  String get profileMaxOpenRisk => 'Tổng rủi ro mở tối đa';

  @override
  String get profileRiskSave => 'Lưu hồ sơ rủi ro';

  @override
  String get profileRiskConfirmTitle => 'Hồ sơ rủi ro Mạo hiểm';

  @override
  String get profileRiskConfirmAction => 'Dùng Mạo hiểm';

  @override
  String get profileQuestionnaireOpen => 'Làm bảng câu hỏi rủi ro';

  @override
  String get profileQuestionnaireTitle => 'Bảng câu hỏi rủi ro';

  @override
  String get profileQuestionnaireIntro =>
      'Sáu câu hỏi về khả năng chịu lỗ và thái độ của bạn với rủi ro. Kết quả chỉ là gợi ý, không có gì được lưu.';

  @override
  String get profileGroupCapacity => 'Khả năng chịu lỗ';

  @override
  String get profileGroupAttitude => 'Thái độ với rủi ro';

  @override
  String get profileQuestionnaireAnswerAll =>
      'Trả lời hết các câu hỏi để xem gợi ý.';

  @override
  String get profileQuestionnaireSubmit => 'Xem gợi ý';

  @override
  String get profileQuestionnaireRetake => 'Trả lời lại';

  @override
  String get profileSuggestionTitle => 'Hồ sơ gợi ý';

  @override
  String get profileSuggestionUse => 'Chọn hồ sơ này';

  @override
  String get profileSuggestionNote =>
      'Hồ sơ chỉ thay đổi sau khi bạn chọn và lưu hồ sơ rủi ro.';

  @override
  String get profileSecurityTitle => 'Đổi mật khẩu';

  @override
  String get profileSecuritySubtitle =>
      'Sau khi đổi, mọi phiên đăng nhập khác sẽ bị đăng xuất.';

  @override
  String get profileCurrentPasswordLabel => 'Mật khẩu hiện tại';

  @override
  String get profileCurrentPasswordField => 'mật khẩu hiện tại';

  @override
  String get profilePasswordSave => 'Đổi mật khẩu';

  @override
  String profileSuggestionScores(int capacity, int attitude) {
    return 'Điểm khả năng $capacity · Điểm thái độ $attitude';
  }

  @override
  String profileLeverageValue(int value) {
    return '${value}x';
  }

  @override
  String profilePercentValue(String value) {
    return '$value %';
  }

  @override
  String get accountOnWeb => 'Trên website';

  @override
  String get accountProfileLink => 'Hồ sơ và bảo mật';

  @override
  String get accountSubscriptionLink => 'Gói đăng ký';

  @override
  String get accountAbout => 'Giới thiệu';

  @override
  String get accountLicences => 'Giấy phép mã nguồn mở';

  @override
  String get accountSignOut => 'Đăng xuất';

  @override
  String get accountSignOutConfirm =>
      'Đăng xuất khỏi CryptoPilot trên thiết bị này?';

  @override
  String get marketLive => 'Trực tiếp';

  @override
  String get marketDelayed => 'Chậm';

  @override
  String get marketWatchlist => 'Watchlist';

  @override
  String get marketSpot => 'Spot';

  @override
  String get marketFutures => 'Futures';

  @override
  String get marketCoins => 'Coin';

  @override
  String get coinsHeadCoin => 'Coin / Vốn hoá';

  @override
  String get coinsHead7d => '7N';

  @override
  String get coinsHeadPrice => 'Giá / 24h';

  @override
  String get coinsTop => 'Top';

  @override
  String get coinsGainers => 'Tăng mạnh';

  @override
  String get coinsLosers => 'Giảm mạnh';

  @override
  String coinsCap(String cap) {
    return 'Vốn hoá $cap';
  }

  @override
  String coins7d(String change) {
    return '7N $change';
  }

  @override
  String coinsChart(String symbol) {
    return '$symbol trong 7 ngày qua';
  }

  @override
  String get coinsSource =>
      'Giá: ticker trực tiếp · Vốn hoá và nguồn cung: CoinPaprika';

  @override
  String get marketSearch => 'Tìm cặp hoặc coin';

  @override
  String get overviewMarketCap => 'Vốn hóa';

  @override
  String get overviewVolume => 'Khối lượng 24h';

  @override
  String get overviewDominance => 'BTC Dominance';

  @override
  String get overviewFearGreed => 'Sợ hãi & Tham lam';

  @override
  String get overviewAltcoinSeason => 'Mùa Altcoin';

  @override
  String get overviewOpenInterest => 'Open Interest';

  @override
  String get overviewSeasonBitcoin => 'Bitcoin';

  @override
  String get overviewSeasonAltcoin => 'Altcoin';

  @override
  String overviewSeasonHint(int count, int days) {
    return '$count altcoin trong hệ thống so với Bitcoin trong $days ngày; từ 75 trở lên là mùa altcoin';
  }

  @override
  String get overviewOpenInterestHint => 'Tổng các cặp Futures đang niêm yết';

  @override
  String get overviewSourcePaprika => 'Vốn hoá và khối lượng: CoinPaprika';

  @override
  String get overviewSourceFearGreed => 'Fear & Greed: alternative.me';

  @override
  String get overviewFgExtremeFear => 'Cực kỳ sợ hãi';

  @override
  String get overviewFgFear => 'Sợ hãi';

  @override
  String get overviewFgNeutral => 'Trung lập';

  @override
  String get overviewFgGreed => 'Tham lam';

  @override
  String get overviewFgExtremeGreed => 'Cực kỳ tham lam';

  @override
  String get marketSortVolume => 'Cặp / KL';

  @override
  String get marketSortPrice => 'Giá gần nhất';

  @override
  String get marketSortChange => '% 24h';

  @override
  String get marketPerpetual => 'Perp';

  @override
  String marketVolumeShort(String value) {
    return 'KL $value';
  }

  @override
  String marketFundingShort(String rate) {
    return 'Funding $rate';
  }

  @override
  String get marketHigh24h => 'Cao nhất 24h';

  @override
  String get marketLow24h => 'Thấp nhất 24h';

  @override
  String marketVolume24h(String asset) {
    return 'Khối lượng 24h ($asset)';
  }

  @override
  String marketTurnover24h(String asset) {
    return 'Giá trị giao dịch 24h ($asset)';
  }

  @override
  String get marketBestBid => 'Giá mua tốt nhất';

  @override
  String get marketBestAsk => 'Giá bán tốt nhất';

  @override
  String get marketMarkPrice => 'Giá mark';

  @override
  String get marketIndexPrice => 'Giá index';

  @override
  String get marketFundingRate => 'Funding rate';

  @override
  String get marketNextFunding => 'Funding tiếp theo sau';

  @override
  String get analysisPairGone => 'Cặp này không còn khả dụng.';

  @override
  String analysisDayRange(String high, String low, String volume) {
    return 'Cao $high · Thấp $low · KL $volume';
  }

  @override
  String chartTimeZone(String zone) {
    return 'Giờ theo $zone';
  }

  @override
  String get analysisIndicators => 'Chỉ báo';

  @override
  String get analysisOverlays => 'Lớp phủ';

  @override
  String get analysisPanels => 'Bảng phụ';

  @override
  String get indicatorSma20 => 'SMA 20';

  @override
  String get indicatorEma20 => 'EMA 20';

  @override
  String get indicatorEma50 => 'EMA 50';

  @override
  String get indicatorEma200 => 'EMA 200';

  @override
  String get indicatorBollinger => 'Bollinger Bands (20, 2)';

  @override
  String get indicatorVolume => 'Khối lượng kèm Volume SMA 20';

  @override
  String get indicatorRsi => 'RSI 14';

  @override
  String get indicatorMacd => 'MACD (12, 26, 9)';

  @override
  String get analysisSupport => 'Hỗ trợ';

  @override
  String get analysisResistance => 'Kháng cự';

  @override
  String get analysisInsufficient => 'Không đủ dữ liệu';

  @override
  String get analysisInsufficientNotice =>
      'Chưa đủ 200 nến đã đóng: một số chỉ báo và điểm setup chưa tính được.';

  @override
  String get analysisScoreTitle => 'Điểm setup';

  @override
  String get analysisScoreOutOf => '/ 100';

  @override
  String analysisScoreLabel(String score) {
    return 'Điểm setup $score trên 100';
  }

  @override
  String analysisPresetLine(String preset, String version, String timeframe) {
    return '$preset $version · $timeframe';
  }

  @override
  String get presetScalping => 'Scalping';

  @override
  String get presetDayTrading => 'Day trading';

  @override
  String get presetSwing => 'Swing';

  @override
  String get analysisScoreCapped =>
      'Điểm bị giới hạn: còn ít khoảng trống tới mức giá kế tiếp.';

  @override
  String get analysisComponents => 'Thành phần';

  @override
  String get componentTrend => 'Xu hướng';

  @override
  String get componentMomentum => 'Động lượng';

  @override
  String get componentVolume => 'Khối lượng';

  @override
  String get componentLevel => 'Vùng giá';

  @override
  String get componentDerivatives => 'Phái sinh';

  @override
  String get analysisStatsTitle => 'Thống kê thị trường';

  @override
  String get statLastPrice => 'Giá gần nhất';

  @override
  String get statSpread => 'Chênh lệch';

  @override
  String get statChange24h => 'Thay đổi 24h';

  @override
  String analysisNewsTitle(String coin) {
    return 'Tin mới nhất về $coin';
  }

  @override
  String analysisNewsEmpty(String coin) {
    return 'Không có tin về $coin trong 7 ngày qua.';
  }

  @override
  String get analysisCreatePlan => 'Tạo plan';

  @override
  String get analysisCreatePlanHint => 'Tạo plan giao dịch cho cặp này';

  @override
  String get analysisScoredSide => 'Hướng được chấm';

  @override
  String get analysisDominantSide => 'Phía chiếm ưu thế';

  @override
  String get sideLong => 'Long';

  @override
  String get sideShort => 'Short';

  @override
  String get sideNeutral => 'Trung lập';

  @override
  String get analysisSidesNote =>
      'Hướng chỉ mô tả điểm số, không phải khuyến nghị giao dịch.';

  @override
  String get metricsTitle => 'Dữ liệu Futures';

  @override
  String get metricOpenInterest => 'Open interest';

  @override
  String get metricLongShort => 'Tỷ lệ long/short';

  @override
  String metricRange(int days) {
    return '${days}N';
  }

  @override
  String metricOiContracts(String asset) {
    return 'Open interest ($asset)';
  }

  @override
  String metricOiValue(String asset) {
    return 'Giá trị open interest ($asset)';
  }

  @override
  String get metricLsRatio => 'Tỷ lệ tài khoản long/short';

  @override
  String get metricLongAccounts => 'Tài khoản long';

  @override
  String get metricShortAccounts => 'Tài khoản short';

  @override
  String metricsChartLabel(String symbol, String metric, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ngày',
    );
    return '$symbol $metric, $_temp0 gần nhất';
  }

  @override
  String metricsPartial(String from) {
    return 'Dữ liệu chỉ được lưu từ $from, ngắn hơn khoảng thời gian đã chọn.';
  }

  @override
  String get metricsEmpty => 'Chưa có dữ liệu cho khoảng thời gian này.';

  @override
  String metricsUpdated(String time) {
    return 'Cập nhật mỗi 5 phút · mới nhất $time';
  }

  @override
  String msg25(String pair) {
    return 'Đã thêm $pair vào watchlist.';
  }

  @override
  String msg26(String pair, String n) {
    return 'Xóa $pair cũng sẽ xóa $n cảnh báo. Tiếp tục?';
  }

  @override
  String msg27(String max, String items, String plan) {
    return 'Bạn đã đạt giới hạn $max $items của gói $plan. Nâng cấp để tăng giới hạn?';
  }

  @override
  String msg29(String plan) {
    return 'Tính năng này có từ gói $plan trở lên. Xem các gói?';
  }

  @override
  String msg30(String quota) {
    return 'Bạn đã dùng hết $quota câu hỏi hôm nay. Hạn mức làm mới lúc 00:00.';
  }

  @override
  String get msg31 => 'Trợ lý AI tạm thời không khả dụng. Vui lòng thử lại.';

  @override
  String get aiTitle => 'Trợ lý AI';

  @override
  String get aiAskAi => 'Hỏi AI';

  @override
  String get aiNewConversation => 'Cuộc trò chuyện mới';

  @override
  String get aiUntitled => 'Cuộc trò chuyện mới';

  @override
  String get aiFilterAll => 'Tất cả';

  @override
  String get aiTopicMarket => 'Phân tích thị trường';

  @override
  String get aiTopicMine => 'Plan và hiệu suất của tôi';

  @override
  String get aiTopicGeneral => 'Câu hỏi chung';

  @override
  String get aiTopicMarketHint =>
      'Trợ lý xem giá, chỉ báo và setup score hiện tại của coin bạn chọn.';

  @override
  String get aiTopicMineHint =>
      'Trợ lý xem plan của bạn (kèm tình hình coin của plan) và thống kê giao dịch.';

  @override
  String get aiTopicGeneralHint =>
      'Câu hỏi chung — trợ lý không xem dữ liệu thị trường.';

  @override
  String get aiChooseMode => 'Bạn muốn xem gì?';

  @override
  String get aiNoConversations => 'Chưa có cuộc trò chuyện nào.';

  @override
  String get aiNoConversationsHint =>
      'Tạo một cuộc trò chuyện và đặt câu hỏi đầu tiên.';

  @override
  String get aiGroupToday => 'Hôm nay';

  @override
  String get aiGroupYesterday => 'Hôm qua';

  @override
  String get aiGroupWeek => '7 ngày qua';

  @override
  String get aiGroupOlder => 'Cũ hơn';

  @override
  String get aiRename => 'Đổi tên';

  @override
  String get aiRenameTitle => 'Đổi tên cuộc trò chuyện';

  @override
  String get aiRenameLabel => 'Tiêu đề';

  @override
  String get aiSave => 'Lưu';

  @override
  String get aiDelete => 'Xóa';

  @override
  String get aiDeleteTitle => 'Xóa cuộc trò chuyện này?';

  @override
  String get aiDeleteBody =>
      'Cuộc trò chuyện sẽ biến mất khỏi danh sách. Các câu đã hỏi hôm nay vẫn tính vào hạn mức.';

  @override
  String get aiDeleted => 'Đã xóa cuộc trò chuyện.';

  @override
  String get aiEmptyChat => 'Đặt một câu hỏi để bắt đầu.';

  @override
  String get aiThinking => 'Trợ lý đang trả lời…';

  @override
  String get aiTryAgain => 'Thử lại';

  @override
  String get aiSend => 'Gửi';

  @override
  String aiCounter(int count) {
    return '$count/1000';
  }

  @override
  String aiQuota(int remaining, int limit) {
    return '$remaining/$limit hôm nay';
  }

  @override
  String get aiQuotaUnlimited => 'Không giới hạn';

  @override
  String get aiUpgradeTitle => 'Trợ lý AI có ở gói PRO và PREMIUM';

  @override
  String get aiUpgradeBody =>
      'Bạn vẫn đọc được các cuộc trò chuyện cũ. Nâng cấp để đặt câu hỏi mới.';

  @override
  String get aiPickPair => 'Chọn coin';

  @override
  String get aiSearchPairs => 'Tìm cặp';

  @override
  String get aiTimeframe => 'Khung thời gian';

  @override
  String aiPairChip(String symbol, String market, String timeframe) {
    return '$symbol · $market · $timeframe';
  }

  @override
  String get aiPlan => 'Một plan của tôi';

  @override
  String get aiNoPlan => 'Không kèm plan';

  @override
  String get aiNoPlans => 'Bạn chưa có plan nào để hỏi.';

  @override
  String aiPlanChip(String symbol, String direction) {
    return 'Plan $symbol $direction';
  }

  @override
  String get aiLong => 'Long';

  @override
  String get aiShort => 'Short';

  @override
  String get aiPerformance => 'Hiệu suất giao dịch của tôi';

  @override
  String get aiPerformanceLocked => 'Hiệu suất giao dịch: chỉ gói PREMIUM';

  @override
  String get aiPairNeedsChoice => 'Chọn một coin để trợ lý phân tích.';

  @override
  String get aiMineNeedsChoice => 'Chọn một plan hoặc tick hiệu suất để hỏi.';

  @override
  String get aiPrivacy => 'Không bao giờ gửi email, tên hay số vốn của bạn.';

  @override
  String get aiContextTitle => 'Ngữ cảnh câu hỏi';

  @override
  String get aiHideContext => 'Ẩn';

  @override
  String get aiNeedsContext => 'Chọn ngữ cảnh để hỏi…';

  @override
  String get aiPerformanceLockedShort => 'Hiệu suất · PREMIUM';

  @override
  String get communityTitle => 'Cộng đồng';

  @override
  String get communityTabLatest => 'Mới nhất';

  @override
  String get communityTabTrending => 'Dành cho bạn';

  @override
  String get communityTabMostLiked => 'Nhiều lượt thích';

  @override
  String get communityTabSaved => 'Đã lưu';

  @override
  String get communityTabMine => 'Bài của tôi';

  @override
  String get communityTabFollowing => 'Đang theo dõi';

  @override
  String get communityEmptyFollowing =>
      'Bài viết của các thành viên bạn theo dõi sẽ hiện ở đây.';

  @override
  String get communityCoinAll => 'Tất cả coin';

  @override
  String get communityCoinPick => 'Coin';

  @override
  String get communityMarketAll => 'Tất cả thị trường';

  @override
  String get communitySearch => 'Tìm trong tiêu đề và nội dung';

  @override
  String get communitySearchShort => 'Gõ ít nhất 2 ký tự để tìm.';

  @override
  String get communityClearFilters => 'Xóa bộ lọc';

  @override
  String get communityEmpty => 'Chưa có bài viết nào';

  @override
  String get communityEmptyFiltered => 'Không có bài viết nào khớp bộ lọc.';

  @override
  String get communityEmptySaved => 'Các bài bạn lưu sẽ hiện ở đây.';

  @override
  String get communityEmptyMine => 'Bạn chưa đăng bài nào.';

  @override
  String get communityPinned => 'Đã ghim';

  @override
  String get communityOfficial => 'Chính thức';

  @override
  String get communityEdited => 'đã sửa';

  @override
  String get communityLike => 'Thích';

  @override
  String get communityUnlike => 'Bỏ thích';

  @override
  String get communitySave => 'Lưu';

  @override
  String get communityUnsave => 'Bỏ lưu';

  @override
  String get communityComments => 'Bình luận';

  @override
  String communityCommentsCount(int n) {
    return 'Bình luận ($n)';
  }

  @override
  String get communityBullish => 'Tích cực';

  @override
  String get communityBearish => 'Tiêu cực';

  @override
  String get communityVoteBullish => 'Bình chọn tăng giá';

  @override
  String get communityVoteBearish => 'Bình chọn giảm giá';

  @override
  String get communityVideo => 'Video';

  @override
  String get communityWatchVideo => 'Xem video';

  @override
  String get communityOpenImage => 'Mở ảnh';

  @override
  String get communityUnknownAuthor => 'Thành viên';

  @override
  String get communityMenu => 'Thêm';

  @override
  String get communityReport => 'Báo cáo';

  @override
  String get communityDelete => 'Xóa';

  @override
  String get communityDeleteTitle => 'Xóa bài viết này?';

  @override
  String get communityDeleted => 'Đã xóa bài viết.';

  @override
  String get communityCommentPlaceholder => 'Viết bình luận';

  @override
  String get communityReplyPlaceholder => 'Viết phản hồi';

  @override
  String get communitySend => 'Bình luận';

  @override
  String get communitySendReply => 'Phản hồi';

  @override
  String get communityReply => 'Phản hồi';

  @override
  String communityReplyingTo(String name) {
    return 'Đang phản hồi $name';
  }

  @override
  String get communityCancelReply => 'Hủy phản hồi';

  @override
  String get communityCommentDeleted => 'Bình luận đã bị xóa';

  @override
  String get communityCommentDeleteTitle => 'Xóa bình luận này?';

  @override
  String get communityCommentDeleteBody =>
      'Nếu bình luận đã có phản hồi, nó vẫn nằm trong chuỗi với dòng \"Bình luận đã bị xóa\".';

  @override
  String get communityEditComment => 'Sửa bình luận';

  @override
  String get communitySaveChanges => 'Lưu thay đổi';

  @override
  String get communityCommentTooLong => 'Bình luận tối đa 2.000 ký tự.';

  @override
  String get communityNoComments =>
      'Chưa có bình luận nào. Hãy bắt đầu thảo luận.';

  @override
  String get communityReportPost => 'Báo cáo bài viết';

  @override
  String get communityReportComment => 'Báo cáo bình luận';

  @override
  String get communityReportReason => 'Lý do';

  @override
  String get communityReasonSpam => 'Spam';

  @override
  String get communityReasonScam => 'Lừa đảo hoặc gian lận';

  @override
  String get communityReasonAbuse => 'Xúc phạm hoặc quấy rối';

  @override
  String get communityReasonMisleading => 'Thông tin sai lệch';

  @override
  String get communityReasonOther => 'Khác';

  @override
  String get communityReportDetails => 'Chi tiết';

  @override
  String get communityReportDetailsHint =>
      'Bắt buộc khi chọn Khác, tối đa 500 ký tự';

  @override
  String get communityReportDetailsRequired =>
      'Hãy mô tả vấn đề khi chọn Khác.';

  @override
  String get communityReportSubmit => 'Gửi báo cáo';

  @override
  String get communityAlreadyReportedPost => 'Bạn đã báo cáo bài viết này rồi.';

  @override
  String get communityAlreadyReportedComment => 'Bạn đã báo cáo bình luận này.';

  @override
  String get communityLoadMore => 'Tải thêm';

  @override
  String get composerNew => 'Bài viết mới';

  @override
  String get composerEdit => 'Sửa bài viết';

  @override
  String get composerPublish => 'Đăng bài';

  @override
  String get composerTitle => 'Tiêu đề';

  @override
  String get composerTitleHint => 'Đặt tiêu đề cho bài viết (5 đến 150 ký tự)';

  @override
  String get composerContent => 'Bạn muốn chia sẻ điều gì?';

  @override
  String get composerCoins => 'Coin (tối đa 5)';

  @override
  String get composerAddCoin => 'Thêm coin';

  @override
  String composerRemoveCoin(String coin) {
    return 'Bỏ $coin';
  }

  @override
  String get composerMarket => 'Thị trường';

  @override
  String get composerNoMarket => 'Không có';

  @override
  String get composerStance => 'Quan điểm của bạn';

  @override
  String get composerNoStance => 'Không có';

  @override
  String get composerMediaHint =>
      'Tối đa 4 ảnh (JPG, PNG, WEBP) hoặc 1 video (MP4, WEBM).';

  @override
  String get composerAddImages => 'Thêm ảnh';

  @override
  String get composerAddVideo => 'Thêm video';

  @override
  String composerUploading(int percent) {
    return 'Đang tải lên $percent%';
  }

  @override
  String get composerRemove => 'Xóa';

  @override
  String get composerFieldInvalid => 'Kiểm tra lại trường này.';

  @override
  String get composerSaved => 'Đã lưu thay đổi.';

  @override
  String get memberFollow => 'Theo dõi';

  @override
  String get memberFollowingButton => 'Đang theo dõi';

  @override
  String memberBlock(String name) {
    return 'Chặn $name';
  }

  @override
  String get memberUnblock => 'Bỏ chặn';

  @override
  String memberBlockTitle(String name) {
    return 'Chặn $name?';
  }

  @override
  String get memberBlockBody =>
      'Bạn sẽ không còn thấy bài viết và bình luận của họ, và họ cũng không thấy của bạn.';

  @override
  String memberBlocked(String name) {
    return 'Đã chặn $name. Bạn sẽ không còn thấy bài viết và bình luận của họ.';
  }

  @override
  String memberUnblocked(String name) {
    return 'Đã bỏ chặn $name.';
  }

  @override
  String memberJoined(String date) {
    return 'Tham gia $date';
  }

  @override
  String get memberPosts => 'Bài viết';

  @override
  String get memberLikes => 'Lượt thích nhận được';

  @override
  String get memberFollowers => 'Người theo dõi';

  @override
  String get memberFollowing => 'Đang theo dõi';

  @override
  String get memberYou => 'Bạn';

  @override
  String memberInfluence(String score) {
    return '$score điểm ảnh hưởng';
  }

  @override
  String memberDepth(String score) {
    return '$score điểm chiều sâu phân tích';
  }

  @override
  String get memberCoins => 'Coin họ hay viết';

  @override
  String get memberTabPosts => 'Bài viết';

  @override
  String get memberTabComments => 'Bình luận';

  @override
  String get memberTabReactions => 'Tương tác';

  @override
  String get memberEmptyPosts => 'Chưa có bài viết nào.';

  @override
  String get memberEmptyComments => 'Chưa có bình luận nào.';

  @override
  String get memberEmptyReactions => 'Chưa có tương tác nào.';

  @override
  String memberCommentedOn(String title) {
    return 'Đã bình luận ở $title';
  }

  @override
  String get memberBlockedList => 'Thành viên đã chặn';

  @override
  String get memberNoPeople => 'Chưa có ai.';

  @override
  String get memberMore => 'Thao tác khác';

  @override
  String get memberMention => 'Nhắc tới thành viên';

  @override
  String get memberMentionSearch => 'Tìm thành viên';

  @override
  String get memberMentionNone => 'Không có thành viên phù hợp.';

  @override
  String communityLikesCount(String n) {
    return '$n lượt thích';
  }

  @override
  String communityCommentsShort(String n) {
    return '$n bình luận';
  }

  @override
  String aiStyleChip(String style, String risk) {
    return 'Phong cách: $style · $risk';
  }

  @override
  String get aiStyleNotSet => 'Chọn phong cách giao dịch';

  @override
  String get aiStyleHint => 'Trợ lý sẽ giải thích sát với cách bạn giao dịch.';

  @override
  String get aiStyleScalping => 'Scalping';

  @override
  String get aiStyleDay => 'Day trading';

  @override
  String get aiStyleSwing => 'Swing';

  @override
  String get aiStylePosition => 'Dài hạn';

  @override
  String get aiRiskConservative => 'Thận trọng';

  @override
  String get aiRiskBalanced => 'Cân bằng';

  @override
  String get aiRiskAggressive => 'Mạo hiểm';

  @override
  String get aiPlaceholderGeneral => 'Hỏi bất kỳ kiến thức trading nào…';

  @override
  String get aiPlaceholderNoPair => 'Hỏi về một coin…';

  @override
  String aiPlaceholderPair(String symbol) {
    return 'Hỏi về $symbol…';
  }

  @override
  String get aiPlaceholderMine =>
      'Hỏi về plan hoặc hiệu suất giao dịch của bạn…';

  @override
  String get aiDisclaimer =>
      'Chỉ mang tính tham khảo, không phải lời khuyên đầu tư.';

  @override
  String get aiSources => 'Nguồn';

  @override
  String get aiCopy => 'Sao chép';

  @override
  String get aiCopied => 'Đã sao chép câu trả lời.';

  @override
  String get aiYou => 'Bạn';

  @override
  String get aiAssistant => 'Trợ lý';

  @override
  String get aiLoadOlder => 'Tải tin nhắn cũ hơn';

  @override
  String get aiDone => 'Xong';

  @override
  String get planJournalEntry => 'Mục nhật ký';

  @override
  String get planMarkPrice => 'Giá mark';

  @override
  String get journalPair => 'Cặp';

  @override
  String get planTabPositions => 'Vị thế';

  @override
  String get planTabActive => 'Đang chạy';

  @override
  String get planTabHistory => 'Lịch sử';

  @override
  String get planTabJournal => 'Nhật ký';

  @override
  String get planDrafts => 'Nháp';

  @override
  String get planEmpty => 'Chưa có gì.';

  @override
  String get planEmptyHint =>
      'Tạo plan bằng nút +; plan sẽ hiện ở đây sau khi lưu.';

  @override
  String get planHistoryExecuted => 'Đã thực hiện';

  @override
  String get planHistoryCancelled => 'Đã hủy · Hết hạn';

  @override
  String get planPositionOpen => 'Đang mở';

  @override
  String get planPositionClosed => 'Đã đóng';

  @override
  String get planLong => 'LONG';

  @override
  String get planShort => 'SHORT';

  @override
  String get planEntry => 'Giá vào';

  @override
  String get planStopLoss => 'SL';

  @override
  String get planTakeProfit => 'TP';

  @override
  String get planDetailTitle => 'Plan giao dịch';

  @override
  String get planSimulatedPosition => 'Vị thế mô phỏng';

  @override
  String get planInvalidTakeProfit =>
      'Vô hiệu: giá chạm chốt lời trước khi vào lệnh';

  @override
  String get planInvalidStopLoss =>
      'Vô hiệu: giá chạm cắt lỗ trước khi vào lệnh';

  @override
  String get planInvalidPrice => 'Vô hiệu: giá đã chạm mức vô hiệu';

  @override
  String get planUnrealized => 'P/L chưa chốt';

  @override
  String get planManageOnTrade => 'Quản lý ở màn hình giao dịch';

  @override
  String get planUnrealizedHint =>
      'Theo giá hiện tại; chưa tính phí và funding.';

  @override
  String get planNetPnl => 'Lãi/lỗ ròng';

  @override
  String get planProvisional => 'tạm tính';

  @override
  String get planEntryFill => 'Giá khớp vào lệnh';

  @override
  String get planQuantity => 'Khối lượng';

  @override
  String get planCurrentPrice => 'Giá hiện tại';

  @override
  String get planLiquidation => 'Thanh lý';

  @override
  String get planBreakeven => 'Hòa';

  @override
  String get planExit => 'Giá thoát';

  @override
  String get planExitTime => 'Thời gian thoát';

  @override
  String get planRealized => 'Lãi/lỗ đã chốt';

  @override
  String get planFees => 'Phí';

  @override
  String get planFunding => 'Funding';

  @override
  String get planEntryTime => 'Thời gian vào';

  @override
  String get planCloseTakeProfit => 'Chốt lời';

  @override
  String get planCloseStopLoss => 'Cắt lỗ';

  @override
  String get planCloseManual => 'Đóng thủ công';

  @override
  String get planCloseLiquidation => 'Thanh lý';

  @override
  String get planSeverityBlocking => 'CHẶN';

  @override
  String get planSeverityWarning => 'CẢNH BÁO';

  @override
  String get planSeverityInfo => 'THÔNG TIN';

  @override
  String get planInputs => 'Thông số plan';

  @override
  String get planEntryType => 'Loại lệnh vào';

  @override
  String get planCapital => 'Vốn (USDT)';

  @override
  String get planRiskPercent => 'Rủi ro mỗi lệnh';

  @override
  String get planLeverage => 'Đòn bẩy';

  @override
  String get planTimeframe => 'Khung thời gian';

  @override
  String get planExpires => 'Hết hạn';

  @override
  String get planNote => 'Ghi chú';

  @override
  String get planSnapshot => 'Kết quả tính toán';

  @override
  String get planRiskAmount => 'Rủi ro (USDT)';

  @override
  String get planRewardAmount => 'Lợi nhuận (USDT)';

  @override
  String get planRiskReward => 'Rủi ro/lợi nhuận';

  @override
  String get planNetRiskReward => 'Rủi ro/lợi nhuận sau phí';

  @override
  String get planSummaryRr => 'Rủi ro : lợi nhuận';

  @override
  String get planLossAtSl => 'Lỗ tại cắt lỗ';

  @override
  String get planNow => 'Hiện tại';

  @override
  String get planGridStop => 'Cắt lỗ';

  @override
  String get planGridTake => 'Chốt lời';

  @override
  String get planGridMargin => 'Margin (USDT)';

  @override
  String planLadderLabel(String stop, String entry, String target, String now) {
    return 'Thang giá: cắt lỗ $stop, giá vào $entry, chốt lời $target, giá gần nhất $now';
  }

  @override
  String get planStatusHistory => 'Lịch sử trạng thái';

  @override
  String get planActivate => 'Kích hoạt';

  @override
  String get planCancel => 'Hủy plan';

  @override
  String get planKeep => 'Giữ lại';

  @override
  String get planSetLevels => 'Đặt SL/TP';

  @override
  String get planClosePosition => 'Đóng vị thế';

  @override
  String get planConfirmClose => 'Xác nhận đóng';

  @override
  String get planClosed => 'Đã đóng vị thế.';

  @override
  String get planExitEstimate => 'Giá thoát ước tính';

  @override
  String get planPriceResult => 'Kết quả theo giá';

  @override
  String get planEntryFeeLine => 'Phí vào lệnh';

  @override
  String get planExitFee => 'Phí thoát (taker)';

  @override
  String get planNetEstimate => 'P/L ròng ước tính';

  @override
  String get planRuleLong =>
      'cắt lỗ dưới giá gần nhất, chốt lời trên giá gần nhất';

  @override
  String get planRuleShort =>
      'cắt lỗ trên giá gần nhất, chốt lời dưới giá gần nhất';

  @override
  String get planSave => 'Lưu';

  @override
  String get journalAll => 'Tất cả';

  @override
  String get journalAllTime => 'Toàn bộ';

  @override
  String get journalApply => 'Áp dụng';

  @override
  String get journalReset => 'Đặt lại';

  @override
  String get journalWin => 'Thắng';

  @override
  String get journalLoss => 'Thua';

  @override
  String get journalBreakeven => 'Hòa';

  @override
  String get journalTo => 'đến';

  @override
  String get journalOpen => 'Đang mở';

  @override
  String get journalClosed => 'Đã đóng';

  @override
  String get journalSimulated => 'Mô phỏng';

  @override
  String get journalManual => 'Thủ công';

  @override
  String get journalDemoOrder => 'Lệnh demo';

  @override
  String get journalPeriod => 'Khoảng thời gian';

  @override
  String get journalMarket => 'Thị trường';

  @override
  String get journalSource => 'Nguồn';

  @override
  String get journalResult => 'Kết quả';

  @override
  String get journalStatus => 'Trạng thái';

  @override
  String get journalStrategy => 'Chiến lược';

  @override
  String get journalNoStrategy => 'Không có chiến lược';

  @override
  String get journalEmpty => 'Không có giao dịch trong khoảng này.';

  @override
  String get journalEntryTitle => 'Giao dịch';

  @override
  String get journalOpenPlan => 'Mở plan giao dịch của lệnh';

  @override
  String get journalReview => 'Đánh giá';

  @override
  String get journalReviewImageNote =>
      'Giao dịch này có ảnh chart; phần đánh giá được sửa trên web để giữ ảnh.';

  @override
  String get journalSetup => 'Mô tả setup';

  @override
  String get journalLessons => 'Bài học rút ra';

  @override
  String get journalMistakes => 'Sai lầm';

  @override
  String get journalImageFailed => 'Không tải được ảnh chart.';

  @override
  String get journalImageOnWeb => 'Ảnh chart trên web';

  @override
  String get journalImageTitle => 'Ảnh biểu đồ';

  @override
  String get journalImageHint => 'Một ảnh: JPG, PNG hoặc WEBP, tối đa 5 MB.';

  @override
  String get journalAddImage => 'Thêm ảnh chart';

  @override
  String get journalReplaceImage => 'Thay ảnh';

  @override
  String get journalRemoveImage => 'Xoá ảnh';

  @override
  String journalUploading(int percent) {
    return 'Đang tải lên $percent%';
  }

  @override
  String get journalDelete => 'Xóa';

  @override
  String get journalDeleteTitle => 'Xoá lệnh này?';

  @override
  String get journalDeleteBody =>
      'Giao dịch thủ công này và phần đánh giá sẽ bị xoá khỏi nhật ký và thống kê.';

  @override
  String get journalDeleted => 'Đã xoá giao dịch.';

  @override
  String get manualTitle => 'Ghi lệnh thủ công';

  @override
  String get manualEditTitle => 'Sửa lệnh thủ công';

  @override
  String get manualSubtitle =>
      'Lệnh thực hiện ngoài CryptoPilot, dùng cho nhật ký và thống kê của bạn. Lãi/lỗ được tính từ các mức giá.';

  @override
  String get manualNotManual => 'Chỉ sửa được lệnh thủ công.';

  @override
  String get manualSectionInstrument => 'Công cụ';

  @override
  String get manualSectionEntry => 'Vào lệnh';

  @override
  String get manualSectionExit => 'Thoát lệnh (để trống khi lệnh còn mở)';

  @override
  String get manualSectionCosts => 'Chi phí';

  @override
  String get manualChoosePair => 'Chọn cặp';

  @override
  String get manualDirection => 'Hướng';

  @override
  String get manualSpotLongOnly => 'Giao dịch Spot chỉ có Long.';

  @override
  String get manualEntryPrice => 'Giá vào';

  @override
  String get manualExitPrice => 'Giá thoát';

  @override
  String get manualLeverageHint => 'Số nguyên, ví dụ 5 cho 5x.';

  @override
  String get manualExitHint =>
      'Khi có thời gian thoát, lệnh được coi là đã đóng.';

  @override
  String get manualFeeHint =>
      'Tổng phí đã trả, tính bằng USDT; để trống thì là 0 với lệnh đã đóng.';

  @override
  String get manualFundingHint => 'Tính bằng USDT: + là nhận, - là trả.';

  @override
  String get manualRecord => 'Ghi lệnh';

  @override
  String get manualSave => 'Lưu lệnh';

  @override
  String get manualTimeNotSet => 'Chưa chọn';

  @override
  String get manualClearTime => 'Xoá thời điểm thoát';

  @override
  String get manualRuleSpotLong => 'lệnh Spot chỉ có thể là Long';

  @override
  String get manualRuleLong => 'cắt lỗ dưới giá vào, chốt lời trên giá vào';

  @override
  String get manualRuleShort => 'cắt lỗ trên giá vào, chốt lời dưới giá vào';

  @override
  String get manualDirectionLong => 'long';

  @override
  String get manualDirectionShort => 'short';

  @override
  String get manualErrEntryFuture => 'Thời gian vào không được ở tương lai.';

  @override
  String get manualErrExitOrder =>
      'Thời gian thoát phải sau thời gian vào và không được ở tương lai.';

  @override
  String get manualErrUnknown => 'Hãy chọn một mục trong danh sách.';

  @override
  String get journalRecordTrade => 'Ghi lệnh';

  @override
  String get journalEditTrade => 'Sửa lệnh';

  @override
  String get perfTitle => 'Hiệu suất';

  @override
  String get perfSubtitle =>
      'Thống kê các lệnh đã đóng, theo ngày thoát lệnh (UTC+7).';

  @override
  String get perfOpenJournal => 'Nhật ký';

  @override
  String get perfPeriod7d => '7N';

  @override
  String get perfPeriod30d => '30N';

  @override
  String get perfPeriod90d => '90N';

  @override
  String get perfPeriod1y => '1 năm';

  @override
  String get perfPeriodCustom => 'Tùy chọn';

  @override
  String get perfFrom => 'Từ';

  @override
  String get perfTo => 'Đến ngày (tính cả ngày này)';

  @override
  String get perfErrPeriod => 'Chọn một ngày hợp lệ.';

  @override
  String get perfMarketAll => 'Tất cả';

  @override
  String get perfSourcePlan => 'Plan';

  @override
  String get perfSourceAll => 'Tất cả nguồn';

  @override
  String get perfPairAll => 'Tất cả cặp';

  @override
  String get perfStrategyAll => 'Mọi chiến lược';

  @override
  String get perfUnassigned => 'Chưa gán chiến lược';

  @override
  String get perfProvisionalHint =>
      'Funding của các lệnh này có thể chưa về đủ nên tổng số còn có thể đổi.';

  @override
  String get perfTotalNetPnl => 'Tổng lãi/lỗ ròng';

  @override
  String get perfNetNote => 'Sau phí và funding';

  @override
  String get perfTradesWinRate => 'Số lệnh · tỷ lệ thắng';

  @override
  String get perfProfitFactor => 'Hệ số lợi nhuận';

  @override
  String get perfMaxDrawdown => 'Sụt giảm lớn nhất';

  @override
  String get perfCosts => 'Phí · funding';

  @override
  String get perfAdvancedTitle => 'Chỉ số nâng cao';

  @override
  String get perfLockedList =>
      'Đường vốn, các chỉ số nâng cao và phân tích theo coin, chiến lược và thị trường.';

  @override
  String get perfCurveTitle => 'Đường vốn';

  @override
  String get perfCurveCumulative => 'Lãi/lỗ ròng cộng dồn';

  @override
  String get perfCurveDrawdown => 'Sụt giảm';

  @override
  String get perfCurveDays =>
      'Mỗi điểm là một ngày có lệnh thoát · ngày theo UTC+7';

  @override
  String get perfAverageWin => 'Lãi trung bình';

  @override
  String get perfAverageLoss => 'Lỗ trung bình';

  @override
  String get perfPlannedRr => 'R:R kế hoạch trung bình';

  @override
  String get perfRealizedR => 'R thực tế trung bình';

  @override
  String get perfLargestWin => 'Lãi lớn nhất';

  @override
  String get perfLargestLoss => 'Lỗ lớn nhất';

  @override
  String get perfMaxLosses => 'Chuỗi thua dài nhất';

  @override
  String get perfEntryDeviation => 'Độ lệch giá vào trung bình';

  @override
  String get perfLateEntry => 'Chi phí vào lệnh trễ';

  @override
  String get perfMae => 'MAE trung bình';

  @override
  String get perfMfe => 'MFE trung bình';

  @override
  String get perfBreakdownTitle => 'Phân tích theo nhóm';

  @override
  String get perfByCoin => 'Theo coin';

  @override
  String get perfByStrategy => 'Theo chiến lược';

  @override
  String get perfByMarket => 'Theo thị trường';

  @override
  String manualErrLeverage(String field, String max) {
    return '$field phải là số nguyên từ 1 đến $max.';
  }

  @override
  String manualErrNumber(String field) {
    return '$field phải là một số.';
  }

  @override
  String manualErrPositive(String field) {
    return '$field phải lớn hơn 0.';
  }

  @override
  String manualErrRange(String field) {
    return '$field nằm ngoài phạm vi cho phép.';
  }

  @override
  String perfProvisional(int count) {
    return 'Bao gồm giao dịch tạm tính: $count.';
  }

  @override
  String perfSplit(int wins, int losses, int breakeven) {
    return '$wins thắng · $losses thua · $breakeven hòa';
  }

  @override
  String perfFactorNote(String r, String rr) {
    return 'R thực tế TB $r · R:R kế hoạch TB $rr';
  }

  @override
  String perfDrawdownNote(int count) {
    return 'Chuỗi thua dài nhất $count';
  }

  @override
  String perfFundingNote(String value) {
    return 'Funding $value (+ nhận, − trả)';
  }

  @override
  String perfCurveLabel(String value) {
    return 'Lãi/lỗ ròng cộng dồn và mức sụt giảm theo ngày, kết thúc ở $value USDT';
  }

  @override
  String perfTradesWithR(int count) {
    return '$count giao dịch có cắt lỗ';
  }

  @override
  String perfRowLine(
    int trades,
    String split,
    String winRate,
    String factor,
    String r,
  ) {
    return '$trades giao dịch · T/T/H $split · thắng $winRate · PF $factor · R TB $r';
  }

  @override
  String journalLastDays(int days) {
    return '$days ngày gần nhất';
  }

  @override
  String planLevelHistory(int count) {
    return 'Thay đổi mức giá ($count)';
  }

  @override
  String planWarnings(int count) {
    return 'Cảnh báo ($count)';
  }

  @override
  String msg16(String direction, String rule) {
    return 'Với vị thế $direction: $rule.';
  }

  @override
  String get msg18 => 'Plan này có cảnh báo chặn nên không thể kích hoạt.';

  @override
  String get msg19 => 'Đã kích hoạt plan giao dịch.';

  @override
  String get msg20 =>
      'Hủy plan giao dịch này? Thao tác này không thể hoàn tác.';

  @override
  String msg21(String price, String pnl) {
    return 'Đóng vị thế này ở khoảng $price? Lãi/lỗ ước tính: $pnl.';
  }

  @override
  String msg51(String deviation, String quantity, String rr) {
    return 'Giá đã lệch ${deviation}R so với plan. Khối lượng mới $quantity, R:R $rr. Vẫn kích hoạt?';
  }

  @override
  String msg52(String deviation, String max) {
    return 'Giá đã lệch ${deviation}R so với plan, vượt mức cho phép ${max}R hoặc đã qua điểm chốt lời. Plan chưa được kích hoạt.';
  }

  @override
  String msg45(String pair) {
    return '$pair đã có trong watchlist của bạn.';
  }

  @override
  String watchCount(int count, int limit) {
    return '$count / $limit cặp';
  }

  @override
  String watchCountNoLimit(int count) {
    return '$count cặp';
  }

  @override
  String get watchEmptyTitle => 'Chưa theo dõi cặp nào';

  @override
  String get watchEmptyBody =>
      'Thêm cặp để theo dõi giá, điểm setup và cảnh báo.';

  @override
  String get watchAddPair => 'Thêm cặp';

  @override
  String get watchAdded => 'Đã thêm';

  @override
  String get watchAdd => 'Thêm';

  @override
  String get watchUnlabelled => 'Khác';

  @override
  String watchScore(String score) {
    return 'Điểm $score';
  }

  @override
  String get watchScoreInsufficient => 'Điểm: chưa đủ dữ liệu';

  @override
  String watchAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cảnh báo',
      zero: 'Không có cảnh báo',
    );
    return '$_temp0';
  }

  @override
  String get watchUnlisted => 'Hiện không khả dụng';

  @override
  String get watchEdit => 'Sửa nhãn và ghi chú';

  @override
  String get watchRemove => 'Xóa';

  @override
  String get watchLabel => 'Nhãn';

  @override
  String get watchNote => 'Ghi chú';

  @override
  String get watchSave => 'Lưu';

  @override
  String get watchSearchPairs => 'Tìm cặp hoặc coin';

  @override
  String get upgradeViewPlans => 'Xem các gói';

  @override
  String get watchAddToWatchlist => 'Thêm vào watchlist';

  @override
  String get watchWatching => 'Đang theo dõi';

  @override
  String get watchReorder => 'Sắp xếp';

  @override
  String get watchReorderHint => 'Kéo ≡ để đổi thứ tự';

  @override
  String get watchReorderDone => 'Xong';

  @override
  String get watchReorderHandle => 'Kéo để sắp xếp';

  @override
  String get watchMoveUp => 'Lên trên';

  @override
  String get watchMoveDown => 'Xuống dưới';

  @override
  String get alertsTitle => 'Cảnh báo';

  @override
  String get alertsNew => 'Cảnh báo mới';

  @override
  String get alertCreate => 'Tạo cảnh báo';

  @override
  String get alertEdit => 'Sửa cảnh báo';

  @override
  String get alertsAll => 'Tất cả';

  @override
  String get alertStatusACTIVE => 'Đang bật';

  @override
  String get alertStatusPAUSED => 'Tạm dừng';

  @override
  String get alertStatusTRIGGERED => 'Đã kích hoạt';

  @override
  String get alertStatusEXPIRED => 'Hết hạn';

  @override
  String get alertTypeAll => 'Tất cả loại';

  @override
  String get alertTypePRICE => 'Giá';

  @override
  String get alertTypeINDICATOR => 'Chỉ báo';

  @override
  String get alertsEmpty => 'Chưa có cảnh báo nào.';

  @override
  String get alertsEmptyBody =>
      'Tạo cảnh báo từ một cặp trong Thị trường, hoặc tại đây.';

  @override
  String get alertsEmptyFiltered => 'Không có cảnh báo nào khớp bộ lọc.';

  @override
  String alertTriggerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã kích hoạt $count lần',
      one: 'Đã kích hoạt 1 lần',
      zero: 'Chưa kích hoạt',
    );
    return '$_temp0';
  }

  @override
  String alertLastTriggered(String time) {
    return 'lần cuối $time';
  }

  @override
  String alertExpires(String date) {
    return 'Hết hạn $date';
  }

  @override
  String get alertNoExpiry => 'Không hết hạn';

  @override
  String get alertPause => 'Tạm dừng';

  @override
  String get alertResume => 'Bật lại';

  @override
  String get alertDelete => 'Xóa';

  @override
  String get alertDeleteTitle => 'Xóa cảnh báo';

  @override
  String alertDeleteConfirm(String condition, String pair) {
    return 'Xóa cảnh báo $condition trên $pair? Thao tác này không thể hoàn tác.';
  }

  @override
  String get alertDeleted => 'Đã xóa cảnh báo.';

  @override
  String get alertPaused => 'Đã tạm dừng cảnh báo.';

  @override
  String get alertResumed => 'Đã bật lại cảnh báo.';

  @override
  String get alertResumeExpired =>
      'Cảnh báo này đã hết hạn. Hãy sửa để đặt hạn mới.';

  @override
  String get alertIndicatorRSI_14 => 'RSI (14)';

  @override
  String get alertIndicatorMACD_CROSS => 'MACD cắt';

  @override
  String get alertIndicatorEMA_CROSS => 'EMA 20 / EMA 50 cắt nhau';

  @override
  String get alertIndicatorFUNDING_RATE => 'Funding rate';

  @override
  String get alertIndicatorOPEN_INTEREST_CHANGE =>
      'Thay đổi open interest (1h)';

  @override
  String get alertConditionCROSS_ABOVE => 'Cắt lên trên';

  @override
  String get alertConditionCROSS_BELOW => 'Cắt xuống dưới';

  @override
  String get alertConditionGREATER_THAN => 'Lớn hơn';

  @override
  String get alertConditionLESS_THAN => 'Nhỏ hơn';

  @override
  String get alertCrossMACD_ABOVE => 'MACD cắt lên đường tín hiệu';

  @override
  String get alertCrossMACD_BELOW => 'MACD cắt xuống đường tín hiệu';

  @override
  String get alertCrossEMA_ABOVE => 'EMA 20 cắt lên EMA 50';

  @override
  String get alertCrossEMA_BELOW => 'EMA 20 cắt xuống EMA 50';

  @override
  String get alertModeONCE => 'Một lần';

  @override
  String get alertModeONCE_PER_BAR => 'Một lần mỗi nến';

  @override
  String get alertModeEVERY_TIME => 'Mỗi lần';

  @override
  String get alertModeHint =>
      'Một lần: dừng sau lần kích hoạt đầu tiên; một lần mỗi nến: tối đa một lần mỗi cây nến (1h với cảnh báo giá); mỗi lần: chờ hết thời gian nghỉ.';

  @override
  String get alertPairField => 'Cặp';

  @override
  String get alertPairSearch => 'Tìm cặp hoặc coin';

  @override
  String get alertAddsToWatchlist =>
      'Cặp này sẽ được thêm vào watchlist cùng với cảnh báo.';

  @override
  String get alertMarketField => 'Thị trường';

  @override
  String get alertTypeField => 'Loại cảnh báo';

  @override
  String get alertIndicatorField => 'Chỉ báo';

  @override
  String get alertTimeframeField => 'Khung thời gian';

  @override
  String get alertConditionField => 'Điều kiện';

  @override
  String get alertPriceField => 'Giá mục tiêu';

  @override
  String get alertPriceHint => 'Làm tròn theo bước giá của cặp.';

  @override
  String get alertRsiField => 'Mức RSI';

  @override
  String get alertPercentField => 'Thay đổi trong 1 giờ (%)';

  @override
  String get alertFundingField => 'Funding rate (%)';

  @override
  String alertLastPrice(String price) {
    return 'Giá gần nhất $price';
  }

  @override
  String alertMarkPrice(String price) {
    return 'Giá mark $price';
  }

  @override
  String get alertTriggerField => 'Kích hoạt';

  @override
  String get alertCooldownField => 'Thời gian nghỉ (phút)';

  @override
  String get alertChannelsField => 'Kênh';

  @override
  String get alertInApp => 'Trong ứng dụng (luôn bật)';

  @override
  String get alertEmail => 'Email';

  @override
  String get alertPush => 'Push';

  @override
  String get alertExpiryField => 'Hết hạn';

  @override
  String alertExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ngày',
    );
    return '$_temp0';
  }

  @override
  String get alertExpiryKeep => 'Giữ như hiện tại';

  @override
  String get alertSave => 'Lưu cảnh báo';

  @override
  String get alertNotListed =>
      'Cặp này không niêm yết trên thị trường đã chọn.';

  @override
  String get alertFuturesOnly =>
      'Cảnh báo funding rate và open interest chỉ có ở Futures.';

  @override
  String alertErrPositive(String field) {
    return '$field phải lớn hơn 0.';
  }

  @override
  String alertErrCooldown(String field) {
    return '$field phải từ 1 phút trở lên.';
  }

  @override
  String get alertErrExpiry => 'Hạn phải ở tương lai và trong vòng 90 ngày.';

  @override
  String alertErrNumber(String field) {
    return '$field phải là một số.';
  }

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get notificationsAll => 'Tất cả';

  @override
  String get notificationsUnread => 'Chưa đọc';

  @override
  String get notificationsMarkAll => 'Đánh dấu tất cả đã đọc';

  @override
  String get notificationsAllRead => 'Đã đánh dấu tất cả thông báo là đã đọc.';

  @override
  String get notificationsEmpty => 'Chưa có thông báo.';

  @override
  String get notificationsEmptyUnread => 'Bạn đã xem hết thông báo.';

  @override
  String get notificationsView => 'Xem';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thông báo chưa đọc',
    );
    return '$_temp0';
  }

  @override
  String get notificationAgeNow => 'vừa xong';

  @override
  String notificationAgeMinutes(int n) {
    return '$n phút trước';
  }

  @override
  String notificationAgeHours(int n) {
    return '$n giờ trước';
  }

  @override
  String notificationAgeDays(int n) {
    return '$n ngày trước';
  }

  @override
  String get homeSearch => 'Tìm cặp';

  @override
  String get homeSeeAll => 'Xem tất cả';

  @override
  String get homeWatchlist => 'Watchlist';

  @override
  String get homeWatchlistEmpty => 'Chưa theo dõi cặp nào.';

  @override
  String get homePlans => 'Plan và vị thế';

  @override
  String get homePlansActive => 'Đang chạy';

  @override
  String homePlansActiveCount(int count) {
    return 'Đang chạy ($count)';
  }

  @override
  String get homePlansExecuted => 'Đã thực hiện';

  @override
  String homeOpenPositions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vị thế đang mở',
      zero: 'Không có vị thế đang mở',
    );
    return '$_temp0';
  }

  @override
  String homeOpenPositionsMore(int count) {
    return '$count+ vị thế đang mở';
  }

  @override
  String get homePlansEmptyActive => 'Không có plan đang chạy.';

  @override
  String get homePlansEmptyExecuted => 'Không có plan đã thực hiện.';

  @override
  String homePlanLevels(String entry, String stop, String target) {
    return 'Giá vào $entry · SL $stop · TP $target';
  }

  @override
  String get homeDirectionLong => 'Long';

  @override
  String get homeDirectionShort => 'Short';

  @override
  String get homePositionOpen => 'Vị thế đang mở';

  @override
  String get homePositionClosed => 'Vị thế đã đóng';

  @override
  String get planCreate => 'Plan mới';

  @override
  String get planEdit => 'Sửa plan';

  @override
  String get homeCreatePlan => 'Tạo plan';

  @override
  String get planFormCreateTitle => 'Plan giao dịch mới';

  @override
  String get planFormBackToPlan => 'Về kế hoạch';

  @override
  String get planFormSectionPair => 'Cặp và thị trường';

  @override
  String get planFormSectionEntry => 'Vào lệnh';

  @override
  String get planFormSectionExits => 'Thoát lệnh';

  @override
  String get planFormSectionValidity => 'Hiệu lực';

  @override
  String get planFormSectionSizing => 'Khối lượng';

  @override
  String get planFormSectionExpiry => 'Hết hạn và ghi chú';

  @override
  String get planFormPair => 'Cặp';

  @override
  String get planFormChoosePair => 'Chọn cặp';

  @override
  String get planFormSearchPair => 'Tìm coin';

  @override
  String get planFormNoPairs =>
      'Chưa có cặp nào được bật trên thị trường này nên chưa tạo được plan.';

  @override
  String get planFormMarket => 'Thị trường';

  @override
  String get planFormDirection => 'Hướng';

  @override
  String get planFormSpotLongOnly => 'Plan Spot chỉ có Long.';

  @override
  String get planFormTimeframe => 'Khung thời gian phân tích';

  @override
  String get planFormTimeframeStyle => 'Mặc định theo phong cách giao dịch';

  @override
  String get planFormTimeframeHint =>
      'Khung thời gian dùng để phân tích plan. Điểm setup dùng khung thời gian riêng theo phong cách của bạn.';

  @override
  String get planFormEntryLimit => 'Limit';

  @override
  String get planFormEntryMarket => 'Market';

  @override
  String get planFormEntryStop => 'Stop';

  @override
  String get planFormEntryPrice => 'Giá vào';

  @override
  String get planFormStopPrice => 'Giá stop';

  @override
  String get planFormStopHint =>
      'Vào lệnh market khi giá chạm mức này: trên giá hiện tại với Long, dưới giá hiện tại với Short. Lệnh khớp ở giá stop, hoặc tệ hơn nếu giá nhảy qua mức đó.';

  @override
  String get planFormMarketPrice => 'Giá gần nhất hiện tại';

  @override
  String get planFormMarketNote =>
      'Lệnh vào market dùng giá gần nhất hiện tại; giá này hiện trong bảng rủi ro.';

  @override
  String get planFormExpectedFill => 'Giá khớp ước tính (có trượt giá)';

  @override
  String get planFormExpectedFillNote =>
      'Giá hiện tại cộng thêm mức trượt giá đã cấu hình; khối lượng vị thế được tính theo giá này. Lệnh khớp trên tài khoản demo theo giá thị trường lúc đó nên có thể khác.';

  @override
  String get planFormInvalidation => 'Giá vô hiệu (không bắt buộc)';

  @override
  String get planFormInvalidationName => 'Giá vô hiệu';

  @override
  String get planFormInvalidationHint =>
      'Nếu giá chạm mức này trước khi vào lệnh, plan sẽ mất hiệu lực. Đặt mức này phía sau giá hiện tại, ở phía ngược với giá vào.';

  @override
  String get planFormInvalidationMarket =>
      'Lệnh vào market không có giá vô hiệu.';

  @override
  String get planFormDeviation => 'Độ lệch giá vào tối đa (R, không bắt buộc)';

  @override
  String get planFormDeviationName => 'Độ lệch giá vào tối đa';

  @override
  String get planFormDeviationHint =>
      'Giới hạn của riêng bạn cho một lệnh vào market ở giá xấu hơn, lớn hơn 0 và tối đa 0,75 R. Để trống sẽ dùng 0,75 R.';

  @override
  String get planFormCapital => 'Vốn tài khoản';

  @override
  String get planFormCapitalHint =>
      'Vốn mặc định trong Hồ sơ & Cài đặt; mọi plan đều tính khối lượng theo vốn này.';

  @override
  String get planFormCapitalMissing =>
      'Hãy đặt vốn mặc định trong Hồ sơ và cài đặt trước: mọi plan đều tính khối lượng theo vốn này.';

  @override
  String get planFormCapitalSet => 'Đặt trong Hồ sơ và cài đặt';

  @override
  String get planFormCapitalChange => 'Đổi trong Hồ sơ và cài đặt';

  @override
  String get planFormRisk => 'Rủi ro mỗi lệnh (%)';

  @override
  String get planFormRiskHint =>
      'Từ 0,1 đến 10 %. Để trống sẽ dùng giá trị mặc định.';

  @override
  String get planFormLeverageHint =>
      'Số nguyên từ 1 đến mức tối đa cho khối lượng vị thế. Để trống sẽ dùng 1x.';

  @override
  String get planFormMargin => 'Chế độ ký quỹ';

  @override
  String get planFormIsolated => 'Isolated';

  @override
  String get planFormIsolatedHint =>
      'Plan dùng ký quỹ isolated: chỉ phần ký quỹ của vị thế này có thể bị mất.';

  @override
  String get planFormExpiry => 'Hết hạn (không bắt buộc)';

  @override
  String get planFormExpiryHint =>
      'Để trống thì lệnh vào limit hoặc stop sẽ có hạn 7 ngày.';

  @override
  String get planFormExpiryNone => 'Chưa chọn';

  @override
  String get planFormExpiryClear => 'Xoá hạn';

  @override
  String get planFormNoteHint => 'Tối đa 1000 ký tự.';

  @override
  String get planFormRiskTitle => 'Tính toán rủi ro';

  @override
  String get planFormRiskUpdating => 'Đang cập nhật…';

  @override
  String get planFormRiskIdle => 'Điền các trường để xem tính toán rủi ro.';

  @override
  String get planFormRiskStale =>
      'Hãy sửa các trường được đánh dấu; đang hiện kết quả tính gần nhất.';

  @override
  String get planFormRiskQuantity =>
      'Ngân sách rủi ro không đủ mua khối lượng tối thiểu của cặp.';

  @override
  String get planFormRiskNotional =>
      'Vị thế nằm ngoài giới hạn giá trị danh nghĩa của cặp (giá trị tối thiểu hoặc bậc đòn bẩy lớn nhất).';

  @override
  String get planFormPriceUnavailable =>
      'Chưa có giá hiện tại. Hãy thử lại sau giây lát.';

  @override
  String get planFormNotional => 'Giá trị danh nghĩa (USDT)';

  @override
  String get planFormMaintenance => 'Tỷ lệ ký quỹ duy trì';

  @override
  String get planFormCostsTitle => 'Phí và trượt giá (ước tính)';

  @override
  String get planFormEntryFee => 'Phí vào lệnh (USDT)';

  @override
  String get planFormSlExitFee => 'Phí thoát lệnh khi cắt lỗ (USDT)';

  @override
  String get planFormTpExitFee => 'Phí thoát lệnh khi chốt lời (USDT)';

  @override
  String get planFormSlippage => 'Trượt giá (USDT)';

  @override
  String get planFormFeeShare => 'Tỷ trọng so với rủi ro';

  @override
  String get planFormCostsNote =>
      'Lỗ thực tế và lợi nhuận / rủi ro sau phí đã tính phí vào lệnh, phí thoát lệnh ở mức cắt lỗ (hoặc chốt lời) và mức trượt giá đã cấu hình. Chưa tính funding và phí thanh lý.';

  @override
  String get planFormWarningsTitle => 'Cảnh báo';

  @override
  String get planFormNoWarnings => 'Plan này không có cảnh báo nào.';

  @override
  String get planFormBlockedHint => 'Hãy sửa plan để xử lý các cảnh báo chặn.';

  @override
  String get planFormSaveDraft => 'Lưu nháp';

  @override
  String get planFormSaveActivate => 'Lưu và kích hoạt';

  @override
  String get planFormFuturesMarginNote =>
      'Khi kích hoạt, cặp này trên tài khoản demo được đặt margin isolated theo đòn bẩy của plan.';

  @override
  String get planFormDeviationTitle => 'Giá vào đã thay đổi';

  @override
  String get planFormDeviationActivate => 'Vẫn kích hoạt';

  @override
  String get planFormDeviationLimit => 'Giới hạn độ lệch của bạn';

  @override
  String get planFormDeviationRiskKept =>
      'Rủi ro vẫn giữ đúng như bạn đã lập: khối lượng được tính lại theo giá mới.';

  @override
  String get planFormDeviationPastTarget =>
      'Giá đã chạm mức chốt lời kể từ khi lưu plan. Plan chưa được kích hoạt.';

  @override
  String get planFormErrLeverageMax =>
      'Đòn bẩy vượt mức tối đa cho khối lượng vị thế này, hoặc cặp chưa có bậc đòn bẩy.';

  @override
  String get planFormErrFuture => 'Hạn phải ở tương lai.';

  @override
  String get planFormRuleLong => 'cắt lỗ < giá vào < chốt lời';

  @override
  String get planFormRuleShort => 'chốt lời < giá vào < cắt lỗ';

  @override
  String get planFormRuleLevelsLong =>
      'cắt lỗ < giá vào < chốt lời, và giá hiện tại chưa chạm mức nào';

  @override
  String get planFormRuleLevelsShort =>
      'chốt lời < giá vào < cắt lỗ, và giá hiện tại chưa chạm mức nào';

  @override
  String get planFormRuleInvalidation =>
      'giá vô hiệu phải nằm phía sau giá hiện tại, ở phía ngược với giá vào';

  @override
  String get planFormRuleStopLong =>
      'giá stop phải cao hơn giá hiện tại; giá đã chạm mức này, hãy dùng lệnh vào market';

  @override
  String get planFormRuleStopShort =>
      'giá stop phải thấp hơn giá hiện tại; giá đã chạm mức này, hãy dùng lệnh vào market';

  @override
  String get planFormDirectionLong => 'long';

  @override
  String get planFormDirectionShort => 'short';

  @override
  String planFormEditTitle(String pair) {
    return 'Sửa kế hoạch $pair';
  }

  @override
  String planFormNotEditable(String status) {
    return 'Chỉ sửa được plan nháp. Plan này đang ở trạng thái $status.';
  }

  @override
  String planFormCapitalValue(String amount) {
    return '$amount USDT';
  }

  @override
  String planFormFeeShareValue(String share) {
    return 'Phí và trượt giá chiếm $share% rủi ro';
  }

  @override
  String planFormDeviationValue(String value) {
    return '$value R';
  }

  @override
  String planFormErrNumber(String field) {
    return '$field phải là một số.';
  }

  @override
  String planFormErrPositive(String field) {
    return '$field phải lớn hơn 0.';
  }

  @override
  String planFormErrLeverage(String field) {
    return '$field phải là số nguyên từ 1 trở lên.';
  }

  @override
  String planFormErrTooLong(String field, String max) {
    return '$field tối đa $max ký tự.';
  }

  @override
  String planFormErrDeviation(String field, String max) {
    return '$field phải lớn hơn 0 và tối đa $max R.';
  }

  @override
  String get planStatusDraft => 'Nháp';

  @override
  String get planStatusActive => 'Đang chạy';

  @override
  String get planStatusExecuted => 'Đã thực hiện';

  @override
  String get planStatusCancelled => 'Đã hủy';

  @override
  String get planStatusExpired => 'Hết hạn';

  @override
  String get planStatusInvalidated => 'Mất hiệu lực';

  @override
  String get homePerformance => 'Hiệu suất';

  @override
  String get homePerformanceTrades => 'Số lệnh';

  @override
  String get homePerformanceWinRate => 'Tỷ lệ thắng';

  @override
  String get homePerformanceNetPnl => 'P/L ròng (USDT)';

  @override
  String get homePerformanceEmpty => 'Chưa có giao dịch đã đóng.';

  @override
  String get homePerformanceUnavailable => 'Hiệu suất chưa khả dụng.';

  @override
  String get homeNews => 'Tin mới nhất';

  @override
  String get homeNewsEmpty => 'Không có tin trong 7 ngày qua.';

  @override
  String get newsBullish => 'Tích cực';

  @override
  String get newsNeutral => 'Trung lập';

  @override
  String get newsBearish => 'Tiêu cực';

  @override
  String get homeAcademy => 'Academy';

  @override
  String homeAcademyPath(int done, int total) {
    return 'Lộ trình cơ bản $done/$total';
  }

  @override
  String get homeAcademyStart => 'Học crypto từng bước';

  @override
  String get accountAcademy => 'Academy';

  @override
  String get academyTitle => 'Học viện Crypto';

  @override
  String get academySubtitle =>
      'Kiến thức crypto giải thích dễ hiểu, từ đồng coin đầu tiên đến quản lý rủi ro.';

  @override
  String get academyPathTitle => 'Lộ trình cho người mới';

  @override
  String academyPathProgress(int done, int total) {
    return 'Đã học $done/$total bài của lộ trình';
  }

  @override
  String academyReadProgress(int done, int total) {
    return 'Bạn đã đọc $done/$total bài';
  }

  @override
  String get academyLessons => 'Bài học';

  @override
  String get academyAllTopics => 'Tất cả chủ đề';

  @override
  String get academyAllLevels => 'Mọi trình độ';

  @override
  String get academyLevelBeginner => 'Cơ bản';

  @override
  String get academyLevelIntermediate => 'Trung cấp';

  @override
  String get academyLevelAdvanced => 'Nâng cao';

  @override
  String get academySearch => 'Tìm bài học…';

  @override
  String get academyNoLessons => 'Không có bài học nào khớp với bộ lọc.';

  @override
  String academyReadingTime(int minutes) {
    return '$minutes phút đọc';
  }

  @override
  String get academyGlossary => 'Thuật ngữ';

  @override
  String get academyGlossarySubtitle =>
      'Định nghĩa ngắn gọn các thuật ngữ thường gặp trong crypto.';

  @override
  String get academyGlossaryTeaser => 'Gặp một từ chưa hiểu?';

  @override
  String get academyOpenGlossary => 'Mở bảng thuật ngữ';

  @override
  String get academySearchTerms => 'Tìm thuật ngữ…';

  @override
  String get academyAllLetters => 'Tất cả';

  @override
  String get academyNoTerms => 'Không có thuật ngữ nào khớp.';

  @override
  String get academyReadLesson => 'Đọc bài học';

  @override
  String get academySummary => 'Tóm tắt nhanh';

  @override
  String get academyTryInApp => 'Thử ngay trong ứng dụng';

  @override
  String get academyPrevious => 'Bài trước';

  @override
  String get academyNext => 'Bài tiếp theo';

  @override
  String get academyRelated => 'Bài liên quan';

  @override
  String academyUpdated(String date) {
    return 'Cập nhật $date';
  }

  @override
  String academyPhotoCredit(String credit) {
    return 'Ảnh: $credit';
  }

  @override
  String get academyNotFound =>
      'Bài học không tồn tại hoặc chưa được xuất bản.';

  @override
  String get academyBack => 'Quay lại Học viện';

  @override
  String get academyDisclaimer =>
      'Nội dung chỉ nhằm mục đích giáo dục, không phải lời khuyên đầu tư.';

  @override
  String get academyMarkLearned => 'Đánh dấu đã học';

  @override
  String get academyLearned => 'Đã học';

  @override
  String get academyUnmarkHint => 'Bấm lần nữa để bỏ đánh dấu.';

  @override
  String get academyRetry => 'Thử lại';

  @override
  String get navTrade => 'Giao dịch';

  @override
  String get navAssets => 'Tài sản';

  @override
  String get paperDemoBanner =>
      'Demo · tiền ảo. Lệnh không bao giờ gửi tới sàn.';

  @override
  String get tradeSpot => 'Spot';

  @override
  String get tradeFutures => 'Futures';

  @override
  String get tradeChoosePair => 'Chọn cặp';

  @override
  String get tradeBuy => 'Mua';

  @override
  String get tradeSell => 'Bán';

  @override
  String tradeBuyAsset(String asset) {
    return 'Mua $asset';
  }

  @override
  String tradeSellAsset(String asset) {
    return 'Bán $asset';
  }

  @override
  String get tradeKindLimit => 'Limit';

  @override
  String get tradeKindMarket => 'Market';

  @override
  String get tradeKindStopLimit => 'Stop Limit';

  @override
  String get tradeKindStopMarket => 'Stop Market';

  @override
  String get tradeKindOco => 'OCO';

  @override
  String get tradeKindLimitTpSl => 'Limit TP/SL';

  @override
  String get tradeKindPostOnly => 'Post-only';

  @override
  String get tradeKindOto => 'OTO';

  @override
  String get tradeTrailing => 'Trailing % (không bắt buộc)';

  @override
  String get tradePendingPrice => 'Sau đó lệnh ngược lại tại';

  @override
  String get tradeTifGtc => 'GTC · hiệu lực tới khi hủy';

  @override
  String get tradeTifIoc => 'IOC · khớp ngay, hủy phần còn lại';

  @override
  String get tradeTifFok => 'FOK · khớp hết ngay hoặc hủy';

  @override
  String get tradePrice => 'Giá';

  @override
  String get tradeAmount => 'Số lượng';

  @override
  String get tradeTotal => 'Tổng';

  @override
  String get tradeStop => 'Stop';

  @override
  String get tradeTakeProfit => 'Chốt lời';

  @override
  String get tradeStopLoss => 'Cắt lỗ';

  @override
  String get tradeStopLimit => 'Stop limit (không bắt buộc)';

  @override
  String get tradeByAmount => 'Theo số lượng';

  @override
  String get tradeByTotal => 'Theo tổng tiền';

  @override
  String tradeAvailable(String amount, String asset) {
    return 'Khả dụng $amount $asset';
  }

  @override
  String get tradeConfirmTitle => 'Xác nhận lệnh demo';

  @override
  String get tradeConfirm => 'Xác nhận';

  @override
  String get tradePlaced => 'Đã đặt lệnh demo.';

  @override
  String tradeOpenOrders(int count) {
    return 'Lệnh đang mở ($count)';
  }

  @override
  String get tradeMarketTrades => 'Giao dịch thị trường';

  @override
  String get tradeCancel => 'Hủy';

  @override
  String get tradeCancelAll => 'Hủy tất cả';

  @override
  String get tradeCanceled => 'Đã hủy lệnh.';

  @override
  String get tradeNoOpenOrders => 'Không có lệnh đang mở trên cặp này.';

  @override
  String get tradeNoTrades => 'Chưa có giao dịch nào.';

  @override
  String tradeTick(String size) {
    return 'Bước giá $size';
  }

  @override
  String get tradeBookPrice => 'Giá';

  @override
  String get tradeBookAmount => 'Số lượng';

  @override
  String get accountConfirmOrders => 'Xác nhận lệnh demo trước khi gửi';

  @override
  String get paperErrRequired => 'Bắt buộc.';

  @override
  String get paperErrPositive => 'Nhập số lớn hơn 0.';

  @override
  String paperErrStep(String limit) {
    return 'Hãy nhập bội số của $limit.';
  }

  @override
  String paperErrAtLeast(String limit) {
    return 'Hãy nhập tối thiểu $limit.';
  }

  @override
  String paperErrAtMost(String limit) {
    return 'Hãy nhập tối đa $limit.';
  }

  @override
  String paperErrMinNotional(String limit, String asset) {
    return 'Giá trị lệnh tối thiểu $limit $asset.';
  }

  @override
  String paperErrMaxNotional(String limit, String asset) {
    return 'Giá trị lệnh tối đa $limit $asset.';
  }

  @override
  String paperErrPercentBelow(String limit) {
    return 'Quá thấp so với giá gần nhất: hãy nhập tối thiểu $limit.';
  }

  @override
  String paperErrPercentAbove(String limit) {
    return 'Quá cao so với giá gần nhất: hãy nhập tối đa $limit.';
  }

  @override
  String get paperErrStopSide => 'Giá stop nằm sai phía so với giá hiện tại.';

  @override
  String get paperErrTakeProfitSide =>
      'Giá chốt lời nằm sai phía so với giá hiện tại.';

  @override
  String get paperErrInsufficient => 'Số dư khả dụng không đủ cho lệnh này.';

  @override
  String get paperErrNotOpen => 'Lệnh này không còn mở.';

  @override
  String get paperErrWouldTake => 'Lệnh chỉ maker sẽ khớp ngay.';

  @override
  String get paperErrWouldTrigger => 'Điều kiện stop đã đạt ở giá gần nhất.';

  @override
  String paperErrTooManyOrders(String limit) {
    return 'Quá nhiều lệnh đang mở trên cặp này (tối đa $limit).';
  }

  @override
  String paperErrTooManyStops(String limit) {
    return 'Quá nhiều lệnh stop đang mở trên cặp này (tối đa $limit).';
  }

  @override
  String get paperErrNotValued => 'Hiện chưa quy đổi được cặp này sang USDT.';

  @override
  String get assetsTotal => 'Tổng ước tính';

  @override
  String assetsUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get assetsHidden => '••••••';

  @override
  String get assetsShowBalances => 'Hiện số dư';

  @override
  String get assetsHideBalances => 'Ẩn số dư';

  @override
  String get assetsSpot => 'Ví Spot';

  @override
  String get assetsFutures => 'Ví Futures';

  @override
  String get assetsHideSmall => 'Ẩn coin dưới 1 USDT';

  @override
  String get assetsIncomplete =>
      'Một số coin hiện chưa có giá nên không được tính vào tổng.';

  @override
  String assetsFree(String amount) {
    return 'Khả dụng $amount';
  }

  @override
  String assetsLocked(String amount) {
    return 'Trong lệnh $amount';
  }

  @override
  String get assetsNoCoins => 'Không có coin để hiển thị.';

  @override
  String get assetsTransfer => 'Chuyển tiền';

  @override
  String get assetsHistory => 'Lịch sử';

  @override
  String get assetsTradeDemo => 'Giao dịch (demo)';

  @override
  String get assetsSevenDay => 'Biến động 7 ngày';

  @override
  String get assetsActionTrade => 'Giao dịch';

  @override
  String get assetsActionPnl => 'PnL';

  @override
  String assetsApprox(String amount) {
    return '≈ $amount USDT';
  }

  @override
  String get assetsEquity => 'Giá trị tài khoản';

  @override
  String assetsEquityDays(int days) {
    return '${days}N';
  }

  @override
  String assetsEquityChart(int days) {
    return 'Giá trị tài khoản demo, $days ngày gần nhất';
  }

  @override
  String get assetsEquityEmpty =>
      'Lịch sử giá trị tài khoản bắt đầu sau ngày đầu tiên.';

  @override
  String assetsCoinPnl(String cost, String pnl) {
    return 'Giá vốn TB $cost · PnL $pnl';
  }

  @override
  String assetsSpotUpnl(String amount) {
    return 'PnL Spot chưa chốt $amount USDT';
  }

  @override
  String get assetsPnlIncomplete =>
      'Một số coin chưa có giá vốn hoặc giá nên không được tính vào tổng.';

  @override
  String get assetsFuturesPnl => 'PnL chưa chốt';

  @override
  String get assetsFuturesMargin => 'Số dư ký quỹ';

  @override
  String get assetsFuturesAvailable => 'Khả dụng';

  @override
  String get transferTitle => 'Chuyển USDT';

  @override
  String transferFrom(String wallet) {
    return 'Từ $wallet';
  }

  @override
  String transferTo(String wallet) {
    return 'Đến $wallet';
  }

  @override
  String get transferSwap => 'Đảo chiều';

  @override
  String get transferAmount => 'Số lượng (USDT)';

  @override
  String get transferMax => 'Tối đa';

  @override
  String get transferSend => 'Chuyển tiền';

  @override
  String get transferDone => 'Đã chuyển.';

  @override
  String get transferOver => 'Vượt quá số dư của ví.';

  @override
  String get transferTooPrecise => 'Tối đa 8 chữ số thập phân.';

  @override
  String get transferOverFutures =>
      'Vượt quá số có thể rút khỏi Futures: margin đang dùng và lợi nhuận chưa chốt được giữ lại.';

  @override
  String get historyOrders => 'Lệnh';

  @override
  String get historyFills => 'Khớp';

  @override
  String get historyLedger => 'Sổ cái';

  @override
  String get historyLedgerInitialGrant => 'Cấp vốn ban đầu';

  @override
  String get historyLedgerTrade => 'Giao dịch';

  @override
  String get historyLedgerFee => 'Phí';

  @override
  String get historyLedgerRealizedPnl => 'Lãi/lỗ đã chốt';

  @override
  String get historyLedgerFundingFee => 'Phí funding';

  @override
  String get historyLedgerTransfer => 'Chuyển ví';

  @override
  String get historyLedgerLiquidationFee => 'Phí thanh lý';

  @override
  String get historyLedgerInsuranceCover => 'Quỹ bảo hiểm bù lỗ';

  @override
  String get historyLedgerReset => 'Đặt lại ví';

  @override
  String get historyTransfers => 'Chuyển ví';

  @override
  String get futHistPositions => 'Vị thế';

  @override
  String get futHistIncome => 'Thu nhập';

  @override
  String get futHistConditional => 'Có điều kiện';

  @override
  String get futHistLiquidations => 'Thanh lý';

  @override
  String get futHistMargin => 'Margin';

  @override
  String get futHistAllPairs => 'Tất cả cặp';

  @override
  String get futHistAdded => 'Đã thêm';

  @override
  String get futHistReduced => 'Đã giảm';

  @override
  String futHistClosed(String quantity) {
    return 'Đã đóng $quantity';
  }

  @override
  String get historyAll => 'Tất cả';

  @override
  String get historyDay => '1N';

  @override
  String get historyWeek => '1T';

  @override
  String get historyMonth => '1Th';

  @override
  String get historyQuarter => '3Th';

  @override
  String get historyEmpty => 'Không có gì trong khoảng này.';

  @override
  String get historyAllStatuses => 'Mọi trạng thái';

  @override
  String get historyAllTypes => 'Mọi loại';

  @override
  String get orderStatusNew => 'Đang mở';

  @override
  String get orderStatusPendingNew => 'Đang chờ';

  @override
  String get orderStatusPartiallyFilled => 'Khớp một phần';

  @override
  String get orderStatusFilled => 'Đã khớp';

  @override
  String get orderStatusCanceled => 'Đã hủy';

  @override
  String get orderStatusExpired => 'Hết hạn';

  @override
  String get orderStatusRejected => 'Bị từ chối';

  @override
  String get orderTypeLimitMaker => 'Limit maker';

  @override
  String get orderTypeStopLoss => 'Cắt lỗ';

  @override
  String get orderTypeStopLossLimit => 'Stop limit';

  @override
  String get orderTypeTakeProfit => 'Chốt lời';

  @override
  String get orderTypeTakeProfitLimit => 'Take profit limit';

  @override
  String get orderReasonOcoOtherExecuted =>
      'Lệnh còn lại của cặp OCO đã được thực hiện.';

  @override
  String get orderReasonPairNotTrading =>
      'Đã hủy: cặp đã ngừng giao dịch trên sàn.';

  @override
  String get orderReasonNotFillableOnArrival =>
      'Không khớp được ngay khi đặt nên đã hết hạn.';

  @override
  String get orderReasonPostOnlyWouldTake =>
      'Post only: ở giá này lệnh sẽ khớp ngay như taker.';

  @override
  String get orderReasonInsufficientBalance =>
      'Không đủ số dư khả dụng tại thời điểm đặt lệnh.';

  @override
  String get orderReasonDepthExhausted =>
      'Một phần lệnh khớp vượt quá sổ lệnh đang hiện, ở giá cuối cùng của sổ.';

  @override
  String get homeDemo => 'Tài khoản demo';

  @override
  String homeDemoToday(String pnl) {
    return 'Hôm nay $pnl';
  }

  @override
  String get homeDemoStart => 'Luyện giao dịch với tiền ảo';

  @override
  String tradeFilled(
    String side,
    String quantity,
    String symbol,
    String price,
  ) {
    return 'Khớp demo: $side $quantity $symbol giá $price';
  }

  @override
  String get paperErrInsufficientMargin =>
      'Margin khả dụng không đủ cho lệnh này.';

  @override
  String get paperErrReduceOnly =>
      'Lệnh reduce-only không thể mở hoặc tăng vị thế.';

  @override
  String get paperErrMaxPosition =>
      'Vị thế này lớn hơn mức đòn bẩy cho phép. Hãy giảm đòn bẩy hoặc khối lượng.';

  @override
  String get paperErrLeverageMargin =>
      'Không thể đổi đòn bẩy với mức margin vị thế đang giữ.';

  @override
  String get paperErrMarginTypeLocked =>
      'Không thể đổi chế độ margin khi đang có vị thế hoặc lệnh mở.';

  @override
  String get paperErrPositionModeLocked =>
      'Đóng mọi vị thế Futures và hủy mọi lệnh để đổi chế độ vị thế.';

  @override
  String get futModeOneWay => 'Một chiều';

  @override
  String get futModeHedge => 'Hedge';

  @override
  String get futModeTitle => 'Chế độ vị thế';

  @override
  String get futModeOneWayHint => 'Một vị thế mỗi cặp, Long hoặc Short.';

  @override
  String get futModeHedgeHint =>
      'Đồng thời một vị thế Long và một vị thế Short mỗi cặp.';

  @override
  String get futOpen => 'Đang mở';

  @override
  String get futCloseTab => 'Đóng';

  @override
  String get futCloseLong => 'Đóng Long';

  @override
  String get futCloseShort => 'Đóng Short';

  @override
  String get paperErrInLiquidation =>
      'Tài khoản đang bị thanh lý. Vui lòng thử lại sau giây lát.';

  @override
  String get paperErrPositionMargin =>
      'Không thể đổi margin một lượng như vậy.';

  @override
  String get futBuyLong => 'Mua / Long';

  @override
  String get futSellShort => 'Bán / Short';

  @override
  String get futCross => 'Cross';

  @override
  String get futIsolated => 'Isolated';

  @override
  String futLeverage(int value) {
    return '${value}x';
  }

  @override
  String futLeverageTitle(int max) {
    return 'Đòn bẩy (tối đa ${max}x)';
  }

  @override
  String get futMarginTitle => 'Chế độ ký quỹ';

  @override
  String get futSave => 'Lưu';

  @override
  String get futKindLimit => 'Limit';

  @override
  String get futKindMarket => 'Market';

  @override
  String get futKindStopLimit => 'Stop Limit';

  @override
  String get futKindStopMarket => 'Stop Market';

  @override
  String get futKindTakeProfitLimit => 'Take Profit Limit';

  @override
  String get futKindTakeProfitMarket => 'Take Profit Market';

  @override
  String get futKindTrailingStop => 'Trailing Stop';

  @override
  String get futCallback => 'Callback %';

  @override
  String get futActivation => 'Giá kích hoạt (không bắt buộc)';

  @override
  String get futErrCallback => 'Nhập từ 0,1 đến 20.';

  @override
  String get futTifGtx => 'GTX · post-only';

  @override
  String get futTifGtd => 'GTD · hiệu lực tới một ngày';

  @override
  String get futGtdHour => '1 giờ';

  @override
  String get futGtdDay => '1 ngày';

  @override
  String get futGtdWeek => '7 ngày';

  @override
  String get futAmend => 'Sửa';

  @override
  String get calcOpen => 'Máy tính';

  @override
  String calcTitle(String symbol) {
    return 'Máy tính $symbol';
  }

  @override
  String get calcPnl => 'PnL';

  @override
  String get calcTarget => 'Giá mục tiêu';

  @override
  String get calcLiquidation => 'Giá thanh lý';

  @override
  String get calcMaxOpen => 'Mở tối đa';

  @override
  String get calcOpenPrice => 'Giá mở';

  @override
  String get calcEntry => 'Giá vào';

  @override
  String get calcExit => 'Giá thoát';

  @override
  String get calcRoe => 'ROE % (âm nếu lỗ)';

  @override
  String get calcWallet => 'Số dư ví (USDT)';

  @override
  String get calcWalletIsolated => 'Ký quỹ cô lập (USDT, không bắt buộc)';

  @override
  String get calcAddLot => 'Thêm một phần';

  @override
  String get calcRemoveLot => 'Xoá phần này';

  @override
  String get calcLotsMissing => 'Nhập ít nhất một giá và khối lượng.';

  @override
  String get calcCalculate => 'Tính';

  @override
  String get calcInitialMargin => 'Ký quỹ ban đầu';

  @override
  String get calcPnlResult => 'PnL (USDT)';

  @override
  String get calcRoeResult => 'ROE';

  @override
  String get calcTargetResult => 'Giá mục tiêu';

  @override
  String get calcLiquidationResult => 'Giá thanh lý';

  @override
  String get calcMaxQuantity => 'Số lượng tối đa';

  @override
  String get calcMaxNotional => 'Giá trị tối đa (USDT)';

  @override
  String get calcOpenPriceResult => 'Giá mở trung bình';

  @override
  String get calcTotalQuantity => 'Tổng số lượng';

  @override
  String get futAmendTitle => 'Sửa lệnh demo';

  @override
  String get futTrigger => 'Giá kích hoạt';

  @override
  String get futSize => 'Kích thước';

  @override
  String futSizeCoin(String asset) {
    return '$asset';
  }

  @override
  String get futSizeUsdt => 'USDT';

  @override
  String get futMark => 'Giá mark';

  @override
  String get futLast => 'Giá gần nhất';

  @override
  String get futReduceOnly => 'Lệnh chỉ giảm';

  @override
  String get futTpSl => 'TP/SL';

  @override
  String futAvailable(String amount) {
    return 'Khả dụng $amount USDT';
  }

  @override
  String futCost(String amount) {
    return 'Chi phí $amount USDT';
  }

  @override
  String futLiq(String price) {
    return 'Giá thanh lý ước tính $price';
  }

  @override
  String get futConfirmTitle => 'Xác nhận lệnh demo';

  @override
  String get futBlocked => 'Chưa gửi được lệnh: hãy sửa các mục được đánh dấu.';

  @override
  String futPositions(int count) {
    return 'Vị thế ($count)';
  }

  @override
  String futOrders(int count) {
    return 'Lệnh đang mở ($count)';
  }

  @override
  String get futNoPositions => 'Chưa có vị thế nào.';

  @override
  String get futNoOrders => 'Không có lệnh đang mở.';

  @override
  String get futLong => 'Long';

  @override
  String get futShort => 'Short';

  @override
  String futEntry(String price) {
    return 'Vào $price';
  }

  @override
  String futMarkPrice(String price) {
    return 'Giá mark $price';
  }

  @override
  String futLiqShort(String price) {
    return 'Thanh lý $price';
  }

  @override
  String futPnl(String amount) {
    return 'PnL $amount';
  }

  @override
  String get futClose => 'Đóng';

  @override
  String get futMarketClose => 'Đóng theo market';

  @override
  String get futCloseAll => 'Đóng tất cả';

  @override
  String futCostMax(String cost, String max) {
    return 'Chi phí $cost · Tối đa $max';
  }

  @override
  String futCostOnly(String cost) {
    return 'Chi phí $cost';
  }

  @override
  String futMaxOnly(String max) {
    return 'Tối đa $max';
  }

  @override
  String get futStepUp => 'Tăng một bước';

  @override
  String get futStepDown => 'Giảm một bước';

  @override
  String futTpSlLine(String tp, String sl) {
    return 'TP $tp · SL $sl';
  }

  @override
  String get futWarnInsufficientMargin => 'Không đủ margin';

  @override
  String get futWarnSlBeyondLiquidation => 'Cắt lỗ vượt giá thanh lý';

  @override
  String get futWarnHighLeverage => 'Đòn bẩy cao';

  @override
  String get futWarnOversizedPosition => 'Vị thế quá lớn';

  @override
  String get futWarnLowRr => 'Lợi nhuận/rủi ro thấp';

  @override
  String get futWarnHighFundingRate => 'Funding rate cao';

  @override
  String get futWarnWideStopLoss => 'Mức cắt lỗ quá rộng';

  @override
  String get futCloseAllAsk => 'Đóng mọi vị thế demo theo giá market?';

  @override
  String futMarketCloseAsk(String symbol) {
    return 'Đóng toàn bộ vị thế demo $symbol theo giá market?';
  }

  @override
  String get futCardPnl => 'PnL chưa chốt (USDT)';

  @override
  String get futCardRoi => 'ROI';

  @override
  String futCardSize(String asset) {
    return 'Số lượng ($asset)';
  }

  @override
  String get futCardMargin => 'Margin (USDT)';

  @override
  String get futCardMarginRatio => 'Tỉ lệ margin';

  @override
  String get futCardEntry => 'Giá vào';

  @override
  String get futCardMark => 'Giá mark';

  @override
  String get futCardLiq => 'Giá thanh lý';

  @override
  String futMarginOf(String amount) {
    return 'Margin $amount';
  }

  @override
  String futMarginRatio(String percent) {
    return 'Tỷ lệ margin $percent';
  }

  @override
  String get futCloseTitle => 'Đóng vị thế';

  @override
  String get futCloseLimit => 'Giá limit (để trống: Market)';

  @override
  String get futMargin => 'Margin';

  @override
  String get futMarginAdd => 'Thêm';

  @override
  String get futMarginRemove => 'Rút bớt';

  @override
  String get futAmountUsdt => 'Số lượng (USDT)';

  @override
  String get futTakeProfit => 'Chốt lời';

  @override
  String get futStopLoss => 'Cắt lỗ';

  @override
  String get futDone => 'Xong.';

  @override
  String futMarginCall(String symbol, String ratio) {
    return 'Cảnh báo margin cho $symbol: tỷ lệ margin $ratio. Hãy thêm margin hoặc giảm vị thế.';
  }

  @override
  String get futErrTpSlReduceOnly => 'TP/SL không dùng chung với reduce-only.';

  @override
  String msg61(String orderCode) {
    return 'Bạn đang có một đơn chờ thanh toán ($orderCode). Hãy hoàn tất hoặc chờ đơn hết hạn.';
  }

  @override
  String get msg62 =>
      'Không thể cấm tài khoản quản trị viên bằng quyết định kiểm duyệt.';

  @override
  String msg63(String market, String since, String state) {
    return 'Giao dịch trên $market đang tạm dừng từ $since ($state). Vui lòng thử lại khi thị trường mở lại.';
  }

  @override
  String get msg64 => 'Không được phép thay đổi trạng thái tài khoản này.';

  @override
  String get mktSpot => 'Spot';

  @override
  String get mktFutures => 'Futures';

  @override
  String mktPausedTitle(String market) {
    return 'Tạm dừng giao dịch $market';
  }

  @override
  String mktPausedBody(String since) {
    return 'Không nhận được dữ liệu sàn từ $since. Lệnh, vị thế và plan của bạn được giữ nguyên; không có khớp lệnh, thanh lý hay funding nào cho tới khi có lại dữ liệu.';
  }

  @override
  String mktMaintenanceTitle(String market) {
    return '$market đang bảo trì';
  }

  @override
  String get mktMaintenanceBody =>
      'Giao dịch tạm đóng. Lệnh, vị thế và plan của bạn được giữ nguyên.';

  @override
  String mktExpectedEnd(String time) {
    return 'Dự kiến kết thúc lúc $time.';
  }

  @override
  String mktRetryAt(String time) {
    return 'Sàn cho gọi lại vào khoảng $time.';
  }

  @override
  String mktRecoveringTitle(String market) {
    return '$market đang đồng bộ lại';
  }

  @override
  String get mktRecoveringBody =>
      'Đã có lại dữ liệu sàn. Hệ thống đang áp dụng khoảng bị mất đúng như sàn đã chạy; giao dịch mở lại khi xong.';

  @override
  String mktProgress(String done, String total) {
    return 'Đã đồng bộ $done/$total cặp';
  }

  @override
  String mktResumedTitle(String market) {
    return 'Giao dịch $market đã hoạt động lại';
  }

  @override
  String mktResumedBody(String since, String resumed) {
    return 'Khoảng từ $since đến $resumed đã được áp dụng theo giá sàn. Xem thông báo để biết lệnh của bạn thay đổi thế nào.';
  }

  @override
  String get mktReferenceOkx => 'Giá tham khảo từ OKX, chỉ để xem.';

  @override
  String get mktReferenceNone => 'Không có giá tham khảo.';

  @override
  String get mktDismiss => 'Đóng';

  @override
  String get mktReasonStreamLost => 'Luồng dữ liệu của sàn không gửi gì.';

  @override
  String get mktReasonRestUnavailable => 'Sàn không phản hồi.';

  @override
  String get mktReasonRateLimited => 'Sàn đang giới hạn số lần gọi.';

  @override
  String get mktReasonIpBanned => 'Sàn đã chặn máy chủ.';

  @override
  String get mktReasonMaintenance => 'Bảo trì.';

  @override
  String mktBlocked(String market) {
    return 'Giao dịch $market đang tạm dừng: chưa thể đặt, sửa hay hủy lệnh lúc này.';
  }

  @override
  String mktPairBlocked(String symbol) {
    return 'Mất dữ liệu $symbol: tạm dừng giao dịch cặp này.';
  }

  @override
  String mktReferencePrice(String price) {
    return 'Giá tham chiếu $price';
  }

  @override
  String mktSourceAsOf(String time) {
    return 'Nguồn: OKX (tham chiếu), lúc $time';
  }

  @override
  String get mktDiverged => 'Giá tham khảo có thể khác Binance đáng kể.';

  @override
  String get mktNoReference => 'Cặp này không có giá tham khảo.';

  @override
  String get mktBookPaused =>
      'Tạm dừng: sổ lệnh và giao dịch sẽ hiện lại khi có dữ liệu sàn.';

  @override
  String get drawingOpenChart => 'Vẽ trên chart';

  @override
  String get chartMoreTimeframes => 'Khung khác';

  @override
  String drawingChartTitle(String symbol) {
    return 'Chart $symbol';
  }

  @override
  String get drawingTools => 'Công cụ vẽ';

  @override
  String get drawingGroupLines => 'Đường';

  @override
  String get drawingGroupFibonacci => 'Fibonacci';

  @override
  String get drawingGroupShapes => 'Hình';

  @override
  String get drawingGroupPositions => 'Vị thế';

  @override
  String get drawingGroupMeasure => 'Đo';

  @override
  String get drawingGroupPatterns => 'Mô hình';

  @override
  String get drawingGroupElliott => 'Sóng Elliott';

  @override
  String get drawingGroupAnnotation => 'Chữ';

  @override
  String get drawingToolTrendLine => 'Đường xu hướng';

  @override
  String get drawingToolRay => 'Tia';

  @override
  String get drawingToolExtendedLine => 'Đường kéo dài';

  @override
  String get drawingToolHorizontalLine => 'Đường ngang';

  @override
  String get drawingToolHorizontalRay => 'Tia ngang';

  @override
  String get drawingToolVerticalLine => 'Đường dọc';

  @override
  String get drawingToolParallelChannel => 'Kênh song song';

  @override
  String get drawingToolArrow => 'Mũi tên';

  @override
  String get drawingToolFibRetracement => 'Fibonacci thoái lui';

  @override
  String get drawingToolFibExtension => 'Fibonacci mở rộng';

  @override
  String get drawingToolRectangle => 'Hình chữ nhật';

  @override
  String get drawingToolLongPosition => 'Vị thế Long';

  @override
  String get drawingToolShortPosition => 'Vị thế Short';

  @override
  String get drawingToolPriceRange => 'Đo giá';

  @override
  String get drawingToolDateRange => 'Đo thời gian';

  @override
  String get drawingToolText => 'Chữ';

  @override
  String get drawingToolXabcd => 'Mô hình XABCD';

  @override
  String get drawingToolCypher => 'Mô hình Cypher';

  @override
  String get drawingToolAbcd => 'Mô hình ABCD';

  @override
  String get drawingToolThreeDrives => 'Mô hình Ba đợt đẩy (Three drives)';

  @override
  String get drawingToolHeadAndShoulders => 'Mô hình Vai đầu vai';

  @override
  String get drawingToolTrianglePattern => 'Mô hình Tam giác';

  @override
  String get drawingToolElliottImpulse => 'Sóng đẩy Elliott (12345)';

  @override
  String get drawingToolElliottCorrection => 'Sóng điều chỉnh Elliott (ABC)';

  @override
  String get drawingToolElliottTriangle => 'Sóng tam giác Elliott (ABCDE)';

  @override
  String get drawingToolElliottDoubleCombo => 'Sóng kết hợp đôi Elliott (WXY)';

  @override
  String get drawingToolElliottTripleCombo => 'Sóng kết hợp ba Elliott (WXYXZ)';

  @override
  String drawingPlaceHint(String tool) {
    return '$tool: chạm vào vị trí từng điểm rồi nhấc ngón tay.';
  }

  @override
  String get drawingCancel => 'Hủy';

  @override
  String get drawingUndo => 'Hoàn tác';

  @override
  String get drawingRedo => 'Làm lại';

  @override
  String get drawingMore => 'Tuỳ chọn vẽ';

  @override
  String get drawingMagnet => 'Nam châm: bám vào giá mở, cao, thấp hoặc đóng';

  @override
  String get drawingStayInDrawing => 'Giữ chế độ vẽ';

  @override
  String get drawingLockAll => 'Khóa tất cả hình vẽ';

  @override
  String get drawingHideAll => 'Ẩn tất cả hình vẽ';

  @override
  String drawingShowHidden(int count) {
    return 'Hiện $count hình đang ẩn';
  }

  @override
  String get drawingRemoveAll => 'Xóa tất cả hình vẽ';

  @override
  String get drawingRemoveAllTitle => 'Xóa tất cả hình vẽ?';

  @override
  String drawingRemoveAllBody(String layout, String symbol) {
    return 'Mọi hình vẽ của \"$layout\" trên $symbol, kể cả hình đã khóa, sẽ bị xóa khỏi cả chart Spot và Futures. Không thể hoàn tác.';
  }

  @override
  String get drawingRemoveAllConfirm => 'Xóa tất cả';

  @override
  String get drawingSelected => 'Hình vẽ đang chọn';

  @override
  String get drawingColor => 'Màu';

  @override
  String get drawingWidth => 'Độ dày';

  @override
  String drawingWidthOption(int width) {
    return '$width px';
  }

  @override
  String get drawingLineStyle => 'Kiểu nét';

  @override
  String get drawingLineSolid => 'Liền';

  @override
  String get drawingLineDashed => 'Gạch';

  @override
  String get drawingLineDotted => 'Chấm';

  @override
  String get drawingSettings => 'Cài đặt';

  @override
  String get drawingLock => 'Khóa';

  @override
  String get drawingUnlock => 'Mở khóa';

  @override
  String get drawingHide => 'Ẩn';

  @override
  String get drawingRemove => 'Xóa';

  @override
  String drawingSettingsTitle(String tool) {
    return 'Cài đặt $tool';
  }

  @override
  String get drawingFill => 'Màu nền';

  @override
  String get drawingExtendLeft => 'Kéo dài sang trái';

  @override
  String get drawingExtendRight => 'Kéo dài sang phải';

  @override
  String get drawingText => 'Chữ';

  @override
  String get drawingTextPlaceholder => 'Ghi chú của bạn';

  @override
  String get drawingFontSize => 'Cỡ chữ';

  @override
  String drawingPointPrice(int n) {
    return 'Giá điểm $n';
  }

  @override
  String get drawingEntryPrice => 'Giá vào';

  @override
  String get drawingStopPrice => 'Giá stop';

  @override
  String get drawingTargetPrice => 'Giá mục tiêu';

  @override
  String get drawingInvalidPrice => 'Nhập giá lớn hơn 0.';

  @override
  String get drawingInvalidPosition =>
      'Cắt lỗ và chốt lời phải nằm đúng phía so với giá vào.';

  @override
  String get drawingSave => 'Lưu';

  @override
  String get drawingTextTitle => 'Thêm chữ';

  @override
  String get drawingAdd => 'Thêm';

  @override
  String get drawingSaveFailed =>
      'Không lưu được hình vẽ. Đã tải lại các hình vẽ của bạn.';

  @override
  String get drawingLimitReached =>
      'Bản sao này đã có số hình vẽ tối đa (200). Xóa bớt một hình để vẽ thêm.';

  @override
  String get drawingLoadFailed => 'Không tải được hình vẽ.';

  @override
  String drawingCopies(String symbol) {
    return 'Các bản sao chart của $symbol';
  }

  @override
  String drawingCopyName(int n) {
    return 'Bản sao $n';
  }

  @override
  String drawingCopyCount(int count) {
    return '$count hình vẽ';
  }

  @override
  String get drawingNewCopy => 'Bản sao mới';

  @override
  String get drawingDuplicate => 'Nhân bản bản này';

  @override
  String get drawingRename => 'Đổi tên';

  @override
  String get drawingNameLabel => 'Tên bản sao';

  @override
  String get drawingRemoveCopy => 'Xoá bản sao này';

  @override
  String drawingRemoveCopyTitle(String name) {
    return 'Xóa \"$name\"?';
  }

  @override
  String drawingRemoveCopyBody(int count) {
    return 'Bản sao và $count hình vẽ của nó sẽ bị xóa khỏi cả chart Spot và Futures. Không thể hoàn tác.';
  }

  @override
  String get drawingRemoveCopyConfirm => 'Xóa bản sao';

  @override
  String get drawingCopyLimit => 'Mỗi cặp có tối đa 10 bản sao.';

  @override
  String get drawingLayoutLimit =>
      'Cặp này đã có số bản sao tối đa (10). Xóa bớt một bản để tạo thêm.';

  @override
  String get drawingLayoutFailed => 'Không lưu được bản sao. Hãy thử lại.';

  @override
  String get newsTitle => 'Tin tức';

  @override
  String get newsSubtitle =>
      'Tin tức tiền mã hoá tổng hợp từ nhiều nguồn, được AI biên tập lại bằng tiếng Việt.';

  @override
  String get newsCoin => 'Coin';

  @override
  String get newsCoinHint => 'Mã coin, ví dụ BTC';

  @override
  String get newsClearFilters => 'Xóa bộ lọc';

  @override
  String get newsSentimentAny => 'Mọi xu hướng';

  @override
  String get newsRange24h => '24 giờ';

  @override
  String get newsRange7d => '7 ngày';

  @override
  String get newsRange30d => '30 ngày';

  @override
  String get newsEmpty => 'Chưa có tin';

  @override
  String get newsEmptyHint =>
      'Bài mới xuất hiện vài phút sau khi các nguồn đăng.';

  @override
  String get newsEmptyFiltered => 'Không có bài nào khớp bộ lọc.';

  @override
  String get newsDisclaimer =>
      'Nội dung và đánh giá xu hướng do AI tạo từ bài báo gốc, không phải khuyến nghị mua hay bán.';

  @override
  String get newsGone => 'Bài viết không còn';

  @override
  String get newsGoneHint => 'Bài có thể đã bị gỡ khỏi trang tin.';

  @override
  String get newsAll => 'Tất cả tin tức';

  @override
  String newsPublished(String date) {
    return 'Đăng lúc $date';
  }

  @override
  String newsOriginalTitle(String title) {
    return 'Tiêu đề gốc: $title';
  }

  @override
  String newsOfCoin(String coin) {
    return 'Tin về $coin';
  }

  @override
  String newsImageCredit(String source) {
    return 'Ảnh: $source';
  }

  @override
  String get newsBodyPending =>
      'Bài viết đầy đủ đang được biên tập; tạm thời đây là bản tóm tắt.';

  @override
  String get newsExcerptOnly =>
      'Bài này chưa được AI biên tập; đây là đoạn trích từ nguồn. Xem bài gốc để đọc đầy đủ.';

  @override
  String get newsSource => 'Nguồn';

  @override
  String get newsReadOriginal => 'Xem bài gốc';

  @override
  String get newsAiRewritten =>
      'Bài viết được AI biên tập lại và rút gọn từ bài gốc. Số liệu và trích dẫn lấy từ nguồn; vui lòng xem bài gốc để biết chi tiết. Đây không phải khuyến nghị mua hay bán.';

  @override
  String get accountNews => 'Tin tức';

  @override
  String msg35(String plan, String start, String end) {
    return 'Thanh toán thành công. Gói $plan của bạn có hiệu lực từ $start đến $end.';
  }

  @override
  String get msg36 =>
      'Thanh toán chưa hoàn tất. Gói đăng ký của bạn không thay đổi.';

  @override
  String msg37(String gateway) {
    return 'Đang xác nhận thanh toán với $gateway. Vui lòng chờ...';
  }

  @override
  String get billingTitle => 'Gói dịch vụ';

  @override
  String get billingSubtitle =>
      'Chọn gói phù hợp. Gói chỉ thay đổi sau khi cổng thanh toán xác nhận đã nhận tiền.';

  @override
  String get billingCurrentTitle => 'Gói của bạn';

  @override
  String get billingCurrentFree => 'Bạn đang dùng gói Free.';

  @override
  String billingCurrentPaid(String plan, String end) {
    return '$plan, hiệu lực đến $end';
  }

  @override
  String billingCurrentBonus(String days) {
    return 'Bao gồm $days ngày cộng thêm từ gói trước';
  }

  @override
  String get billingPeriodLabel => 'Chu kỳ';

  @override
  String get billingMonthly => 'Theo tháng';

  @override
  String get billingYearly => 'Theo năm';

  @override
  String billingPerDays(String days) {
    return '/ $days ngày';
  }

  @override
  String get billingFreePrice => 'Miễn phí';

  @override
  String get billingChoose => 'Chọn gói';

  @override
  String get billingRenew => 'Gia hạn';

  @override
  String get billingUpgrade => 'Nâng cấp';

  @override
  String get billingCurrentBadge => 'Gói hiện tại';

  @override
  String get billingLowerTier => 'Thấp hơn gói hiện tại';

  @override
  String get billingNotForSale => 'Không mở bán';

  @override
  String get billingUnlimited => 'Không giới hạn';

  @override
  String get billingLimitPlans => 'Plan giao dịch đang chạy';

  @override
  String get billingLimitWatchlist => 'Cặp trong watchlist';

  @override
  String get billingLimitAlerts => 'Cảnh báo đang bật';

  @override
  String get billingAiQuota => 'Câu hỏi AI mỗi ngày';

  @override
  String get billingFeatureFuturesAnalysis => 'Phân tích Futures';

  @override
  String get billingFeatureScoreComponents => 'Chi tiết điểm setup';

  @override
  String get billingFeatureIndicatorAlert => 'Cảnh báo theo chỉ báo';

  @override
  String get billingFeatureExternalAlertChannels =>
      'Cảnh báo qua email và push';

  @override
  String get billingFeatureAdvancedPerformance => 'Hiệu suất nâng cao';

  @override
  String get billingFeatureAiPerformanceContext => 'AI đọc hiệu suất của bạn';

  @override
  String get billingFeatureVideoPost => 'Đăng bài có video';

  @override
  String get billingIncluded => 'Có';

  @override
  String get billingNotIncluded => 'Không có';

  @override
  String get billingNoPackages => 'Hiện chưa có gói nào đang bán.';

  @override
  String billingQuoteTitle(String plan) {
    return 'Xác nhận gói $plan';
  }

  @override
  String get billingTypeNew => 'Đăng ký mới';

  @override
  String get billingTypeRenew => 'Gia hạn';

  @override
  String get billingTypeUpgrade => 'Nâng cấp';

  @override
  String get billingPeriod => 'Thời hạn gói';

  @override
  String billingPeriodValue(String start, String end) {
    return '$start → $end';
  }

  @override
  String billingPeriodDays(String days) {
    return '$days ngày';
  }

  @override
  String get billingCarriedValue => 'Giá trị chuyển từ gói hiện tại';

  @override
  String get billingBonusDays => 'Ngày tặng thêm';

  @override
  String billingBonusValue(String days) {
    return '+$days ngày';
  }

  @override
  String get billingPayWith => 'Thanh toán qua';

  @override
  String get billingGatewaySepay => 'Chuyển khoản / QR ngân hàng';

  @override
  String get billingGatewayMomo => 'Ví MoMo';

  @override
  String get billingGatewayVnpay => 'VNPAY';

  @override
  String get billingNoGateway =>
      'Thanh toán đang tạm dừng. Vui lòng thử lại sau.';

  @override
  String get billingQuoteNote =>
      'Bạn sẽ được chuyển tới trang thanh toán bảo mật để hoàn tất. Hãy ở lại trang đó cho tới khi được đưa trở lại.';

  @override
  String billingPay(String amount) {
    return 'Thanh toán $amount';
  }

  @override
  String get billingRedirecting => 'Đang mở trang thanh toán…';

  @override
  String get billingCancel => 'Hủy';

  @override
  String get billingErrorDowngrade =>
      'Không thể mua gói thấp hơn khi gói hiện tại còn hiệu lực.';

  @override
  String get billingErrorNotOnSale => 'Gói này đã ngừng bán.';

  @override
  String get billingErrorGatewayOff =>
      'Phương thức này đang tắt. Hãy chọn phương thức khác.';

  @override
  String get billingErrorGatewayDown =>
      'Không kết nối được cổng thanh toán. Vui lòng thử lại sau.';

  @override
  String get billingOpenPending => 'Mở đơn đó';

  @override
  String get billingPaymentTitle => 'Thanh toán';

  @override
  String get billingClosePayment => 'Đóng trang thanh toán';

  @override
  String get billingPageFailed => 'Không tải được trang thanh toán.';

  @override
  String get billingLeaveTitle => 'Rời trang thanh toán?';

  @override
  String get billingLeaveBody =>
      'Nếu bạn đã thanh toán, gói sẽ đổi ngay khi cổng thanh toán xác nhận.';

  @override
  String get billingLeaveStay => 'Tiếp tục thanh toán';

  @override
  String get billingLeaveCheck => 'Kiểm tra kết quả';

  @override
  String get billingLeaveCancel => 'Hủy thanh toán';

  @override
  String get billingResultTitle => 'Kết quả thanh toán';

  @override
  String billingResultOrder(String code) {
    return 'Đơn $code';
  }

  @override
  String get billingResultMissing => 'Trang này cần mã đơn hàng.';

  @override
  String get billingResultPendingTitle => 'Đang chờ xác nhận thanh toán';

  @override
  String get billingResultPendingNote =>
      'Trang sẽ tự cập nhật. Đừng thanh toán lại cho cùng một đơn.';

  @override
  String get billingResultSlowTitle => 'Xác nhận đang lâu hơn bình thường';

  @override
  String get billingResultSlowBody =>
      'Nếu bạn đã thanh toán, gói sẽ được kích hoạt ngay khi cổng xác nhận. Hãy xem lại lịch sử thanh toán sau.';

  @override
  String get billingResultCancelledTitle => 'Bạn đã hủy thanh toán';

  @override
  String get billingResultPaidTitle => 'Thanh toán thành công';

  @override
  String billingResultRenewBody(String plan) {
    return 'Đã thanh toán gia hạn gói $plan. Kỳ mới bắt đầu khi kỳ hiện tại kết thúc.';
  }

  @override
  String get billingResultFailedTitle => 'Thanh toán thất bại';

  @override
  String get billingResultExpiredTitle => 'Đơn đã hết hạn';

  @override
  String get billingResultExpiredBody =>
      'Đơn không được thanh toán kịp thời hạn. Hãy tạo đơn mới để tiếp tục.';

  @override
  String get billingCheckAgain => 'Kiểm tra lại';

  @override
  String get billingBackToPlans => 'Về trang gói';

  @override
  String get billingViewHistory => 'Lịch sử thanh toán';

  @override
  String get billingHistoryTitle => 'Lịch sử thanh toán';

  @override
  String get billingHistorySubtitle =>
      'Các đơn đã thanh toán và thất bại, mới nhất trước.';

  @override
  String get billingHistoryEmpty => 'Chưa có thanh toán nào.';

  @override
  String billingCreatedAt(String time) {
    return 'Tạo lúc $time';
  }

  @override
  String billingPaidAt(String time) {
    return 'Thanh toán lúc $time';
  }

  @override
  String get billingStatusPending => 'Đang chờ';

  @override
  String get billingStatusPaid => 'Đã thanh toán';

  @override
  String get billingStatusFailed => 'Thất bại';

  @override
  String get billingStatusExpired => 'Hết hạn';

  @override
  String get accountSubscriptionFree => 'Gói Free';

  @override
  String accountSubscriptionUntil(String plan, String date) {
    return '$plan · đến $date';
  }

  @override
  String get guestSignInTitle => 'Đăng nhập để tiếp tục';

  @override
  String get guestSignInBody =>
      'Ai cũng có thể đọc. Plan, cảnh báo, sàn demo, nhật ký, phân tích AI và tham gia cộng đồng cần một tài khoản miễn phí.';

  @override
  String get guestSignIn => 'Đăng nhập';

  @override
  String get guestCreateAccount => 'Tạo tài khoản miễn phí';

  @override
  String get guestBanner => 'Đang xem với tư cách khách';

  @override
  String get guestBrowse => 'Xem mà không cần tài khoản';

  @override
  String get communityNavTopics => 'Chủ đề';

  @override
  String get communityNavArticles => 'Bài viết';

  @override
  String get communityNavRules => 'Quy tắc cộng đồng';

  @override
  String get communityTopicsSubtitle =>
      'Các coin được cộng đồng bàn luận trong tuần.';

  @override
  String get communityTopicsEmpty => 'Tuần này chưa có coin nào được gắn.';

  @override
  String communityTopicsOpen(String coin) {
    return 'Mở bảng tin $coin';
  }

  @override
  String get communityDiscussionDay => 'Bài trong 24h';

  @override
  String get communityDiscussionWeek => 'Bài trong 7 ngày';

  @override
  String get communityDiscussionLast => 'Bài mới nhất';

  @override
  String get communityArticlesSubtitle =>
      'Nội dung giáo dục, cập nhật nền tảng và thông báo từ đội ngũ CryptoPilot.';

  @override
  String get communityArticlesEmpty => 'Chưa có bài viết nào.';

  @override
  String get communityArticlesAll => 'Tất cả';

  @override
  String get communityCategoryAnnouncement => 'Thông báo';

  @override
  String get communityCategoryPlatformUpdate => 'Cập nhật nền tảng';

  @override
  String get communityCategoryEducation => 'Giáo dục';

  @override
  String get communitySignInTitle => 'Đăng nhập để tham gia thảo luận';

  @override
  String get communitySignInBody =>
      'Ai cũng có thể đọc. Đăng bài, bình luận, thích, lưu và báo cáo cần một tài khoản miễn phí.';

  @override
  String get communityRulesTitle => 'Quy tắc cộng đồng';

  @override
  String get communityRulesUpdated => 'Cập nhật tháng 11/2026';

  @override
  String get communityRulesIntro =>
      'Cộng đồng CryptoPilot là nơi chia sẻ phân tích, plan giao dịch và câu hỏi, cũng như học hỏi lẫn nhau. Mọi người đều được chào đón, miễn là cuộc thảo luận tôn trọng, trung thực và không có spam. Các quy tắc dưới đây cho biết điều gì phù hợp và điều gì không; khi đăng bài, bình luận hoặc bình chọn, bạn đồng ý tuân thủ chúng.';

  @override
  String get communityRulesEnforcement =>
      'Bài viết và bình luận vi phạm các quy tắc này sẽ bị người kiểm duyệt ẩn hoặc gỡ. Tùy mức độ nghiêm trọng và việc tái phạm, thành viên có thể bị cảnh cáo trước, sau đó mất quyền đăng bài và bình luận, và cuối cùng bị cấm khỏi CryptoPilot.';

  @override
  String get communityRulesNotAdviceTitle => 'Không phải lời khuyên đầu tư';

  @override
  String get communityRulesNotAdviceBody =>
      'Mọi nội dung đăng ở đây là ý kiến của tác giả. CryptoPilot chỉ giao dịch mô phỏng, và không có gì trong cộng đồng là khuyến nghị mua hay bán. Đừng giới thiệu một bài viết như tín hiệu chắc chắn đúng, và luôn tự quản lý rủi ro của bạn.';

  @override
  String get communityRulesIpTitle => 'Sở hữu trí tuệ';

  @override
  String get communityRulesIpBody =>
      'Chỉ đăng hình ảnh, logo, tên và văn bản mà bạn có quyền sử dụng. Nội dung xâm phạm quyền của người khác sẽ bị gỡ mà không báo trước, và bài viết không được ngụ ý rằng CryptoPilot hay một công ty khác bảo trợ cho nó.';

  @override
  String get communityRulesRespectTitle => 'Tôn trọng, không xúc phạm';

  @override
  String get communityRulesRespectBody =>
      'Thành viên đến từ nhiều hoàn cảnh khác nhau và thường sẽ bất đồng. Hãy phản biện ý tưởng, đừng bao giờ công kích con người. Những điều sau không được phép:';

  @override
  String get communityRulesThreatsTitle => 'Đe dọa và bạo lực';

  @override
  String get communityRulesThreatsBody =>
      'Đe dọa, mong muốn hoặc kích động gây hại cho bất kỳ ai, hoặc treo thưởng cho việc đó.';

  @override
  String get communityRulesInsultsTitle => 'Lăng mạ';

  @override
  String get communityRulesInsultsBody =>
      'Lời lẽ hoặc hình ảnh xúc phạm nhắm vào một thành viên hay một nhóm, vì bất kỳ lý do gì.';

  @override
  String get communityRulesHarassmentTitle => 'Quấy rối';

  @override
  String get communityRulesHarassmentBody =>
      'Nhắm vào ai đó vì giới tính, chủng tộc, tuổi tác, tôn giáo, nguồn gốc, khuyết tật, niềm tin hay bất cứ điều gì khác, kể cả nội dung hoặc lời tán tỉnh tình dục không mong muốn.';

  @override
  String get communityRulesVulgarTitle => 'Nội dung thô tục';

  @override
  String get communityRulesVulgarBody =>
      'Ngôn từ hoặc hình ảnh tục tĩu, kể cả khi chúng lọt qua bộ lọc tự động.';

  @override
  String get communityRulesPromotionTitle => 'Quảng cáo và link giới thiệu';

  @override
  String get communityRulesPromotionBody =>
      'Giải thích về một dự án, sản phẩm hay công nghệ thì luôn được hoan nghênh. Quảng cáo giảm giá, chương trình bán hàng, airdrop, mã giới thiệu hay nhóm trả phí thì không, và các bài như vậy có thể bị gỡ.';

  @override
  String get communityRulesSpamTitle => 'Spam';

  @override
  String get communityRulesSpamBody =>
      'Không đăng đi đăng lại cùng một nội dung hoặc nội dung gần giống nhau, ở một chỗ hay nhiều chỗ. Bài lặp lại khiến bảng tin khó đọc hơn với mọi người.';

  @override
  String get communityRulesScamsTitle => 'Lừa đảo và gian lận';

  @override
  String get communityRulesScamsBody =>
      'Giveaway giả, yêu cầu private key hay seed phrase, mạo danh và mọi hành vi khác nhằm lừa thành viên sẽ bị gỡ ngay, và tác giả có thể bị cấm.';

  @override
  String get communityRulesManipulationTitle =>
      'Thao túng thị trường và thông tin sai lệch';

  @override
  String get communityRulesManipulationBody =>
      'Nhiều thành viên tìm ý tưởng giao dịch ở đây, vì vậy hãy giữ thông tin chính xác. Không tung tin đồn, không phối hợp bơm hay xả giá, không tung hô hay dìm một coin để tác động giá, và không dùng nhiều tài khoản để khiến một ý kiến trông được nhiều người ủng hộ hơn.';

  @override
  String get communityRulesIllegalTitle => 'Hoạt động bất hợp pháp';

  @override
  String get communityRulesIllegalBody =>
      'Không chào bán, mua hay bán hàng hóa hoặc dịch vụ bất hợp pháp, và không mô tả hay khuyến khích hành vi trái pháp luật.';

  @override
  String get communityRulesBotsTitle => 'Bot và tự động hóa';

  @override
  String get communityRulesBotsBody =>
      'Không được đăng bài, bình luận hay bình chọn bằng công cụ tự động, hoặc gửi dồn dập yêu cầu tới hệ thống.';

  @override
  String get communityRulesSourcesTitle => 'Đạo văn và nguồn';

  @override
  String get communityRulesSourcesBody =>
      'Chia sẻ biểu đồ hay bài viết của người khác là được, miễn là bạn ghi rõ nguồn. Không sao chép tác phẩm của tác giả khác rồi nhận là của mình.';

  @override
  String get communityRulesPersonalTitle => 'Thông tin cá nhân';

  @override
  String get communityRulesPersonalBody =>
      'Hãy bảo vệ bản thân và người khác: không bao giờ đăng địa chỉ email, số điện thoại, địa chỉ ví, API key hay các thông tin riêng tư khác. Bài viết để lộ những thông tin này sẽ bị ẩn khỏi công khai.';

  @override
  String get communityRulesReportTitle => 'Báo cáo bài viết hoặc bình luận';

  @override
  String get communityRulesReportBody =>
      'Nếu nội dung nào vi phạm các quy tắc này, hãy mở menu “…” của nó và chọn Báo cáo, kèm lý do phù hợp nhất: spam, lừa đảo, lăng mạ, thông tin sai lệch hoặc lý do khác. Báo cáo được gửi tới người kiểm duyệt và không bao giờ hiển thị cho tác giả.';

  @override
  String get communityRulesNextTitle => 'Điều gì xảy ra tiếp theo';

  @override
  String get communityRulesRelated => 'Liên quan';

  @override
  String get communityRulesRelatedArticles =>
      'Thông báo và hướng dẫn từ đội ngũ';

  @override
  String get communityRulesRelatedTopics => 'Các coin cộng đồng đang bàn luận';

  @override
  String get communityRulesRelatedAcademy =>
      'Crypto Academy: học kiến thức cơ bản';

  @override
  String get communityRulesRelatedGlossary =>
      'Thuật ngữ crypto: những từ bạn sẽ gặp';

  @override
  String get guestTrackProgress => 'Đăng nhập để lưu tiến độ học';

  @override
  String get guestAcademy => 'Academy';

  @override
  String get paperResetTitle => 'Đặt lại ví demo';

  @override
  String get paperResetIntro =>
      'Cả ví Spot và ví Futures sẽ trở về số vốn ban đầu khi mở tài khoản demo, tính là một lần đặt lại. Lệnh, giao dịch, vị thế và nhật ký vẫn được giữ trong lịch sử.';

  @override
  String get paperResetBlocked =>
      'Hãy hủy các lệnh đang chờ của cả hai ví và đóng hết vị thế Futures trước.';

  @override
  String paperResetLeft(int remaining, int allowed) {
    return 'Còn $remaining/$allowed lần đặt lại trong kỳ gói này.';
  }

  @override
  String get paperResetFree =>
      'Đặt lại ví demo có trong gói PRO (5 lần mỗi kỳ) và PREMIUM (10 lần).';

  @override
  String get paperResetSeePlans => 'Xem các gói';

  @override
  String get paperResetSubmit => 'Đặt lại cả hai ví';

  @override
  String get paperResetDone => 'Cả hai ví đã trở về số vốn ban đầu.';

  @override
  String paperResetOpenOrders(String wallet) {
    return '$wallet còn lệnh đang chờ. Hãy hủy chúng trước; chưa ví nào bị đặt lại.';
  }

  @override
  String get paperResetOpenPositions =>
      'Bạn còn vị thế Futures đang mở. Hãy đóng chúng trước.';

  @override
  String get paperResetLimit =>
      'Bạn đã dùng hết số lần đặt lại của kỳ gói này.';

  @override
  String get paperResetNoPeriod =>
      'Gói của bạn được cấp mà không qua thanh toán nên không có kỳ gói để tính số lần đặt lại.';

  @override
  String get paperResetSpotWallet => 'Ví Spot';

  @override
  String get paperResetFuturesWallet => 'Ví Futures';

  @override
  String get pnlPageTitle => 'Phân tích lãi/lỗ';

  @override
  String get pnlPageSubtitle =>
      'Giá trị tài khoản demo và PnL, định giá theo giá gần nhất. Mọi số liệu đều lấy từ máy chủ.';

  @override
  String get pnlPageOpen => 'Phân tích lãi/lỗ';

  @override
  String get pnlPageTotal => 'Giá trị tài khoản';

  @override
  String pnlPageWallets(String spot, String futures) {
    return 'Spot $spot · Futures $futures';
  }

  @override
  String get pnlPageToday => 'Lãi/lỗ hôm nay';

  @override
  String get pnlPageTodayUnknown => 'Có số liệu khi hôm nay có ảnh chụp số dư.';

  @override
  String get pnlPageSpotUnrealized => 'Lãi/lỗ Spot chưa chốt';

  @override
  String get pnlPagePeriod => 'Khoảng thời gian';

  @override
  String pnlPageDays(int days) {
    return '${days}N';
  }

  @override
  String get pnlPageChartTitle => 'Giá trị tài khoản đầu mỗi ngày';

  @override
  String pnlPageChartLabel(int days) {
    return 'Giá trị tài khoản trong $days ngày qua, tính bằng USDT';
  }

  @override
  String get pnlPageNoHistory =>
      'Biểu đồ bắt đầu khi có ảnh chụp số dư của hai ngày.';

  @override
  String get pnlPageAnalysisTitle => 'Phân tích';

  @override
  String get pnlPageWallet => 'Ví';

  @override
  String get pnlPageAll => 'Tất cả';

  @override
  String get pnlPageSpot => 'Spot';

  @override
  String get pnlPageFutures => 'Futures';

  @override
  String pnlPageCumulative(int days) {
    return 'Lãi/lỗ $days ngày qua';
  }

  @override
  String get pnlPageDrawdown => 'Sụt giảm lớn nhất';

  @override
  String get pnlPageWinRate => 'Tỷ lệ thắng';

  @override
  String pnlPageRecord(int closed, int wins, int losses) {
    return '$closed lệnh đã đóng: $wins thắng, $losses thua';
  }

  @override
  String get pnlPageProfitFactor => 'Hệ số lợi nhuận';

  @override
  String pnlPageAverages(String win, String loss) {
    return 'Lãi TB $win · lỗ TB $loss';
  }

  @override
  String pnlPageAnalysisChartLabel(int days) {
    return 'Lãi/lỗ từng ngày trong $days ngày qua dạng cột, và tổng lũy kế dạng đường, tính bằng USDT';
  }

  @override
  String get pnlPageNoDays =>
      'Chưa có ngày nào trong khoảng này có dữ liệu chốt.';

  @override
  String get pnlPageAnalysisNote =>
      'Ngày tính theo UTC. Chuyển tiền giữa các ví không tính là lãi/lỗ. Một giao dịch là một vị thế Futures đã đóng hoặc một lệnh bán Spot, tính theo kết quả ròng.';

  @override
  String get pnlPageAnalysisIncomplete =>
      'Một số coin chưa có giá nên hôm nay chưa được tính.';

  @override
  String pnlPageFuturesTitle(int days) {
    return 'Futures, $days ngày gần nhất';
  }

  @override
  String get pnlPageFuturesUnrealized => 'PnL chưa chốt';

  @override
  String get pnlPageFuturesRealized => 'PnL đã chốt';

  @override
  String get pnlPageFuturesFundingFees => 'Funding và phí';

  @override
  String pnlPageFuturesSplit(String funding, String fees) {
    return 'Funding $funding · phí $fees USDT';
  }

  @override
  String get pnlPageFuturesNet => 'Ròng của các biến động số dư';

  @override
  String get pnlPageClosedPositions => 'Vị thế đã đóng';
}
