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
  String get productTagline => 'Hệ thống hỗ trợ giao dịch tiền mã hóa';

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
      'Không kết nối được máy chủ. Hãy kiểm tra kết nối rồi thử lại.';

  @override
  String get errorTimeout => 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.';

  @override
  String get errorUnknownReference => '—';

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
  String get authLoginSubtitle => 'Chào mừng trở lại. Đăng nhập để tiếp tục.';

  @override
  String get authLoginSubmit => 'Đăng nhập';

  @override
  String get authNoAccount => 'Mới dùng CryptoPilot?';

  @override
  String get authCreateAccountLink => 'Tạo tài khoản miễn phí';

  @override
  String get authCreateAccountHint =>
      'Tài khoản được tạo trên website CryptoPilot.';

  @override
  String get authResendVerification => 'Gửi lại email xác minh';

  @override
  String get authResendSent =>
      'Nếu địa chỉ đã đăng ký và chưa xác minh, liên kết mới đang được gửi.';

  @override
  String authResendIn(int seconds) {
    return 'Gửi lại sau $seconds giây';
  }

  @override
  String get authRulesTitle => 'Yêu cầu mật khẩu';

  @override
  String get authRuleLength => '8–64 ký tự';

  @override
  String get authRuleLowercase => 'Một chữ thường';

  @override
  String get authRuleUppercase => 'Một chữ hoa';

  @override
  String get authRuleDigit => 'Một chữ số';

  @override
  String get authPasswordsDiffer => 'Mật khẩu không khớp.';

  @override
  String get authForgotTitle => 'Quên mật khẩu';

  @override
  String get authForgotSubtitle =>
      'Nhập email tài khoản, chúng tôi sẽ gửi liên kết đặt lại mật khẩu.';

  @override
  String get authForgotSubmit => 'Gửi liên kết đặt lại';

  @override
  String get authForgotSentTitle => 'Kiểm tra email';

  @override
  String get authForgotSentBody =>
      'Mở liên kết trong email để đặt mật khẩu mới. Liên kết có hiệu lực 30 phút.';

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
  String get adminOpenConsole => 'Mở trang quản trị web';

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
      'Tab này đang được xây dựng. Tạm thời hãy dùng website CryptoPilot.';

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
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get accountLanguage => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo hệ thống';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageVietnamese => 'Tiếng Việt';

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
      'Đăng xuất CryptoPilot trên thiết bị này?';

  @override
  String get marketLive => 'Trực tiếp';

  @override
  String get marketDelayed => 'Trễ';

  @override
  String get marketWatchlist => 'Watchlist';

  @override
  String get marketSpot => 'Spot';

  @override
  String get marketFutures => 'Futures';

  @override
  String get marketCoins => 'Coin';

  @override
  String get coinsHeadCoin => 'Coin / Vốn hóa';

  @override
  String get coinsHead7d => '7 ngày';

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
    return 'Vốn hóa $cap';
  }

  @override
  String coins7d(String change) {
    return '7 ngày $change';
  }

  @override
  String coinsChart(String symbol) {
    return '$symbol trong 7 ngày qua';
  }

  @override
  String get coinsSource =>
      'Giá: ticker trực tiếp · Vốn hóa và nguồn cung: CoinPaprika';

  @override
  String get marketSearch => 'Tìm cặp hoặc coin';

  @override
  String get overviewMarketCap => 'Vốn hóa';

  @override
  String get overviewVolume => 'Khối lượng 24h';

  @override
  String get overviewDominance => 'BTC Dominance';

  @override
  String get overviewFearGreed => 'Fear & Greed';

  @override
  String get overviewAltcoinSeason => 'Altcoin Season';

  @override
  String get overviewOpenInterest => 'Open Interest';

  @override
  String get overviewSeasonBitcoin => 'Bitcoin';

  @override
  String get overviewSeasonAltcoin => 'Altcoin';

  @override
  String overviewSeasonHint(int count, int days) {
    return '$count altcoin niêm yết so với Bitcoin trong $days ngày; từ 75 trở lên là mùa altcoin';
  }

  @override
  String get overviewOpenInterestHint => 'Tổng các cặp Futures niêm yết';

  @override
  String get overviewSourcePaprika => 'Vốn hóa và khối lượng: CoinPaprika';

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
  String get marketSortChange => 'Thay đổi 24h';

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
  String get analysisInsufficient => 'Chưa đủ dữ liệu';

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
  String get componentLevel => 'Mức giá';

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
    return 'Tin $coin mới nhất';
  }

  @override
  String analysisNewsEmpty(String coin) {
    return 'Không có tin $coin trong 7 ngày qua.';
  }

  @override
  String get analysisCreatePlan => 'Tạo plan';

  @override
  String get analysisCreatePlanHint => 'Tạo plan giao dịch trên web';

  @override
  String get analysisScoredSide => 'Phía được chấm';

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
      'Phía chỉ mô tả điểm số, không phải khuyến nghị giao dịch.';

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
      other: '$days ngày qua',
      one: '1 ngày qua',
    );
    return '$symbol $metric, $_temp0';
  }

  @override
  String metricsPartial(String from) {
    return 'Dữ liệu chỉ được lưu từ $from, ngắn hơn khoảng đã chọn.';
  }

  @override
  String get metricsEmpty => 'Chưa có dữ liệu cho khoảng này.';

  @override
  String metricsUpdated(String time) {
    return 'Mỗi 5 phút · mới nhất $time';
  }

  @override
  String get alertShort => 'Cảnh báo';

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
    return 'Bạn đã dùng hết $quota câu hỏi hôm nay. Hạn mức đặt lại lúc 00:00.';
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
  String get aiTopicMine => 'Plan & hiệu suất của tôi';

  @override
  String get aiTopicGeneral => 'Câu hỏi chung';

  @override
  String get aiTopicMarketHint =>
      'Trợ lý đọc giá hiện tại, chỉ báo và điểm setup của coin bạn chọn.';

  @override
  String get aiTopicMineHint =>
      'Trợ lý đọc plan của bạn (kèm trạng thái coin của plan) và thống kê giao dịch của bạn.';

  @override
  String get aiTopicGeneralHint =>
      'Câu hỏi chung — trợ lý không đọc dữ liệu thị trường.';

  @override
  String get aiChooseMode => 'Chúng ta xem gì nhé?';

  @override
  String get aiNoConversations => 'Chưa có cuộc trò chuyện nào.';

  @override
  String get aiNoConversationsHint =>
      'Bắt đầu một cuộc trò chuyện và đặt câu hỏi đầu tiên.';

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
  String get aiThinking => 'Trợ lý đang viết…';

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
  String get aiUpgradeTitle => 'Trợ lý AI có trên gói PRO và PREMIUM';

  @override
  String get aiUpgradeBody =>
      'Bạn vẫn đọc được các cuộc trò chuyện. Nâng cấp để hỏi câu mới.';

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
  String get aiNoPlan => 'Không có plan';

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
  String get aiPerformanceLocked => 'Hiệu suất giao dịch: chỉ PREMIUM';

  @override
  String get aiPairNeedsChoice => 'Chọn một coin để trợ lý phân tích.';

  @override
  String get aiMineNeedsChoice =>
      'Chọn một plan hoặc đánh dấu hiệu suất để hỏi.';

  @override
  String get aiPrivacy =>
      'Email, tên và vốn của bạn không bao giờ được gửi đi.';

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
      'Bài viết của những thành viên bạn theo dõi sẽ hiện ở đây.';

  @override
  String get communityCoinAll => 'Tất cả coin';

  @override
  String get communityCoinPick => 'Coin';

  @override
  String get communityMarketAll => 'Tất cả thị trường';

  @override
  String get communitySearch => 'Tìm trong tiêu đề và nội dung';

  @override
  String get communitySearchShort => 'Nhập ít nhất 2 ký tự để tìm.';

  @override
  String get communityClearFilters => 'Xóa bộ lọc';

  @override
  String get communityEmpty => 'Chưa có bài viết';

  @override
  String get communityEmptyFiltered => 'Không có bài viết khớp bộ lọc.';

  @override
  String get communityEmptySaved => 'Bài viết bạn lưu sẽ hiện ở đây.';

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
  String get communityBullish => 'Bullish';

  @override
  String get communityBearish => 'Bearish';

  @override
  String get communityVoteBullish => 'Bình chọn bullish';

  @override
  String get communityVoteBearish => 'Bình chọn bearish';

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
  String get communityReplyPlaceholder => 'Viết trả lời';

  @override
  String get communitySend => 'Bình luận';

  @override
  String get communitySendReply => 'Trả lời';

  @override
  String get communityReply => 'Trả lời';

  @override
  String communityReplyingTo(String name) {
    return 'Đang trả lời $name';
  }

  @override
  String get communityCancelReply => 'Hủy trả lời';

  @override
  String get communityCommentDeleted => 'Bình luận đã bị xóa';

  @override
  String get communityCommentDeleteTitle => 'Xóa bình luận này?';

  @override
  String get communityCommentDeleteBody =>
      'Nếu đã có trả lời, bình luận vẫn ở lại trong chuỗi với dòng \"Bình luận đã bị xóa\".';

  @override
  String get communityEditComment => 'Sửa bình luận';

  @override
  String get communitySaveChanges => 'Lưu thay đổi';

  @override
  String get communityCommentTooLong => 'Bình luận tối đa 2.000 ký tự.';

  @override
  String get communityNoComments => 'Chưa có bình luận. Hãy mở đầu thảo luận.';

  @override
  String get communityReportPost => 'Báo cáo bài viết';

  @override
  String get communityReportComment => 'Báo cáo bình luận';

  @override
  String get communityReportReason => 'Lý do';

  @override
  String get communityReasonSpam => 'Spam';

  @override
  String get communityReasonScam => 'Lừa đảo';

  @override
  String get communityReasonAbuse => 'Lăng mạ hoặc quấy rối';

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
  String get communityAlreadyReportedPost => 'Bạn đã báo cáo bài viết này.';

  @override
  String get communityAlreadyReportedComment => 'Bạn đã báo cáo bình luận này.';

  @override
  String get communityLoadMore => 'Xem thêm';

  @override
  String get composerNew => 'Bài viết mới';

  @override
  String get composerEdit => 'Sửa bài viết';

  @override
  String get composerPublish => 'Đăng';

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
  String get composerRemove => 'Gỡ';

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
    return 'Đã chặn $name. Bạn không còn thấy bài viết và bình luận của họ.';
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
    return '$score Điểm ảnh hưởng';
  }

  @override
  String memberDepth(String score) {
    return '$score Độ sâu phân tích';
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
  String get memberEmptyPosts => 'Chưa có bài viết.';

  @override
  String get memberEmptyComments => 'Chưa có bình luận.';

  @override
  String get memberEmptyReactions => 'Chưa có tương tác.';

  @override
  String memberCommentedOn(String title) {
    return 'Đã bình luận về $title';
  }

  @override
  String get memberBlockedList => 'Thành viên đã chặn';

  @override
  String get memberNoPeople => 'Chưa có ai.';

  @override
  String get memberMore => 'Thêm thao tác';

  @override
  String get memberMention => 'Nhắc đến thành viên';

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
  String get aiStyleNotSet => 'Đặt phong cách giao dịch';

  @override
  String get aiStyleHint => 'Trợ lý giải thích theo cách bạn giao dịch.';

  @override
  String get aiStyleScalping => 'Scalping';

  @override
  String get aiStyleDay => 'Day trading';

  @override
  String get aiStyleSwing => 'Swing';

  @override
  String get aiStylePosition => 'Position';

  @override
  String get aiRiskConservative => 'Thận trọng';

  @override
  String get aiRiskBalanced => 'Cân bằng';

  @override
  String get aiRiskAggressive => 'Mạo hiểm';

  @override
  String get aiPlaceholderGeneral => 'Hỏi bất cứ điều gì về giao dịch…';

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
  String get aiDisclaimer => 'Chỉ để tham khảo, không phải lời khuyên đầu tư.';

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
  String get planCreateOnWeb => 'Tạo plan trên web';

  @override
  String get planDrafts => 'Bản nháp';

  @override
  String get planEmpty => 'Chưa có gì ở đây.';

  @override
  String get planEmptyHint => 'Plan được tạo trên web; lưu xong sẽ hiện ở đây.';

  @override
  String get planHistoryExecuted => 'Đã khớp';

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
  String get planEntry => 'Vào lệnh';

  @override
  String get planStopLoss => 'SL';

  @override
  String get planTakeProfit => 'TP';

  @override
  String get planDetailTitle => 'Plan giao dịch';

  @override
  String get planEditOnWeb => 'Sửa trên web';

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
  String get planUnrealized => 'Lãi/lỗ chưa chốt';

  @override
  String get planUnrealizedHint =>
      'Theo giá hiện tại; chưa tính phí và funding.';

  @override
  String get planNetPnl => 'Lãi/lỗ ròng';

  @override
  String get planProvisional => 'tạm tính';

  @override
  String get planEntryFill => 'Giá khớp vào';

  @override
  String get planQuantity => 'Khối lượng';

  @override
  String get planCurrentPrice => 'Giá hiện tại';

  @override
  String get planLiquidation => 'Thanh lý';

  @override
  String get planBreakeven => 'Hòa vốn';

  @override
  String get planExit => 'Thoát';

  @override
  String get planExitTime => 'Thời điểm thoát';

  @override
  String get planRealized => 'Lãi/lỗ đã chốt';

  @override
  String get planFees => 'Phí';

  @override
  String get planFunding => 'Funding';

  @override
  String get planEntryTime => 'Thời điểm vào';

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
  String get planEntryType => 'Kiểu vào lệnh';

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
  String get planGridMargin => 'Ký quỹ (USDT)';

  @override
  String planLadderLabel(String stop, String entry, String target, String now) {
    return 'Thang giá: cắt lỗ $stop, vào lệnh $entry, chốt lời $target, giá gần nhất $now';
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
  String get planNetEstimate => 'Lãi/lỗ ròng ước tính';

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
  String get journalAllTime => 'Toàn thời gian';

  @override
  String get journalApply => 'Áp dụng';

  @override
  String get journalReset => 'Đặt lại';

  @override
  String get journalWin => 'Thắng';

  @override
  String get journalLoss => 'Thua';

  @override
  String get journalBreakeven => 'Hòa vốn';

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
  String get journalRecordOnWeb => 'Ghi lệnh trên web';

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
  String get journalImageTitle => 'Ảnh chart';

  @override
  String get journalImageHint => 'Một ảnh: JPG, PNG hoặc WEBP, tối đa 5 MB.';

  @override
  String get journalAddImage => 'Thêm ảnh chart';

  @override
  String get journalReplaceImage => 'Thay ảnh';

  @override
  String get journalRemoveImage => 'Gỡ ảnh';

  @override
  String journalUploading(int percent) {
    return 'Đang tải lên $percent%';
  }

  @override
  String get journalEditOnWeb => 'Sửa trên web';

  @override
  String get journalDelete => 'Xóa';

  @override
  String get journalDeleteTitle => 'Xóa giao dịch này?';

  @override
  String get journalDeleteBody =>
      'Giao dịch thủ công này và phần đánh giá sẽ bị xóa khỏi nhật ký và thống kê.';

  @override
  String get journalDeleted => 'Đã xóa giao dịch.';

  @override
  String journalLastDays(int days) {
    return '$days ngày qua';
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
  String get upgradeOnWeb => 'Xem các gói trên web';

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
  String get alertTypeAll => 'Mọi loại';

  @override
  String get alertTypePRICE => 'Giá';

  @override
  String get alertTypeINDICATOR => 'Chỉ báo';

  @override
  String get alertsEmpty => 'Chưa có cảnh báo.';

  @override
  String get alertsEmptyBody =>
      'Tạo cảnh báo từ một cặp trong Thị trường, hoặc ngay tại đây.';

  @override
  String get alertsEmptyFiltered => 'Không có cảnh báo khớp bộ lọc.';

  @override
  String alertTriggerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã kích hoạt $count lần',
      one: 'Đã kích hoạt 1 lần',
      zero: 'Chưa kích hoạt lần nào',
    );
    return '$_temp0';
  }

  @override
  String alertLastTriggered(String time) {
    return 'gần nhất $time';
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
  String get alertResume => 'Tiếp tục';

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
  String get alertIndicatorMACD_CROSS => 'MACD giao cắt';

  @override
  String get alertIndicatorEMA_CROSS => 'EMA 20 / EMA 50 giao cắt';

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
      'Một lần: dừng sau lần kích hoạt đầu; một lần mỗi nến: tối đa một lần mỗi nến (1h với cảnh báo giá); mỗi lần: chờ hết thời gian nghỉ.';

  @override
  String get alertPairField => 'Cặp';

  @override
  String get alertPairSearch => 'Tìm cặp hoặc coin';

  @override
  String get alertAddsToWatchlist =>
      'Cặp này sẽ được thêm vào watchlist cùng cảnh báo.';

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
    return 'Gần nhất $price';
  }

  @override
  String alertMarkPrice(String price) {
    return 'Mark $price';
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
      one: '1 ngày',
    );
    return '$_temp0';
  }

  @override
  String get alertExpiryKeep => 'Giữ nguyên';

  @override
  String get alertSave => 'Lưu cảnh báo';

  @override
  String get alertNotListed =>
      'Cặp này không niêm yết trên thị trường đã chọn.';

  @override
  String get alertFuturesOnly =>
      'Cảnh báo funding rate và open interest chỉ có trên Futures.';

  @override
  String alertErrPositive(String field) {
    return '$field phải lớn hơn 0.';
  }

  @override
  String alertErrCooldown(String field) {
    return '$field phải ít nhất 1 phút.';
  }

  @override
  String get alertErrExpiry => 'Hạn phải ở tương lai và trong vòng 90 ngày.';

  @override
  String alertErrNumber(String field) {
    return '$field phải là số.';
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
  String get homePlansExecuted => 'Đã khớp';

  @override
  String homeOpenPositions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vị thế đang mở',
      zero: 'Không có vị thế mở',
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
  String get homePlansEmptyExecuted => 'Không có plan đã khớp.';

  @override
  String get homeCreatePlanWeb => 'Tạo plan trên web';

  @override
  String homePlanLevels(String entry, String stop, String target) {
    return 'Vào $entry · SL $stop · TP $target';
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
  String get planStatusDraft => 'Nháp';

  @override
  String get planStatusActive => 'Đang chạy';

  @override
  String get planStatusExecuted => 'Đã khớp';

  @override
  String get planStatusCancelled => 'Đã hủy';

  @override
  String get planStatusExpired => 'Hết hạn';

  @override
  String get planStatusInvalidated => 'Vô hiệu';

  @override
  String get homePerformance => 'Hiệu suất';

  @override
  String get homePerformanceTrades => 'Giao dịch';

  @override
  String get homePerformanceWinRate => 'Tỷ lệ thắng';

  @override
  String get homePerformanceNetPnl => 'Lãi/lỗ ròng (USDT)';

  @override
  String get homePerformanceEmpty => 'Chưa có giao dịch đã đóng.';

  @override
  String get homePerformanceUnavailable => 'Chưa có dữ liệu hiệu suất.';

  @override
  String get homeNews => 'Tin mới nhất';

  @override
  String get homeNewsEmpty => 'Không có tin trong 7 ngày qua.';

  @override
  String get newsBullish => 'Bullish';

  @override
  String get newsNeutral => 'Trung lập';

  @override
  String get newsBearish => 'Bearish';

  @override
  String get homeAcademy => 'Học viện';

  @override
  String homeAcademyPath(int done, int total) {
    return 'Lộ trình cơ bản $done/$total';
  }

  @override
  String get homeAcademyStart => 'Học crypto từng bước';

  @override
  String get accountAcademy => 'Học viện';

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
  String get tradePendingPrice => 'Sau đó chiều ngược lại tại';

  @override
  String get tradeTifGtc => 'GTC · giữ tới khi hủy';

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
  String get tradeByTotal => 'Theo tổng';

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
  String get tradeNoOpenOrders => 'Không có lệnh mở trên cặp này.';

  @override
  String get tradeNoTrades => 'Chưa có giao dịch.';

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
    return 'Nhập bội số của $limit.';
  }

  @override
  String paperErrAtLeast(String limit) {
    return 'Nhập ít nhất $limit.';
  }

  @override
  String paperErrAtMost(String limit) {
    return 'Nhập tối đa $limit.';
  }

  @override
  String paperErrMinNotional(String limit, String asset) {
    return 'Giá trị lệnh phải ít nhất $limit $asset.';
  }

  @override
  String paperErrMaxNotional(String limit, String asset) {
    return 'Giá trị lệnh tối đa $limit $asset.';
  }

  @override
  String paperErrPercentBelow(String limit) {
    return 'Thấp hơn giá gần nhất quá nhiều: nhập ít nhất $limit.';
  }

  @override
  String paperErrPercentAbove(String limit) {
    return 'Cao hơn giá gần nhất quá nhiều: nhập tối đa $limit.';
  }

  @override
  String get paperErrStopSide => 'Giá stop nằm sai phía so với giá.';

  @override
  String get paperErrTakeProfitSide => 'Giá chốt lời nằm sai phía so với giá.';

  @override
  String get paperErrInsufficient => 'Số dư khả dụng không đủ cho lệnh này.';

  @override
  String get paperErrNotOpen => 'Lệnh này không còn mở.';

  @override
  String get paperErrWouldTake => 'Lệnh chỉ maker sẽ khớp ngay lập tức.';

  @override
  String get paperErrWouldTrigger => 'Giá gần nhất đã chạm mức stop.';

  @override
  String paperErrTooManyOrders(String limit) {
    return 'Quá nhiều lệnh mở trên cặp này (tối đa $limit).';
  }

  @override
  String paperErrTooManyStops(String limit) {
    return 'Quá nhiều lệnh stop mở trên cặp này (tối đa $limit).';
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
  String get assetsTransfer => 'Chuyển';

  @override
  String get assetsHistory => 'Lịch sử';

  @override
  String get assetsTradeDemo => 'Giao dịch (demo)';

  @override
  String get planManageOnTrade => 'Quản lý ở tab Giao dịch';

  @override
  String get assetsSevenDay => 'Thay đổi 7 ngày';

  @override
  String get assetsActionTrade => 'Giao dịch';

  @override
  String get assetsActionPnl => 'Lãi/lỗ';

  @override
  String assetsApprox(String amount) {
    return '≈ $amount USDT';
  }

  @override
  String get assetsEquity => 'Tài sản ròng';

  @override
  String assetsEquityDays(int days) {
    return '${days}N';
  }

  @override
  String assetsEquityChart(int days) {
    return 'Tài sản ròng tài khoản demo, $days ngày qua';
  }

  @override
  String get assetsEquityEmpty =>
      'Lịch sử tài sản ròng bắt đầu sau ngày đầu tiên.';

  @override
  String assetsCoinPnl(String cost, String pnl) {
    return 'Giá vốn TB $cost · Lãi/lỗ $pnl';
  }

  @override
  String assetsSpotUpnl(String amount) {
    return 'Lãi/lỗ chưa chốt Spot $amount USDT';
  }

  @override
  String get assetsPnlIncomplete =>
      'Một số coin chưa có giá vốn hoặc giá; tổng không tính các coin đó.';

  @override
  String get assetsFuturesPnl => 'Lãi/lỗ chưa chốt';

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
  String get transferAmount => 'Số tiền (USDT)';

  @override
  String get transferMax => 'Tối đa';

  @override
  String get transferSend => 'Chuyển';

  @override
  String get transferDone => 'Đã chuyển.';

  @override
  String get transferOver => 'Vượt quá số dư của ví.';

  @override
  String get transferTooPrecise => 'Tối đa 8 chữ số thập phân.';

  @override
  String get transferOverFutures =>
      'Vượt quá số được rút khỏi Futures: ký quỹ đang dùng và lãi chưa chốt phải giữ lại.';

  @override
  String get historyOrders => 'Lệnh';

  @override
  String get historyFills => 'Khớp lệnh';

  @override
  String get historyLedger => 'Sổ cái';

  @override
  String get historyTransfers => 'Chuyển tiền';

  @override
  String get futHistPositions => 'Vị thế';

  @override
  String get futHistIncome => 'Thu nhập';

  @override
  String get futHistConditional => 'Lệnh điều kiện';

  @override
  String get futHistLiquidations => 'Thanh lý';

  @override
  String get futHistMargin => 'Ký quỹ';

  @override
  String get futHistAllPairs => 'Tất cả cặp';

  @override
  String get futHistAdded => 'Thêm';

  @override
  String get futHistReduced => 'Giảm';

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
  String get homeDemo => 'Tài khoản demo';

  @override
  String homeDemoToday(String pnl) {
    return 'Hôm nay $pnl';
  }

  @override
  String get homeDemoStart => 'Tập giao dịch với tiền ảo';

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
      'Ký quỹ khả dụng không đủ cho lệnh này.';

  @override
  String get paperErrReduceOnly =>
      'Lệnh reduce-only không thể mở hoặc tăng vị thế.';

  @override
  String get paperErrMaxPosition =>
      'Vị thế lớn hơn mức đòn bẩy cho phép. Hãy giảm đòn bẩy hoặc khối lượng.';

  @override
  String get paperErrLeverageMargin =>
      'Không thể đổi đòn bẩy với mức ký quỹ vị thế đang giữ.';

  @override
  String get paperErrMarginTypeLocked =>
      'Không thể đổi chế độ ký quỹ khi còn vị thế hoặc lệnh mở.';

  @override
  String get paperErrPositionModeLocked =>
      'Hãy đóng mọi vị thế Futures và hủy mọi lệnh để đổi chế độ vị thế.';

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
      'Cùng lúc một vị thế Long và một vị thế Short mỗi cặp.';

  @override
  String get futOpen => 'Mở';

  @override
  String get futCloseTab => 'Đóng';

  @override
  String get futCloseLong => 'Đóng Long';

  @override
  String get futCloseShort => 'Đóng Short';

  @override
  String get paperErrInLiquidation =>
      'Tài khoản đang bị thanh lý. Hãy thử lại sau giây lát.';

  @override
  String get paperErrPositionMargin =>
      'Không thể thay đổi ký quỹ một lượng như vậy.';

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
  String get futTifGtd => 'GTD · giữ tới một ngày';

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
  String get calcPnl => 'Lãi/lỗ';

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
  String get calcWalletIsolated => 'Ký quỹ isolated (USDT, không bắt buộc)';

  @override
  String get calcAddLot => 'Thêm một phần';

  @override
  String get calcRemoveLot => 'Bỏ phần này';

  @override
  String get calcLotsMissing => 'Nhập ít nhất một giá và khối lượng.';

  @override
  String get calcCalculate => 'Tính';

  @override
  String get calcInitialMargin => 'Ký quỹ ban đầu';

  @override
  String get calcPnlResult => 'Lãi/lỗ (USDT)';

  @override
  String get calcRoeResult => 'ROE';

  @override
  String get calcTargetResult => 'Giá mục tiêu';

  @override
  String get calcLiquidationResult => 'Giá thanh lý';

  @override
  String get calcMaxQuantity => 'Khối lượng tối đa';

  @override
  String get calcMaxNotional => 'Giá trị tối đa (USDT)';

  @override
  String get calcOpenPriceResult => 'Giá mở trung bình';

  @override
  String get calcTotalQuantity => 'Tổng khối lượng';

  @override
  String get futAmendTitle => 'Sửa lệnh demo';

  @override
  String get futTrigger => 'Giá kích hoạt';

  @override
  String get futSize => 'Khối lượng';

  @override
  String futSizeCoin(String asset) {
    return '$asset';
  }

  @override
  String get futSizeUsdt => 'USDT';

  @override
  String get futMark => 'Mark';

  @override
  String get futLast => 'Gần nhất';

  @override
  String get futReduceOnly => 'Reduce-only';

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
  String get futBlocked =>
      'Lệnh này chưa gửi được: hãy sửa các mục được đánh dấu.';

  @override
  String futPositions(int count) {
    return 'Vị thế ($count)';
  }

  @override
  String futOrders(int count) {
    return 'Lệnh đang mở ($count)';
  }

  @override
  String get futNoPositions => 'Không có vị thế mở.';

  @override
  String get futNoOrders => 'Không có lệnh mở.';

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
    return 'Mark $price';
  }

  @override
  String futLiqShort(String price) {
    return 'Thanh lý $price';
  }

  @override
  String futPnl(String amount) {
    return 'Lãi/lỗ $amount';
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
  String get futWarnInsufficientMargin => 'Không đủ ký quỹ';

  @override
  String get futWarnSlBeyondLiquidation => 'Cắt lỗ vượt giá thanh lý';

  @override
  String get futWarnHighLeverage => 'Đòn bẩy cao';

  @override
  String get futWarnOversizedPosition => 'Vị thế quá lớn';

  @override
  String get futWarnLowRr => 'Tỷ lệ lợi nhuận/rủi ro thấp';

  @override
  String get futWarnHighFundingRate => 'Funding rate cao';

  @override
  String get futWarnWideStopLoss => 'Cắt lỗ quá rộng';

  @override
  String get futCloseAllAsk => 'Đóng mọi vị thế demo theo giá market?';

  @override
  String futMarketCloseAsk(String symbol) {
    return 'Đóng toàn bộ vị thế demo $symbol theo giá market?';
  }

  @override
  String get futCardPnl => 'Lãi/lỗ chưa chốt (USDT)';

  @override
  String get futCardRoi => 'ROI';

  @override
  String futCardSize(String asset) {
    return 'Khối lượng ($asset)';
  }

  @override
  String get futCardMargin => 'Ký quỹ (USDT)';

  @override
  String get futCardMarginRatio => 'Tỷ lệ ký quỹ';

  @override
  String get futCardEntry => 'Giá vào';

  @override
  String get futCardMark => 'Giá mark';

  @override
  String get futCardLiq => 'Giá thanh lý';

  @override
  String futMarginOf(String amount) {
    return 'Ký quỹ $amount';
  }

  @override
  String futMarginRatio(String percent) {
    return 'Tỷ lệ ký quỹ $percent';
  }

  @override
  String get futCloseTitle => 'Đóng vị thế';

  @override
  String get futCloseLimit => 'Giá limit (để trống: Market)';

  @override
  String get futMargin => 'Ký quỹ';

  @override
  String get futMarginAdd => 'Thêm';

  @override
  String get futMarginRemove => 'Rút';

  @override
  String get futAmountUsdt => 'Số tiền (USDT)';

  @override
  String get futTakeProfit => 'Chốt lời';

  @override
  String get futStopLoss => 'Cắt lỗ';

  @override
  String get futDone => 'Xong.';

  @override
  String futMarginCall(String symbol, String ratio) {
    return 'Cảnh báo ký quỹ $symbol: tỷ lệ ký quỹ $ratio. Hãy thêm ký quỹ hoặc giảm vị thế.';
  }

  @override
  String get futErrTpSlReduceOnly => 'TP/SL không dùng cùng reduce-only.';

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
  String get msg58 =>
      'Cặp này đang được dùng trên tài khoản demo: hãy đóng vị thế hoặc lệnh đang mở, hoặc kết thúc plan khác trên cặp này, rồi kích hoạt lại.';

  @override
  String get mktSpot => 'Spot';

  @override
  String get mktFutures => 'Futures';

  @override
  String mktPausedTitle(String market) {
    return 'Giao dịch $market đang tạm dừng';
  }

  @override
  String mktPausedBody(String since) {
    return 'Dữ liệu sàn không khả dụng từ $since. Lệnh, vị thế và plan của bạn được giữ nguyên; không có gì được khớp, thanh lý hay tính phí cho tới khi có lại dữ liệu.';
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
    return 'Sàn sẽ nhận lại yêu cầu vào khoảng $time.';
  }

  @override
  String mktRecoveringTitle(String market) {
    return '$market đang bắt kịp dữ liệu';
  }

  @override
  String get mktRecoveringBody =>
      'Dữ liệu sàn đã có lại. Khoảng thời gian bị lỡ đang được áp dụng theo giao dịch thực tế của sàn; giao dịch mở lại khi xong.';

  @override
  String mktProgress(String done, String total) {
    return 'Đã bắt kịp $done/$total cặp';
  }

  @override
  String mktResumedTitle(String market) {
    return 'Giao dịch $market đã mở lại';
  }

  @override
  String mktResumedBody(String since, String resumed) {
    return 'Khoảng từ $since đến $resumed đã được áp dụng theo giá của sàn. Xem thông báo để biết những gì đã thay đổi.';
  }

  @override
  String get mktReferenceOkx => 'Giá tham chiếu từ OKX, chỉ để hiển thị.';

  @override
  String get mktReferenceNone => 'Không có giá tham chiếu.';

  @override
  String get mktDismiss => 'Ẩn';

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
    return 'Giao dịch $market đang tạm dừng: hiện không thể đặt, sửa hay hủy lệnh.';
  }

  @override
  String mktPairBlocked(String symbol) {
    return 'Dữ liệu $symbol không khả dụng: giao dịch cặp này đang tạm dừng.';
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
  String get mktDiverged =>
      'Giá tham chiếu này có thể khác đáng kể so với sàn.';

  @override
  String get mktNoReference => 'Không có giá tham chiếu cho cặp này.';

  @override
  String get mktBookPaused =>
      'Tạm dừng: sổ lệnh và giao dịch sẽ hiện lại khi có dữ liệu sàn.';

  @override
  String get drawingOpenChart => 'Vẽ trên chart';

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
  String get drawingToolFibRetracement => 'Fib thoái lui';

  @override
  String get drawingToolFibExtension => 'Fib mở rộng';

  @override
  String get drawingToolRectangle => 'Hình chữ nhật';

  @override
  String get drawingToolLongPosition => 'Vị thế long';

  @override
  String get drawingToolShortPosition => 'Vị thế short';

  @override
  String get drawingToolPriceRange => 'Khoảng giá';

  @override
  String get drawingToolDateRange => 'Khoảng thời gian';

  @override
  String get drawingToolText => 'Chữ';

  @override
  String get drawingToolXabcd => 'Mô hình XABCD';

  @override
  String get drawingToolCypher => 'Mô hình Cypher';

  @override
  String get drawingToolAbcd => 'Mô hình ABCD';

  @override
  String get drawingToolThreeDrives => 'Mô hình Three drives';

  @override
  String get drawingToolHeadAndShoulders => 'Vai đầu vai';

  @override
  String get drawingToolTrianglePattern => 'Mô hình tam giác';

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
  String get drawingMore => 'Tùy chọn vẽ';

  @override
  String get drawingMagnet => 'Nam châm: bám vào giá mở, cao, thấp hoặc đóng';

  @override
  String get drawingStayInDrawing => 'Giữ chế độ vẽ';

  @override
  String get drawingLockAll => 'Khóa mọi hình vẽ';

  @override
  String get drawingHideAll => 'Ẩn mọi hình vẽ';

  @override
  String drawingShowHidden(int count) {
    return 'Hiện $count hình vẽ đang ẩn';
  }

  @override
  String get drawingRemoveAll => 'Xóa mọi hình vẽ';

  @override
  String get drawingRemoveAllTitle => 'Xóa mọi hình vẽ?';

  @override
  String drawingRemoveAllBody(String layout, String symbol) {
    return 'Mọi hình vẽ của \"$layout\" trên $symbol sẽ bị xóa, kể cả hình đã khóa, trên cả chart Spot và Futures. Thao tác này không thể hoàn tác.';
  }

  @override
  String get drawingRemoveAllConfirm => 'Xóa tất cả';

  @override
  String get drawingSelected => 'Hình vẽ đang chọn';

  @override
  String get drawingColor => 'Màu';

  @override
  String get drawingWidth => 'Độ dày nét';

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
  String get drawingFill => 'Tô nền';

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
  String get drawingStopPrice => 'Giá cắt lỗ';

  @override
  String get drawingTargetPrice => 'Giá mục tiêu';

  @override
  String get drawingInvalidPrice => 'Nhập giá lớn hơn 0.';

  @override
  String get drawingInvalidPosition =>
      'Cắt lỗ và mục tiêu phải nằm đúng phía so với giá vào.';

  @override
  String get drawingSave => 'Lưu';

  @override
  String get drawingTextTitle => 'Thêm chữ';

  @override
  String get drawingAdd => 'Thêm';

  @override
  String get drawingSaveFailed =>
      'Không lưu được hình vẽ. Các hình vẽ của bạn đã được tải lại.';

  @override
  String get drawingLimitReached =>
      'Bản này đã đạt số hình vẽ tối đa (200). Xóa bớt một hình để thêm hình khác.';

  @override
  String get drawingLoadFailed => 'Không tải được hình vẽ.';

  @override
  String drawingCopies(String symbol) {
    return 'Các bản chart của $symbol';
  }

  @override
  String drawingCopyName(int n) {
    return 'Bản $n';
  }

  @override
  String drawingCopyCount(int count) {
    return '$count hình vẽ';
  }

  @override
  String get drawingNewCopy => 'Bản mới';

  @override
  String get drawingDuplicate => 'Nhân bản bản này';

  @override
  String get drawingRename => 'Đổi tên';

  @override
  String get drawingNameLabel => 'Tên bản';

  @override
  String get drawingRemoveCopy => 'Xóa bản này';

  @override
  String drawingRemoveCopyTitle(String name) {
    return 'Xóa \"$name\"?';
  }

  @override
  String drawingRemoveCopyBody(int count) {
    return 'Bản này và $count hình vẽ của nó sẽ bị xóa trên cả chart Spot và Futures. Thao tác này không thể hoàn tác.';
  }

  @override
  String get drawingRemoveCopyConfirm => 'Xóa bản';

  @override
  String get drawingCopyLimit => 'Mỗi cặp có tối đa 10 bản.';

  @override
  String get drawingLayoutLimit =>
      'Cặp này đã đạt số bản tối đa (10). Xóa bớt một bản để thêm bản khác.';

  @override
  String get drawingLayoutFailed => 'Không lưu được bản này. Hãy thử lại.';

  @override
  String get communityMyPage => 'Trang của tôi';

  @override
  String get memberEditProfile => 'Sửa hồ sơ';

  @override
  String get profileEditHint => 'Những gì cộng đồng thấy trên trang của bạn.';

  @override
  String get profileAvatar => 'Ảnh đại diện';

  @override
  String get profileBanner => 'Ảnh bìa';

  @override
  String get profileBio => 'Giới thiệu';

  @override
  String get profileBioHint => 'Vài dòng về bạn và cách bạn giao dịch';

  @override
  String get profileLink => 'Liên kết';

  @override
  String get profileLinkInvalid => 'Nhập một liên kết bắt đầu bằng https://';

  @override
  String get profileUpload => 'Tải lên';

  @override
  String get profileChange => 'Đổi';

  @override
  String get profileRemove => 'Gỡ';

  @override
  String profileUploading(int percent) {
    return 'Đang tải lên… $percent%';
  }

  @override
  String get profileImageFormats => 'JPG, PNG hoặc WEBP.';

  @override
  String get profileNameOnWeb =>
      'Tên hiển thị được đổi trong Cài đặt hồ sơ trên web.';

  @override
  String get profileSave => 'Lưu';

  @override
  String get profileSaved => 'Đã lưu hồ sơ.';
}
