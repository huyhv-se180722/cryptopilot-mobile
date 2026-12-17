// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get productName => 'CryptoPilot';

  @override
  String get productTagline => 'Crypto Trading Support System';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String msg01(String field) {
    return 'The $field field is required.';
  }

  @override
  String get msg02 => 'Please enter a valid email address.';

  @override
  String get msg03 =>
      'Password must be 8-64 characters and include uppercase, lowercase letters and a digit.';

  @override
  String get msg04 => 'This email is already registered.';

  @override
  String msg05(String email) {
    return 'Account created. Please check $email to verify your account.';
  }

  @override
  String get msg07 => 'This link is invalid or has expired.';

  @override
  String get msg08 => 'Incorrect email or password. Please check again.';

  @override
  String msg09(String minutes) {
    return 'Too many failed attempts. Please try again after $minutes minutes.';
  }

  @override
  String msg10(String status) {
    return 'Your account has been $status. Please contact support.';
  }

  @override
  String get msg11 =>
      'Please verify your email before logging in. Resend verification email?';

  @override
  String get msg12 => 'If the email is registered, a reset link has been sent.';

  @override
  String get msg13 => 'Your password has been changed. Please log in again.';

  @override
  String get msg14 => 'Saved successfully.';

  @override
  String msg46(String time) {
    return 'Please wait $time before requesting another verification email.';
  }

  @override
  String get msg48 =>
      'The Aggressive profile allows higher risk per trade and higher leverage and can lead to large losses. Continue?';

  @override
  String msg15(String field, String min, String max) {
    return '$field must be between $min and $max.';
  }

  @override
  String get msg41 => 'No results found.';

  @override
  String msg32(String size) {
    return 'File type or size is not supported (maximum $size).';
  }

  @override
  String get msg33 => 'Your post has been published.';

  @override
  String get msg34 => 'Thank you, your report has been submitted.';

  @override
  String get msg42 =>
      'Information on CryptoPilot is for reference and education only and is not investment advice.';

  @override
  String msg43(String code) {
    return 'Something went wrong. Please try again. (Ref: $code)';
  }

  @override
  String get msg44 => 'Your session has expired. Please log in again.';

  @override
  String msg50(String seconds) {
    return 'Too many requests. Please try again in $seconds seconds.';
  }

  @override
  String get errorNetwork =>
      'Unable to reach the server. Check your connection and try again.';

  @override
  String get errorTimeout =>
      'The server took too long to respond. Please try again.';

  @override
  String get errorUnknownReference => '—';

  @override
  String get errorInvalidRequest =>
      'The server could not accept this request: a value is missing or not valid.';

  @override
  String get errorDemoFundsShort =>
      'Not enough available balance on your demo account for this.';

  @override
  String get msg58 =>
      'This pair is already in use on your demo account: close its open position or orders, or end the other plan on it, then activate again.';

  @override
  String get statusLocked => 'locked';

  @override
  String get statusBanned => 'banned';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authEmailField => 'email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordField => 'password';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authNewPasswordField => 'new password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authConfirmPasswordField => 'confirm password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authRememberMe => 'Keep me signed in for 30 days';

  @override
  String get authForgotLink => 'Forgot password?';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authLoginSubtitle =>
      'Welcome back. Sign in to continue to your workspace.';

  @override
  String get authLoginSubmit => 'Sign in';

  @override
  String get authNoAccount => 'New to CryptoPilot?';

  @override
  String get authCreateAccountLink => 'Create a free account';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authRegisterSubtitle => 'Free forever. No credit card required.';

  @override
  String get authDisplayNameLabel => 'Display name';

  @override
  String get authDisplayNameField => 'display name';

  @override
  String get authDisclaimerConsent =>
      'I understand that CryptoPilot provides trading decision support only and does not execute trades or provide financial advice.';

  @override
  String get authDisclaimerField => 'confirmation';

  @override
  String get authRegisterSubmit => 'Create free account';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign in';

  @override
  String get authCheckMailTitle => 'Check your mailbox';

  @override
  String authCheckMailBody(String email) {
    return 'The verification link was sent to $email. It is valid for 24 hours.';
  }

  @override
  String get authCheckMailHint =>
      'Open the link in the email on any device, then sign in here.';

  @override
  String get authGoToSignIn => 'Go to sign in';

  @override
  String get authResendVerification => 'Resend verification email';

  @override
  String get authResendSent =>
      'If the address is registered and unverified, a new link is on its way.';

  @override
  String authResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String waitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String waitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String waitHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get authRulesTitle => 'Password requirements';

  @override
  String get authRuleLength => '8–64 characters';

  @override
  String get authRuleLowercase => 'A lowercase letter';

  @override
  String get authRuleUppercase => 'An uppercase letter';

  @override
  String get authRuleDigit => 'A digit';

  @override
  String get authPasswordsDiffer => 'The passwords do not match.';

  @override
  String get authForgotTitle => 'Forgot password';

  @override
  String get authForgotSubtitle =>
      'Enter the email of your account and we will send you a reset link.';

  @override
  String get authForgotSubmit => 'Send reset link';

  @override
  String get authForgotSentTitle => 'Check your email';

  @override
  String get authForgotSentBody =>
      'Open the link in the email to choose a new password. It is valid for 30 minutes.';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetSubtitle => 'Choose a new password for your account.';

  @override
  String get authResetSubmit => 'Set new password';

  @override
  String get authRequestNewLink => 'Request a new link';

  @override
  String get authSessionExpiredTitle => 'Session expired';

  @override
  String get splashUnavailableTitle => 'Cannot reach CryptoPilot';

  @override
  String get adminTitle => 'The administration console is on the web';

  @override
  String get adminBody =>
      'This app is for Traders. Open the console in your browser to manage CryptoPilot.';

  @override
  String get adminOpenConsole => 'Open the web console';

  @override
  String get navHome => 'Home';

  @override
  String get navMarkets => 'Markets';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navPlans => 'Plans';

  @override
  String get navJournal => 'Journal';

  @override
  String get navAccount => 'Account';

  @override
  String get tabComingTitle => 'Coming in the next build';

  @override
  String get tabComingBody =>
      'This tab is being built. Use the CryptoPilot website meanwhile.';

  @override
  String get openOnWeb => 'Open on the web';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountNotifications => 'Notifications';

  @override
  String get accountNotificationsHint => 'In-app notifications are always on.';

  @override
  String get accountNotifyEmail => 'Email';

  @override
  String get accountNotifyPush => 'Push';

  @override
  String get accountAppearance => 'Appearance';

  @override
  String get accountDemoTrading => 'Demo trading';

  @override
  String get accountLearnShare => 'Learn and share';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accountLanguage => 'Language';

  @override
  String get profileTitle => 'Profile and security';

  @override
  String get profileTabProfile => 'Profile';

  @override
  String get profileTabSecurity => 'Security';

  @override
  String get profileIdentityTitle => 'Account';

  @override
  String get communityMyPage => 'My Page';

  @override
  String get memberEditProfile => 'Edit profile';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get editProfileDescription => 'What the community sees on your page.';

  @override
  String get editProfileAvatar => 'Avatar';

  @override
  String get editProfileBanner => 'Banner';

  @override
  String get editProfileBio => 'Bio';

  @override
  String get editProfileBioHint => 'A few words about you and how you trade';

  @override
  String get editProfileLink => 'Link';

  @override
  String get editProfileLinkHint => 'https://x.com/yourname';

  @override
  String get editProfileLinkInvalid => 'Enter one link starting with https://';

  @override
  String get editProfileNameElsewhere => 'Your display name is changed in';

  @override
  String get editProfileSettings => 'Profile settings';

  @override
  String get profileAvatar => 'Avatar';

  @override
  String get profileAvatarUpload => 'Upload';

  @override
  String get profileAvatarChange => 'Change';

  @override
  String get profileAvatarRemove => 'Remove';

  @override
  String get profileAvatarFormats => 'JPG, PNG or WEBP.';

  @override
  String get profileAvatarSaved => 'Avatar updated.';

  @override
  String get profileAvatarRemoved => 'Avatar removed.';

  @override
  String profileAvatarUploading(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String get profileEmailHint => 'The sign-in email cannot be changed here.';

  @override
  String get profileDefaultsTitle => 'Trading defaults';

  @override
  String get profileDefaultsHint =>
      'Default capital and risk % pre-fill new trading plans.';

  @override
  String get profileCapitalLabel => 'Default capital (USDT)';

  @override
  String get profileCapitalField => 'Default capital';

  @override
  String get profileRiskPercentLabel => 'Default risk per trade (%)';

  @override
  String get profileRiskPercentField => 'Default risk per trade';

  @override
  String get profileRiskPercentHint =>
      'Between 0.1 and 10 %. Empty uses the risk profile value.';

  @override
  String get profileStyleLabel => 'Trading style';

  @override
  String get profileStyleHint =>
      'Selects the setup score preset of the analysis screens.';

  @override
  String get profileStyleNone => 'Not set';

  @override
  String get profileStyleScalping => 'Scalping';

  @override
  String get profileStyleDay => 'Day trading';

  @override
  String get profileStyleSwing => 'Swing';

  @override
  String get profileStylePosition => 'Position';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileRiskTitle => 'Risk profile';

  @override
  String get profileRiskHint =>
      'Used for money management and plan warnings only, never for the setup score.';

  @override
  String get profileRiskCurrent => 'Current profile';

  @override
  String get profileRiskConservative => 'Conservative';

  @override
  String get profileRiskBalanced => 'Balanced';

  @override
  String get profileRiskAggressive => 'Aggressive';

  @override
  String get profileRiskPerTrade => 'Risk per trade';

  @override
  String get profileMaxLeverage => 'Max futures leverage';

  @override
  String get profileMaxOpenRisk => 'Max total open risk';

  @override
  String get profileRiskSave => 'Save risk profile';

  @override
  String get profileRiskConfirmTitle => 'Aggressive risk profile';

  @override
  String get profileRiskConfirmAction => 'Use Aggressive';

  @override
  String get profileQuestionnaireOpen => 'Take the risk questionnaire';

  @override
  String get profileQuestionnaireTitle => 'Risk questionnaire';

  @override
  String get profileQuestionnaireIntro =>
      'Six questions on your capacity to bear losses and your attitude to risk. The result is a suggestion only; nothing is saved.';

  @override
  String get profileGroupCapacity => 'Capacity for loss';

  @override
  String get profileGroupAttitude => 'Attitude to risk';

  @override
  String get profileQuestionnaireAnswerAll =>
      'Answer every question to see a suggestion.';

  @override
  String get profileQuestionnaireSubmit => 'See suggestion';

  @override
  String get profileQuestionnaireRetake => 'Answer again';

  @override
  String get profileSuggestionTitle => 'Suggested profile';

  @override
  String get profileSuggestionUse => 'Select this profile';

  @override
  String get profileSuggestionNote =>
      'The profile changes only after you select it and save the risk profile.';

  @override
  String get profileSecurityTitle => 'Change password';

  @override
  String get profileSecuritySubtitle =>
      'After the change, every other signed-in session is signed out.';

  @override
  String get profileCurrentPasswordLabel => 'Current password';

  @override
  String get profileCurrentPasswordField => 'current password';

  @override
  String get profilePasswordSave => 'Change password';

  @override
  String profileSuggestionScores(int capacity, int attitude) {
    return 'Capacity score $capacity · Attitude score $attitude';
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
  String get accountOnWeb => 'On the website';

  @override
  String get accountProfileLink => 'Profile and security';

  @override
  String get accountSubscriptionLink => 'Subscription';

  @override
  String get accountAbout => 'About';

  @override
  String get accountLicences => 'Open-source licenses';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutConfirm => 'Sign out of CryptoPilot on this device?';

  @override
  String get marketLive => 'Live';

  @override
  String get marketDelayed => 'Delayed';

  @override
  String get marketWatchlist => 'Watchlist';

  @override
  String get marketSpot => 'Spot';

  @override
  String get marketFutures => 'Futures';

  @override
  String get marketCoins => 'Coins';

  @override
  String get coinsHeadCoin => 'Coin / Market cap';

  @override
  String get coinsHead7d => '7d';

  @override
  String get coinsHeadPrice => 'Price / 24h';

  @override
  String get coinsTop => 'Top';

  @override
  String get coinsGainers => 'Gainers';

  @override
  String get coinsLosers => 'Losers';

  @override
  String coinsCap(String cap) {
    return 'Mkt cap $cap';
  }

  @override
  String coins7d(String change) {
    return '7d $change';
  }

  @override
  String coinsChart(String symbol) {
    return '$symbol over the last 7 days';
  }

  @override
  String get coinsSource =>
      'Prices: live tickers · Market cap and supply: CoinPaprika';

  @override
  String get marketSearch => 'Search pair or coin';

  @override
  String get overviewMarketCap => 'Market Cap';

  @override
  String get overviewVolume => '24h volume';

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
    return '$count listed altcoins against Bitcoin over $days days; 75 or more is an altcoin season';
  }

  @override
  String get overviewOpenInterestHint => 'Listed Futures pairs together';

  @override
  String get overviewSourcePaprika => 'Market cap and volume: CoinPaprika';

  @override
  String get overviewSourceFearGreed => 'Fear & Greed: alternative.me';

  @override
  String get overviewFgExtremeFear => 'Extreme fear';

  @override
  String get overviewFgFear => 'Fear';

  @override
  String get overviewFgNeutral => 'Neutral';

  @override
  String get overviewFgGreed => 'Greed';

  @override
  String get overviewFgExtremeGreed => 'Extreme greed';

  @override
  String get marketSortVolume => 'Pair / Vol';

  @override
  String get marketSortPrice => 'Last price';

  @override
  String get marketSortChange => '24h chg';

  @override
  String get marketPerpetual => 'Perp';

  @override
  String marketVolumeShort(String value) {
    return 'Vol $value';
  }

  @override
  String marketFundingShort(String rate) {
    return 'Funding $rate';
  }

  @override
  String get marketHigh24h => '24h high';

  @override
  String get marketLow24h => '24h low';

  @override
  String marketVolume24h(String asset) {
    return '24h volume ($asset)';
  }

  @override
  String marketTurnover24h(String asset) {
    return '24h turnover ($asset)';
  }

  @override
  String get marketBestBid => 'Best bid';

  @override
  String get marketBestAsk => 'Best ask';

  @override
  String get marketMarkPrice => 'Mark price';

  @override
  String get marketIndexPrice => 'Index price';

  @override
  String get marketFundingRate => 'Funding rate';

  @override
  String get marketNextFunding => 'Next funding in';

  @override
  String get analysisPairGone => 'This pair is no longer available.';

  @override
  String analysisDayRange(String high, String low, String volume) {
    return 'H $high · L $low · Vol $volume';
  }

  @override
  String chartTimeZone(String zone) {
    return 'Times in $zone';
  }

  @override
  String get analysisIndicators => 'Indicators';

  @override
  String get analysisOverlays => 'Overlays';

  @override
  String get analysisPanels => 'Panels';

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
  String get indicatorVolume => 'Volume with Volume SMA 20';

  @override
  String get indicatorRsi => 'RSI 14';

  @override
  String get indicatorMacd => 'MACD (12, 26, 9)';

  @override
  String get analysisSupport => 'Support';

  @override
  String get analysisResistance => 'Resistance';

  @override
  String get analysisInsufficient => 'Insufficient data';

  @override
  String get analysisInsufficientNotice =>
      'Fewer than 200 closed candles: some indicators and the setup score cannot be computed yet.';

  @override
  String get analysisScoreTitle => 'Setup score';

  @override
  String get analysisScoreOutOf => '/ 100';

  @override
  String analysisScoreLabel(String score) {
    return 'Setup score $score out of 100';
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
      'Score capped: little room to the next level.';

  @override
  String get analysisComponents => 'Components';

  @override
  String get componentTrend => 'Trend';

  @override
  String get componentMomentum => 'Momentum';

  @override
  String get componentVolume => 'Volume';

  @override
  String get componentLevel => 'Level';

  @override
  String get componentDerivatives => 'Derivatives';

  @override
  String get analysisStatsTitle => 'Market statistics';

  @override
  String get statLastPrice => 'Last price';

  @override
  String get statSpread => 'Spread';

  @override
  String get statChange24h => '24h change';

  @override
  String analysisNewsTitle(String coin) {
    return 'Latest $coin news';
  }

  @override
  String analysisNewsEmpty(String coin) {
    return 'No $coin news in the last 7 days.';
  }

  @override
  String get analysisCreatePlan => 'Create plan';

  @override
  String get analysisCreatePlanHint => 'Create a trading plan for this pair';

  @override
  String get analysisScoredSide => 'Scored side';

  @override
  String get analysisDominantSide => 'Dominant side';

  @override
  String get sideLong => 'Long';

  @override
  String get sideShort => 'Short';

  @override
  String get sideNeutral => 'Neutral';

  @override
  String get analysisSidesNote =>
      'Sides describe the score. They are not a trade recommendation.';

  @override
  String get metricsTitle => 'Futures data';

  @override
  String get metricOpenInterest => 'Open interest';

  @override
  String get metricLongShort => 'Long/short ratio';

  @override
  String metricRange(int days) {
    return '${days}D';
  }

  @override
  String metricOiContracts(String asset) {
    return 'Open interest ($asset)';
  }

  @override
  String metricOiValue(String asset) {
    return 'Open interest value ($asset)';
  }

  @override
  String get metricLsRatio => 'Long/short account ratio';

  @override
  String get metricLongAccounts => 'Long accounts';

  @override
  String get metricShortAccounts => 'Short accounts';

  @override
  String metricsChartLabel(String symbol, String metric, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: 'day',
    );
    return '$symbol $metric, last $_temp0';
  }

  @override
  String metricsPartial(String from) {
    return 'Data is stored from $from only, a shorter period than the one selected.';
  }

  @override
  String get metricsEmpty => 'No data stored for this period yet.';

  @override
  String metricsUpdated(String time) {
    return 'Every 5 minutes · latest $time';
  }

  @override
  String msg25(String pair) {
    return '$pair added to watchlist.';
  }

  @override
  String msg26(String pair, String n) {
    return 'Removing $pair will also delete $n alerts. Continue?';
  }

  @override
  String msg27(String max, String items, String plan) {
    return 'You have reached the limit of $max $items of the $plan plan. Upgrade to increase the limit?';
  }

  @override
  String msg29(String plan) {
    return 'This feature is available on the $plan plan or higher. View plans?';
  }

  @override
  String msg30(String quota) {
    return 'You have used today\'s $quota questions. Quota resets at 00:00.';
  }

  @override
  String get msg31 =>
      'The AI Assistant is temporarily unavailable. Please try again.';

  @override
  String get aiTitle => 'AI assistant';

  @override
  String get aiAskAi => 'Ask AI';

  @override
  String get aiNewConversation => 'New conversation';

  @override
  String get aiUntitled => 'New conversation';

  @override
  String get aiFilterAll => 'All';

  @override
  String get aiTopicMarket => 'Market analysis';

  @override
  String get aiTopicMine => 'My plan & performance';

  @override
  String get aiTopicGeneral => 'General question';

  @override
  String get aiTopicMarketHint =>
      'The assistant reads the current price, indicators and setup score of the coin you pick.';

  @override
  String get aiTopicMineHint =>
      'The assistant reads your plan (with the state of its coin) and your trading statistics.';

  @override
  String get aiTopicGeneralHint =>
      'General question — the assistant reads no market data.';

  @override
  String get aiChooseMode => 'What shall we look at?';

  @override
  String get aiNoConversations => 'No conversations yet.';

  @override
  String get aiNoConversationsHint => 'Start one and ask your first question.';

  @override
  String get aiGroupToday => 'Today';

  @override
  String get aiGroupYesterday => 'Yesterday';

  @override
  String get aiGroupWeek => 'Last 7 days';

  @override
  String get aiGroupOlder => 'Older';

  @override
  String get aiRename => 'Rename';

  @override
  String get aiRenameTitle => 'Rename conversation';

  @override
  String get aiRenameLabel => 'Title';

  @override
  String get aiSave => 'Save';

  @override
  String get aiDelete => 'Delete';

  @override
  String get aiDeleteTitle => 'Delete this conversation?';

  @override
  String get aiDeleteBody =>
      'It disappears from your list. Questions already asked today still count toward your quota.';

  @override
  String get aiDeleted => 'Conversation deleted.';

  @override
  String get aiEmptyChat => 'Ask a question to start.';

  @override
  String get aiThinking => 'The assistant is writing…';

  @override
  String get aiTryAgain => 'Try again';

  @override
  String get aiSend => 'Send';

  @override
  String aiCounter(int count) {
    return '$count/1000';
  }

  @override
  String aiQuota(int remaining, int limit) {
    return '$remaining/$limit today';
  }

  @override
  String get aiQuotaUnlimited => 'Unlimited';

  @override
  String get aiUpgradeTitle => 'The AI assistant is on PRO and PREMIUM';

  @override
  String get aiUpgradeBody =>
      'Your conversations stay readable. Upgrade to ask new questions.';

  @override
  String get aiPickPair => 'Pick a coin';

  @override
  String get aiSearchPairs => 'Search pairs';

  @override
  String get aiTimeframe => 'Timeframe';

  @override
  String aiPairChip(String symbol, String market, String timeframe) {
    return '$symbol · $market · $timeframe';
  }

  @override
  String get aiPlan => 'One of my plans';

  @override
  String get aiNoPlan => 'No plan';

  @override
  String get aiNoPlans => 'You have no plan to ask about yet.';

  @override
  String aiPlanChip(String symbol, String direction) {
    return 'Plan $symbol $direction';
  }

  @override
  String get aiLong => 'Long';

  @override
  String get aiShort => 'Short';

  @override
  String get aiPerformance => 'My trading performance';

  @override
  String get aiPerformanceLocked => 'Trading performance: PREMIUM only';

  @override
  String get aiPairNeedsChoice => 'Pick a coin for the assistant to analyse.';

  @override
  String get aiMineNeedsChoice => 'Pick a plan or tick the performance to ask.';

  @override
  String get aiPrivacy => 'Your email, name and capital are never sent.';

  @override
  String get aiContextTitle => 'Context of the question';

  @override
  String get aiHideContext => 'Hide';

  @override
  String get aiNeedsContext => 'Choose a context to ask…';

  @override
  String get aiPerformanceLockedShort => 'Performance · PREMIUM';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityTabLatest => 'Latest';

  @override
  String get communityTabTrending => 'For You';

  @override
  String get communityTabMostLiked => 'Most liked';

  @override
  String get communityTabSaved => 'Saved';

  @override
  String get communityTabMine => 'My posts';

  @override
  String get communityTabFollowing => 'Following';

  @override
  String get communityEmptyFollowing =>
      'Posts of the members you follow appear here.';

  @override
  String get communityCoinAll => 'All coins';

  @override
  String get communityCoinPick => 'Coin';

  @override
  String get communityMarketAll => 'All markets';

  @override
  String get communitySearch => 'Search titles and texts';

  @override
  String get communitySearchShort => 'Type at least 2 characters to search.';

  @override
  String get communityClearFilters => 'Clear filters';

  @override
  String get communityEmpty => 'No posts yet';

  @override
  String get communityEmptyFiltered => 'No posts match these filters.';

  @override
  String get communityEmptySaved => 'Posts you save appear here.';

  @override
  String get communityEmptyMine => 'You have not posted yet.';

  @override
  String get communityPinned => 'Pinned';

  @override
  String get communityOfficial => 'Official';

  @override
  String get communityEdited => 'edited';

  @override
  String get communityLike => 'Like';

  @override
  String get communityUnlike => 'Remove like';

  @override
  String get communitySave => 'Save';

  @override
  String get communityUnsave => 'Remove from saved';

  @override
  String get communityComments => 'Comments';

  @override
  String communityCommentsCount(int n) {
    return 'Comments ($n)';
  }

  @override
  String get communityBullish => 'Bullish';

  @override
  String get communityBearish => 'Bearish';

  @override
  String get communityVoteBullish => 'Vote bullish';

  @override
  String get communityVoteBearish => 'Vote bearish';

  @override
  String get communityVideo => 'Video';

  @override
  String get communityWatchVideo => 'Watch the video';

  @override
  String get communityOpenImage => 'Open the image';

  @override
  String get communityUnknownAuthor => 'Member';

  @override
  String get communityMenu => 'More';

  @override
  String get communityReport => 'Report';

  @override
  String get communityDelete => 'Delete';

  @override
  String get communityDeleteTitle => 'Delete this post?';

  @override
  String get communityDeleted => 'Post deleted.';

  @override
  String get communityCommentPlaceholder => 'Write a comment';

  @override
  String get communityReplyPlaceholder => 'Write a reply';

  @override
  String get communitySend => 'Comment';

  @override
  String get communitySendReply => 'Reply';

  @override
  String get communityReply => 'Reply';

  @override
  String communityReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get communityCancelReply => 'Cancel reply';

  @override
  String get communityCommentDeleted => 'Comment deleted';

  @override
  String get communityCommentDeleteTitle => 'Delete this comment?';

  @override
  String get communityCommentDeleteBody =>
      'If it has replies, it stays in the thread as \"Comment deleted\".';

  @override
  String get communityEditComment => 'Edit comment';

  @override
  String get communitySaveChanges => 'Save changes';

  @override
  String get communityCommentTooLong =>
      'A comment holds at most 2,000 characters.';

  @override
  String get communityNoComments => 'No comments yet. Start the discussion.';

  @override
  String get communityReportPost => 'Report post';

  @override
  String get communityReportComment => 'Report comment';

  @override
  String get communityReportReason => 'Reason';

  @override
  String get communityReasonSpam => 'Spam';

  @override
  String get communityReasonScam => 'Scam or fraud';

  @override
  String get communityReasonAbuse => 'Abuse or harassment';

  @override
  String get communityReasonMisleading => 'Misleading information';

  @override
  String get communityReasonOther => 'Other';

  @override
  String get communityReportDetails => 'Details';

  @override
  String get communityReportDetailsHint =>
      'Required for Other, up to 500 characters';

  @override
  String get communityReportDetailsRequired =>
      'Describe the problem when you choose Other.';

  @override
  String get communityReportSubmit => 'Submit report';

  @override
  String get communityAlreadyReportedPost =>
      'You have already reported this post.';

  @override
  String get communityAlreadyReportedComment =>
      'You have already reported this comment.';

  @override
  String get communityLoadMore => 'Load more';

  @override
  String get composerNew => 'New post';

  @override
  String get composerEdit => 'Edit post';

  @override
  String get composerPublish => 'Publish';

  @override
  String get composerTitle => 'Title';

  @override
  String get composerTitleHint =>
      'Give your post a title (5 to 150 characters)';

  @override
  String get composerContent => 'What do you want to share?';

  @override
  String get composerCoins => 'Coins (up to 5)';

  @override
  String get composerAddCoin => 'Add a coin';

  @override
  String composerRemoveCoin(String coin) {
    return 'Remove $coin';
  }

  @override
  String get composerMarket => 'Market';

  @override
  String get composerNoMarket => 'None';

  @override
  String get composerStance => 'Your stance';

  @override
  String get composerNoStance => 'None';

  @override
  String get composerMediaHint =>
      'Up to 4 images (JPG, PNG, WEBP) or 1 video (MP4, WEBM).';

  @override
  String get composerAddImages => 'Add images';

  @override
  String get composerAddVideo => 'Add video';

  @override
  String composerUploading(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get composerRemove => 'Remove';

  @override
  String get composerFieldInvalid => 'Check this field.';

  @override
  String get composerSaved => 'Your changes are saved.';

  @override
  String get memberFollow => 'Follow';

  @override
  String get memberFollowingButton => 'Following';

  @override
  String memberBlock(String name) {
    return 'Block $name';
  }

  @override
  String get memberUnblock => 'Unblock';

  @override
  String memberBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get memberBlockBody =>
      'You will no longer see their posts and comments, and they will not see yours.';

  @override
  String memberBlocked(String name) {
    return '$name is blocked. You no longer see their posts and comments.';
  }

  @override
  String memberUnblocked(String name) {
    return '$name is no longer blocked.';
  }

  @override
  String memberJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get memberPosts => 'Posts';

  @override
  String get memberLikes => 'Likes received';

  @override
  String get memberFollowers => 'Followers';

  @override
  String get memberFollowing => 'Following';

  @override
  String get memberYou => 'You';

  @override
  String memberInfluence(String score) {
    return '$score Influence Score';
  }

  @override
  String memberDepth(String score) {
    return '$score Analytical Depth';
  }

  @override
  String get memberCoins => 'Coins they post about';

  @override
  String get memberTabPosts => 'Posts';

  @override
  String get memberTabComments => 'Comments';

  @override
  String get memberTabReactions => 'Reactions';

  @override
  String get memberEmptyPosts => 'No posts yet.';

  @override
  String get memberEmptyComments => 'No comments yet.';

  @override
  String get memberEmptyReactions => 'No reactions yet.';

  @override
  String memberCommentedOn(String title) {
    return 'Commented on $title';
  }

  @override
  String get memberBlockedList => 'Blocked members';

  @override
  String get memberNoPeople => 'No one here yet.';

  @override
  String get memberMore => 'More actions';

  @override
  String get memberMention => 'Mention a member';

  @override
  String get memberMentionSearch => 'Search members';

  @override
  String get memberMentionNone => 'No member matches.';

  @override
  String communityLikesCount(String n) {
    return '$n likes';
  }

  @override
  String communityCommentsShort(String n) {
    return '$n comments';
  }

  @override
  String aiStyleChip(String style, String risk) {
    return 'Style: $style · $risk';
  }

  @override
  String get aiStyleNotSet => 'Set your trading style';

  @override
  String get aiStyleHint =>
      'The assistant explains things for the way you trade.';

  @override
  String get aiStyleScalping => 'Scalping';

  @override
  String get aiStyleDay => 'Day trading';

  @override
  String get aiStyleSwing => 'Swing';

  @override
  String get aiStylePosition => 'Position';

  @override
  String get aiRiskConservative => 'Conservative';

  @override
  String get aiRiskBalanced => 'Balanced';

  @override
  String get aiRiskAggressive => 'Aggressive';

  @override
  String get aiPlaceholderGeneral => 'Ask anything about trading…';

  @override
  String get aiPlaceholderNoPair => 'Ask about a coin…';

  @override
  String aiPlaceholderPair(String symbol) {
    return 'Ask about $symbol…';
  }

  @override
  String get aiPlaceholderMine =>
      'Ask about your plan or your trading performance…';

  @override
  String get aiDisclaimer => 'For reference only, not investment advice.';

  @override
  String get aiSources => 'Sources';

  @override
  String get aiCopy => 'Copy';

  @override
  String get aiCopied => 'Answer copied.';

  @override
  String get aiYou => 'You';

  @override
  String get aiAssistant => 'Assistant';

  @override
  String get aiLoadOlder => 'Load earlier messages';

  @override
  String get aiDone => 'Done';

  @override
  String get planJournalEntry => 'Journal entry';

  @override
  String get planMarkPrice => 'Mark price';

  @override
  String get journalPair => 'Pair';

  @override
  String get planTabPositions => 'Positions';

  @override
  String get planTabActive => 'Active';

  @override
  String get planTabHistory => 'History';

  @override
  String get planTabJournal => 'Journal';

  @override
  String get planDrafts => 'Drafts';

  @override
  String get planEmpty => 'Nothing here yet.';

  @override
  String get planEmptyHint =>
      'Create a plan with the + button; it shows here once saved.';

  @override
  String get planHistoryExecuted => 'Executed';

  @override
  String get planHistoryCancelled => 'Cancelled · Expired';

  @override
  String get planPositionOpen => 'Open';

  @override
  String get planPositionClosed => 'Closed';

  @override
  String get planLong => 'LONG';

  @override
  String get planShort => 'SHORT';

  @override
  String get planEntry => 'Entry';

  @override
  String get planStopLoss => 'SL';

  @override
  String get planTakeProfit => 'TP';

  @override
  String get planDetailTitle => 'Trading plan';

  @override
  String get planSimulatedPosition => 'Simulated position';

  @override
  String get planInvalidTakeProfit =>
      'Invalidated: take profit reached before the entry';

  @override
  String get planInvalidStopLoss =>
      'Invalidated: stop loss reached before the entry';

  @override
  String get planInvalidPrice =>
      'Invalidated: the invalidation price was reached';

  @override
  String get planUnrealized => 'Unrealized P/L';

  @override
  String get planManageOnTrade => 'Manage on the trading screen';

  @override
  String get planUnrealizedHint =>
      'By the current price; fees and funding not included.';

  @override
  String get planNetPnl => 'Net P/L';

  @override
  String get planProvisional => 'provisional';

  @override
  String get planEntryFill => 'Entry fill';

  @override
  String get planQuantity => 'Quantity';

  @override
  String get planCurrentPrice => 'Current price';

  @override
  String get planLiquidation => 'Liquidation';

  @override
  String get planBreakeven => 'Breakeven';

  @override
  String get planExit => 'Exit';

  @override
  String get planExitTime => 'Exit time';

  @override
  String get planRealized => 'Realized P/L';

  @override
  String get planFees => 'Fees';

  @override
  String get planFunding => 'Funding';

  @override
  String get planEntryTime => 'Entry time';

  @override
  String get planCloseTakeProfit => 'Take profit';

  @override
  String get planCloseStopLoss => 'Stop loss';

  @override
  String get planCloseManual => 'Closed manually';

  @override
  String get planCloseLiquidation => 'Liquidation';

  @override
  String get planSeverityBlocking => 'BLOCKING';

  @override
  String get planSeverityWarning => 'WARNING';

  @override
  String get planSeverityInfo => 'INFO';

  @override
  String get planInputs => 'Plan inputs';

  @override
  String get planEntryType => 'Entry type';

  @override
  String get planCapital => 'Capital (USDT)';

  @override
  String get planRiskPercent => 'Risk per trade';

  @override
  String get planLeverage => 'Leverage';

  @override
  String get planTimeframe => 'Timeframe';

  @override
  String get planExpires => 'Expires';

  @override
  String get planNote => 'Note';

  @override
  String get planSnapshot => 'Calculation snapshot';

  @override
  String get planRiskAmount => 'Risk (USDT)';

  @override
  String get planRewardAmount => 'Reward (USDT)';

  @override
  String get planRiskReward => 'Risk/reward';

  @override
  String get planNetRiskReward => 'Risk/reward after fees';

  @override
  String get planSummaryRr => 'Risk : reward';

  @override
  String get planLossAtSl => 'Loss at stop';

  @override
  String get planNow => 'Now';

  @override
  String get planGridStop => 'Stop loss';

  @override
  String get planGridTake => 'Take profit';

  @override
  String get planGridMargin => 'Margin (USDT)';

  @override
  String planLadderLabel(String stop, String entry, String target, String now) {
    return 'Price ladder: stop loss $stop, entry $entry, take profit $target, last price $now';
  }

  @override
  String get planStatusHistory => 'Status history';

  @override
  String get planActivate => 'Activate';

  @override
  String get planCancel => 'Cancel plan';

  @override
  String get planKeep => 'Keep it';

  @override
  String get planSetLevels => 'Set SL/TP';

  @override
  String get planClosePosition => 'Close position';

  @override
  String get planConfirmClose => 'Confirm close';

  @override
  String get planClosed => 'Position closed.';

  @override
  String get planExitEstimate => 'Estimated exit price';

  @override
  String get planPriceResult => 'Price result';

  @override
  String get planEntryFeeLine => 'Entry fee';

  @override
  String get planExitFee => 'Exit fee (taker)';

  @override
  String get planNetEstimate => 'Estimated net P/L';

  @override
  String get planRuleLong =>
      'stop loss below the last price, take profit above it';

  @override
  String get planRuleShort =>
      'stop loss above the last price, take profit below it';

  @override
  String get planSave => 'Save';

  @override
  String get journalAll => 'All';

  @override
  String get journalAllTime => 'All time';

  @override
  String get journalApply => 'Apply';

  @override
  String get journalReset => 'Reset';

  @override
  String get journalWin => 'Win';

  @override
  String get journalLoss => 'Loss';

  @override
  String get journalBreakeven => 'Breakeven';

  @override
  String get journalTo => 'to';

  @override
  String get journalOpen => 'Open';

  @override
  String get journalClosed => 'Closed';

  @override
  String get journalSimulated => 'Simulated';

  @override
  String get journalManual => 'Manual';

  @override
  String get journalDemoOrder => 'Demo order';

  @override
  String get journalPeriod => 'Period';

  @override
  String get journalMarket => 'Market';

  @override
  String get journalSource => 'Source';

  @override
  String get journalResult => 'Result';

  @override
  String get journalStatus => 'Status';

  @override
  String get journalStrategy => 'Strategy';

  @override
  String get journalNoStrategy => 'No strategy';

  @override
  String get journalEmpty => 'No trades in this period.';

  @override
  String get journalEntryTitle => 'Trade';

  @override
  String get journalOpenPlan => 'Open its trading plan';

  @override
  String get journalReview => 'Review';

  @override
  String get journalReviewImageNote =>
      'This trade has a chart image; its review is edited on the web so the image is kept.';

  @override
  String get journalSetup => 'Setup description';

  @override
  String get journalLessons => 'Lessons learned';

  @override
  String get journalMistakes => 'Mistakes';

  @override
  String get journalImageFailed => 'The chart image could not be loaded.';

  @override
  String get journalImageOnWeb => 'Chart image on the web';

  @override
  String get journalImageTitle => 'Chart image';

  @override
  String get journalImageHint => 'One image: JPG, PNG or WEBP, up to 5 MB.';

  @override
  String get journalAddImage => 'Add chart image';

  @override
  String get journalReplaceImage => 'Replace image';

  @override
  String get journalRemoveImage => 'Remove image';

  @override
  String journalUploading(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get journalDelete => 'Delete';

  @override
  String get journalDeleteTitle => 'Delete this trade?';

  @override
  String get journalDeleteBody =>
      'This manual trade and its review are removed from your journal and statistics.';

  @override
  String get journalDeleted => 'Trade deleted.';

  @override
  String get manualTitle => 'Record a manual trade';

  @override
  String get manualEditTitle => 'Edit a manual trade';

  @override
  String get manualSubtitle =>
      'A trade made outside CryptoPilot, for your journal and statistics. Its P/L is worked out from the prices.';

  @override
  String get manualNotManual => 'Only a manual trade can be edited.';

  @override
  String get manualSectionInstrument => 'Instrument';

  @override
  String get manualSectionEntry => 'Entry';

  @override
  String get manualSectionExit => 'Exit (leave empty while the trade is open)';

  @override
  String get manualSectionCosts => 'Costs';

  @override
  String get manualChoosePair => 'Choose a pair';

  @override
  String get manualDirection => 'Direction';

  @override
  String get manualSpotLongOnly => 'Spot trades are long only.';

  @override
  String get manualEntryPrice => 'Entry price';

  @override
  String get manualExitPrice => 'Exit price';

  @override
  String get manualLeverageHint => 'Whole number, e.g. 5 for 5x.';

  @override
  String get manualExitHint => 'With the exit time, the trade is closed.';

  @override
  String get manualFeeHint =>
      'Every fee paid, in USDT; 0 when left empty on a closed trade.';

  @override
  String get manualFundingHint => 'In USDT: + received, - paid.';

  @override
  String get manualRecord => 'Record trade';

  @override
  String get manualSave => 'Save trade';

  @override
  String get manualTimeNotSet => 'Not set';

  @override
  String get manualClearTime => 'Clear the exit time';

  @override
  String get manualRuleSpotLong => 'a Spot trade can only be Long';

  @override
  String get manualRuleLong =>
      'stop loss below the entry price, take profit above it';

  @override
  String get manualRuleShort =>
      'stop loss above the entry price, take profit below it';

  @override
  String get manualDirectionLong => 'long';

  @override
  String get manualDirectionShort => 'short';

  @override
  String get manualErrEntryFuture => 'The entry time cannot be in the future.';

  @override
  String get manualErrExitOrder =>
      'The exit time must be after the entry time and not in the future.';

  @override
  String get manualErrUnknown => 'Choose one from the list.';

  @override
  String get journalRecordTrade => 'Record trade';

  @override
  String get journalEditTrade => 'Edit trade';

  @override
  String get perfTitle => 'Performance';

  @override
  String get perfSubtitle =>
      'Statistics of your closed trades, by day of exit (UTC+7).';

  @override
  String get perfOpenJournal => 'Journal';

  @override
  String get perfPeriod7d => '7D';

  @override
  String get perfPeriod30d => '30D';

  @override
  String get perfPeriod90d => '90D';

  @override
  String get perfPeriod1y => '1Y';

  @override
  String get perfPeriodCustom => 'Custom';

  @override
  String get perfFrom => 'From';

  @override
  String get perfTo => 'To (included)';

  @override
  String get perfErrPeriod => 'Choose a valid day.';

  @override
  String get perfMarketAll => 'All';

  @override
  String get perfSourcePlan => 'Plan';

  @override
  String get perfSourceAll => 'All sources';

  @override
  String get perfPairAll => 'All pairs';

  @override
  String get perfStrategyAll => 'All strategies';

  @override
  String get perfUnassigned => 'Unassigned';

  @override
  String get perfProvisionalHint =>
      'Funding of these trades may still arrive, so the totals can change.';

  @override
  String get perfTotalNetPnl => 'Total net P/L';

  @override
  String get perfNetNote => 'After fees and funding';

  @override
  String get perfTradesWinRate => 'Trades · win rate';

  @override
  String get perfProfitFactor => 'Profit factor';

  @override
  String get perfMaxDrawdown => 'Max drawdown';

  @override
  String get perfCosts => 'Fees · funding';

  @override
  String get perfAdvancedTitle => 'Advanced metrics';

  @override
  String get perfLockedList =>
      'The equity curve, the advanced metrics and the breakdowns by coin, strategy and market.';

  @override
  String get perfCurveTitle => 'Equity curve';

  @override
  String get perfCurveCumulative => 'Cumulative net P/L';

  @override
  String get perfCurveDrawdown => 'Drawdown';

  @override
  String get perfCurveDays =>
      'Each point is a day with an exit · days in UTC+7';

  @override
  String get perfAverageWin => 'Average win';

  @override
  String get perfAverageLoss => 'Average loss';

  @override
  String get perfPlannedRr => 'Average planned R:R';

  @override
  String get perfRealizedR => 'Average realized R';

  @override
  String get perfLargestWin => 'Largest win';

  @override
  String get perfLargestLoss => 'Largest loss';

  @override
  String get perfMaxLosses => 'Max consecutive losses';

  @override
  String get perfEntryDeviation => 'Average entry deviation';

  @override
  String get perfLateEntry => 'Cost of late entry';

  @override
  String get perfMae => 'Average MAE';

  @override
  String get perfMfe => 'Average MFE';

  @override
  String get perfBreakdownTitle => 'Breakdowns';

  @override
  String get perfByCoin => 'By coin';

  @override
  String get perfByStrategy => 'By strategy';

  @override
  String get perfByMarket => 'By market';

  @override
  String manualErrLeverage(String field, String max) {
    return '$field must be a whole number from 1 to $max.';
  }

  @override
  String manualErrNumber(String field) {
    return '$field must be a number.';
  }

  @override
  String manualErrPositive(String field) {
    return '$field must be greater than 0.';
  }

  @override
  String manualErrRange(String field) {
    return '$field is out of range.';
  }

  @override
  String perfProvisional(int count) {
    return 'Includes provisional trades: $count.';
  }

  @override
  String perfSplit(int wins, int losses, int breakeven) {
    return 'Wins $wins · Losses $losses · Breakeven $breakeven';
  }

  @override
  String perfFactorNote(String r, String rr) {
    return 'Average realized R $r · average planned R:R $rr';
  }

  @override
  String perfDrawdownNote(int count) {
    return 'Longest losing streak $count';
  }

  @override
  String perfFundingNote(String value) {
    return 'Funding $value (+ received, − paid)';
  }

  @override
  String perfCurveLabel(String value) {
    return 'Cumulative net P/L and drawdown per day, ending at $value USDT';
  }

  @override
  String perfTradesWithR(int count) {
    return '$count trades with a stop loss';
  }

  @override
  String perfRowLine(
    int trades,
    String split,
    String winRate,
    String factor,
    String r,
  ) {
    return '$trades trades · W/L/B $split · win $winRate · PF $factor · avg R $r';
  }

  @override
  String journalLastDays(int days) {
    return 'Last $days days';
  }

  @override
  String planLevelHistory(int count) {
    return 'Level changes ($count)';
  }

  @override
  String planWarnings(int count) {
    return 'Warnings ($count)';
  }

  @override
  String msg16(String direction, String rule) {
    return 'For $direction positions: $rule.';
  }

  @override
  String get msg18 =>
      'This plan has blocking warnings and cannot be activated.';

  @override
  String get msg19 => 'Trading plan activated.';

  @override
  String get msg20 => 'Cancel this trading plan? This action cannot be undone.';

  @override
  String msg21(String price, String pnl) {
    return 'Close this position at about $price? Estimated P/L: $pnl.';
  }

  @override
  String msg51(String deviation, String quantity, String rr) {
    return 'The price has moved ${deviation}R from your plan. New quantity $quantity, risk/reward $rr. Activate anyway?';
  }

  @override
  String msg52(String deviation, String max) {
    return 'The price has moved ${deviation}R from your plan, beyond the allowed ${max}R or past the take profit. The plan was not activated.';
  }

  @override
  String msg45(String pair) {
    return '$pair is already in your watchlist.';
  }

  @override
  String watchCount(int count, int limit) {
    return '$count / $limit pairs';
  }

  @override
  String watchCountNoLimit(int count) {
    return '$count pairs';
  }

  @override
  String get watchEmptyTitle => 'No pairs watched yet';

  @override
  String get watchEmptyBody =>
      'Add pairs to follow their price, setup score and alerts.';

  @override
  String get watchAddPair => 'Add pair';

  @override
  String get watchAdded => 'Added';

  @override
  String get watchAdd => 'Add';

  @override
  String get watchUnlabelled => 'Other';

  @override
  String watchScore(String score) {
    return 'Score $score';
  }

  @override
  String get watchScoreInsufficient => 'Score: insufficient data';

  @override
  String watchAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts',
      one: '1 alert',
      zero: 'No alerts',
    );
    return '$_temp0';
  }

  @override
  String get watchUnlisted => 'Not available now';

  @override
  String get watchEdit => 'Edit label and note';

  @override
  String get watchRemove => 'Remove';

  @override
  String get watchLabel => 'Label';

  @override
  String get watchNote => 'Note';

  @override
  String get watchSave => 'Save';

  @override
  String get watchSearchPairs => 'Search pair or coin';

  @override
  String get upgradeViewPlans => 'View plans';

  @override
  String get watchAddToWatchlist => 'Add to watchlist';

  @override
  String get watchWatching => 'Watching';

  @override
  String get watchReorder => 'Reorder';

  @override
  String get watchReorderHint => 'Drag ≡ to change the order';

  @override
  String get watchReorderDone => 'Done';

  @override
  String get watchReorderHandle => 'Drag to reorder';

  @override
  String get watchMoveUp => 'Move up';

  @override
  String get watchMoveDown => 'Move down';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get alertsNew => 'New alert';

  @override
  String get alertCreate => 'Create alert';

  @override
  String get alertEdit => 'Edit alert';

  @override
  String get alertsAll => 'All';

  @override
  String get alertStatusACTIVE => 'Active';

  @override
  String get alertStatusPAUSED => 'Paused';

  @override
  String get alertStatusTRIGGERED => 'Triggered';

  @override
  String get alertStatusEXPIRED => 'Expired';

  @override
  String get alertTypeAll => 'All types';

  @override
  String get alertTypePRICE => 'Price';

  @override
  String get alertTypeINDICATOR => 'Indicator';

  @override
  String get alertsEmpty => 'No alerts yet.';

  @override
  String get alertsEmptyBody => 'Create one from a pair in Markets, or here.';

  @override
  String get alertsEmptyFiltered => 'No alerts match these filters.';

  @override
  String alertTriggerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Triggered $count×',
      one: 'Triggered once',
      zero: 'Never triggered',
    );
    return '$_temp0';
  }

  @override
  String alertLastTriggered(String time) {
    return 'last $time';
  }

  @override
  String alertExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get alertNoExpiry => 'No expiry';

  @override
  String get alertPause => 'Pause';

  @override
  String get alertResume => 'Resume';

  @override
  String get alertDelete => 'Delete';

  @override
  String get alertDeleteTitle => 'Delete alert';

  @override
  String alertDeleteConfirm(String condition, String pair) {
    return 'Delete the $condition alert on $pair? This cannot be undone.';
  }

  @override
  String get alertDeleted => 'Alert deleted.';

  @override
  String get alertPaused => 'Alert paused.';

  @override
  String get alertResumed => 'Alert resumed.';

  @override
  String get alertResumeExpired =>
      'This alert has expired. Edit it to set a new expiry.';

  @override
  String get alertIndicatorRSI_14 => 'RSI (14)';

  @override
  String get alertIndicatorMACD_CROSS => 'MACD cross';

  @override
  String get alertIndicatorEMA_CROSS => 'EMA 20 / EMA 50 cross';

  @override
  String get alertIndicatorFUNDING_RATE => 'Funding rate';

  @override
  String get alertIndicatorOPEN_INTEREST_CHANGE => 'Open interest change (1h)';

  @override
  String get alertConditionCROSS_ABOVE => 'Crosses above';

  @override
  String get alertConditionCROSS_BELOW => 'Crosses below';

  @override
  String get alertConditionGREATER_THAN => 'Greater than';

  @override
  String get alertConditionLESS_THAN => 'Less than';

  @override
  String get alertCrossMACD_ABOVE => 'MACD crosses above signal';

  @override
  String get alertCrossMACD_BELOW => 'MACD crosses below signal';

  @override
  String get alertCrossEMA_ABOVE => 'EMA 20 crosses above EMA 50';

  @override
  String get alertCrossEMA_BELOW => 'EMA 20 crosses below EMA 50';

  @override
  String get alertModeONCE => 'Once';

  @override
  String get alertModeONCE_PER_BAR => 'Once per bar';

  @override
  String get alertModeEVERY_TIME => 'Every time';

  @override
  String get alertModeHint =>
      'Once stops after the first trigger; once per bar triggers at most once per candle (1h for price); every time waits for the cooldown.';

  @override
  String get alertPairField => 'Pair';

  @override
  String get alertPairSearch => 'Search pair or coin';

  @override
  String get alertAddsToWatchlist =>
      'This pair is added to your watchlist with the alert.';

  @override
  String get alertMarketField => 'Market';

  @override
  String get alertTypeField => 'Alert type';

  @override
  String get alertIndicatorField => 'Indicator';

  @override
  String get alertTimeframeField => 'Timeframe';

  @override
  String get alertConditionField => 'Condition';

  @override
  String get alertPriceField => 'Target price';

  @override
  String get alertPriceHint => 'Rounded to the pair’s tick size.';

  @override
  String get alertRsiField => 'RSI level';

  @override
  String get alertPercentField => 'Change over 1 hour (%)';

  @override
  String get alertFundingField => 'Funding rate (%)';

  @override
  String alertLastPrice(String price) {
    return 'Last $price';
  }

  @override
  String alertMarkPrice(String price) {
    return 'Mark $price';
  }

  @override
  String get alertTriggerField => 'Trigger';

  @override
  String get alertCooldownField => 'Cooldown (minutes)';

  @override
  String get alertChannelsField => 'Channels';

  @override
  String get alertInApp => 'In-app (always on)';

  @override
  String get alertEmail => 'Email';

  @override
  String get alertPush => 'Push';

  @override
  String get alertExpiryField => 'Expiry';

  @override
  String alertExpiryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get alertExpiryKeep => 'Keep current';

  @override
  String get alertSave => 'Save alert';

  @override
  String get alertNotListed =>
      'This pair is not listed on the selected market.';

  @override
  String get alertFuturesOnly =>
      'Funding rate and open interest alerts are on Futures only.';

  @override
  String alertErrPositive(String field) {
    return '$field must be greater than 0.';
  }

  @override
  String alertErrCooldown(String field) {
    return '$field must be at least 1 minute.';
  }

  @override
  String get alertErrExpiry =>
      'The expiry must be in the future and within 90 days.';

  @override
  String alertErrNumber(String field) {
    return '$field must be a number.';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsAll => 'All';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get notificationsMarkAll => 'Mark all as read';

  @override
  String get notificationsAllRead => 'All notifications marked as read.';

  @override
  String get notificationsEmpty => 'No notifications yet.';

  @override
  String get notificationsEmptyUnread => 'You\'re all caught up.';

  @override
  String get notificationsView => 'View';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String get notificationAgeNow => 'now';

  @override
  String notificationAgeMinutes(int n) {
    return '${n}m ago';
  }

  @override
  String notificationAgeHours(int n) {
    return '${n}h ago';
  }

  @override
  String notificationAgeDays(int n) {
    return '${n}d ago';
  }

  @override
  String get homeSearch => 'Search pairs';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeWatchlist => 'Watchlist';

  @override
  String get homeWatchlistEmpty => 'No pairs watched yet.';

  @override
  String get homePlans => 'Plans and positions';

  @override
  String get homePlansActive => 'Active';

  @override
  String homePlansActiveCount(int count) {
    return 'Active ($count)';
  }

  @override
  String get homePlansExecuted => 'Executed';

  @override
  String homeOpenPositions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open positions',
      one: '1 open position',
      zero: 'No open positions',
    );
    return '$_temp0';
  }

  @override
  String homeOpenPositionsMore(int count) {
    return '$count+ open positions';
  }

  @override
  String get homePlansEmptyActive => 'No active plans.';

  @override
  String get homePlansEmptyExecuted => 'No executed plans.';

  @override
  String homePlanLevels(String entry, String stop, String target) {
    return 'Entry $entry · SL $stop · TP $target';
  }

  @override
  String get homeDirectionLong => 'Long';

  @override
  String get homeDirectionShort => 'Short';

  @override
  String get homePositionOpen => 'Position open';

  @override
  String get homePositionClosed => 'Position closed';

  @override
  String get planCreate => 'New plan';

  @override
  String get planEdit => 'Edit plan';

  @override
  String get homeCreatePlan => 'Create a plan';

  @override
  String get planFormCreateTitle => 'New trading plan';

  @override
  String get planFormBackToPlan => 'Back to plan';

  @override
  String get planFormSectionPair => 'Pair and market';

  @override
  String get planFormSectionEntry => 'Entry';

  @override
  String get planFormSectionExits => 'Exits';

  @override
  String get planFormSectionValidity => 'Validity';

  @override
  String get planFormSectionSizing => 'Sizing';

  @override
  String get planFormSectionExpiry => 'Expiry and note';

  @override
  String get planFormPair => 'Pair';

  @override
  String get planFormChoosePair => 'Choose a pair';

  @override
  String get planFormSearchPair => 'Search a coin';

  @override
  String get planFormNoPairs =>
      'No pair is enabled on this market, so no plan can be created on it.';

  @override
  String get planFormMarket => 'Market';

  @override
  String get planFormDirection => 'Direction';

  @override
  String get planFormSpotLongOnly => 'Spot plans are long only.';

  @override
  String get planFormTimeframe => 'Analysis timeframe';

  @override
  String get planFormTimeframeStyle => 'Your trading style’s default';

  @override
  String get planFormTimeframeHint =>
      'The timeframe the plan is analysed on. The setup score uses your style’s own timeframe.';

  @override
  String get planFormEntryLimit => 'Limit';

  @override
  String get planFormEntryMarket => 'Market';

  @override
  String get planFormEntryStop => 'Stop';

  @override
  String get planFormEntryPrice => 'Entry price';

  @override
  String get planFormStopPrice => 'Stop price';

  @override
  String get planFormStopHint =>
      'Enters at market once the price reaches this level: above the current price for a long, below it for a short. It fills at the stop price, or worse when the price gaps past it.';

  @override
  String get planFormMarketPrice => 'Current last price';

  @override
  String get planFormMarketNote =>
      'A market entry uses the current last price; it is shown in the risk panel.';

  @override
  String get planFormExpectedFill => 'Estimated fill (with slippage)';

  @override
  String get planFormExpectedFillNote =>
      'The current price moved by the configured slippage; the position is sized on it. The order fills on your demo account at the market price then, which may differ.';

  @override
  String get planFormInvalidation => 'Invalidation price (optional)';

  @override
  String get planFormInvalidationName => 'Invalidation price';

  @override
  String get planFormInvalidationHint =>
      'If the price reaches it before the entry, the plan becomes invalid. Set it beyond the current price, on the far side from the entry.';

  @override
  String get planFormInvalidationMarket =>
      'A market entry has no invalidation price.';

  @override
  String get planFormDeviation => 'Max entry deviation (R, optional)';

  @override
  String get planFormDeviationName => 'Max entry deviation';

  @override
  String get planFormDeviationHint =>
      'Your own limit on a worse market entry, above 0 and up to 0.75 R. Leave empty for 0.75 R.';

  @override
  String get planFormCapital => 'Account capital';

  @override
  String get planFormCapitalHint =>
      'Your default capital from Profile & Settings; every plan is sized on it.';

  @override
  String get planFormCapitalMissing =>
      'Set a default capital in Profile & Settings first: every plan is sized on it.';

  @override
  String get planFormCapitalSet => 'Set it in Profile & Settings';

  @override
  String get planFormCapitalChange => 'Change in Profile & Settings';

  @override
  String get planFormRisk => 'Risk per trade (%)';

  @override
  String get planFormRiskHint =>
      'From 0.1 to 10 %. Leave empty to use your default.';

  @override
  String get planFormLeverageHint =>
      'A whole number from 1 to the maximum for the position size. Empty uses 1x.';

  @override
  String get planFormMargin => 'Margin mode';

  @override
  String get planFormIsolated => 'Isolated';

  @override
  String get planFormIsolatedHint =>
      'Plans use isolated margin: the margin of this position alone can be lost.';

  @override
  String get planFormExpiry => 'Expiry (optional)';

  @override
  String get planFormExpiryHint =>
      'Leave empty for 7 days on a limit or stop entry.';

  @override
  String get planFormExpiryNone => 'Not set';

  @override
  String get planFormExpiryClear => 'Clear the expiry';

  @override
  String get planFormNoteHint => 'Up to 1000 characters.';

  @override
  String get planFormRiskTitle => 'Risk calculation';

  @override
  String get planFormRiskUpdating => 'Updating…';

  @override
  String get planFormRiskIdle =>
      'Fill in the fields to see the risk calculation.';

  @override
  String get planFormRiskStale =>
      'Fix the highlighted fields; the last calculation is shown.';

  @override
  String get planFormRiskQuantity =>
      'The risk budget buys less than the pair’s minimum quantity.';

  @override
  String get planFormRiskNotional =>
      'The position is outside the pair’s notional limits (minimum notional or the largest leverage bracket).';

  @override
  String get planFormPriceUnavailable =>
      'The current price is not available. Try again in a moment.';

  @override
  String get planFormNotional => 'Notional (USDT)';

  @override
  String get planFormMaintenance => 'Maintenance margin rate';

  @override
  String get planFormCostsTitle => 'Fees and slippage (est.)';

  @override
  String get planFormEntryFee => 'Entry fee (USDT)';

  @override
  String get planFormSlExitFee => 'Exit fee at stop loss (USDT)';

  @override
  String get planFormTpExitFee => 'Exit fee at take profit (USDT)';

  @override
  String get planFormSlippage => 'Slippage (USDT)';

  @override
  String get planFormFeeShare => 'Share of the risk';

  @override
  String get planFormCostsNote =>
      'The real loss and the reward / risk after fees include the fees of the entry and of the exit at the stop loss (or the take profit) and the configured slippage. Funding and the liquidation fee are not included.';

  @override
  String get planFormWarningsTitle => 'Warnings';

  @override
  String get planFormNoWarnings => 'No warnings for this plan.';

  @override
  String get planFormBlockedHint =>
      'Resolve the blocking warnings by editing the plan.';

  @override
  String get planFormSaveDraft => 'Save as draft';

  @override
  String get planFormSaveActivate => 'Save and activate';

  @override
  String get planFormFuturesMarginNote =>
      'Activating sets this pair to isolated margin at the plan’s leverage on your demo account.';

  @override
  String get planFormDeviationTitle => 'The entry has moved';

  @override
  String get planFormDeviationActivate => 'Activate anyway';

  @override
  String get planFormDeviationLimit => 'Your deviation limit';

  @override
  String get planFormDeviationRiskKept =>
      'The risk stays the one you planned: the quantity is re-sized to the new price.';

  @override
  String get planFormDeviationPastTarget =>
      'The price has reached your take profit since the plan was saved. The plan was not activated.';

  @override
  String get planFormErrLeverageMax =>
      'Leverage is above the maximum for this position size, or the pair has no leverage brackets yet.';

  @override
  String get planFormErrFuture => 'The expiry must be in the future.';

  @override
  String get planFormRuleLong => 'stop loss < entry price < take profit';

  @override
  String get planFormRuleShort => 'take profit < entry price < stop loss';

  @override
  String get planFormRuleLevelsLong =>
      'stop loss < entry price < take profit, with neither level already reached by the current price';

  @override
  String get planFormRuleLevelsShort =>
      'take profit < entry price < stop loss, with neither level already reached by the current price';

  @override
  String get planFormRuleInvalidation =>
      'the invalidation price must lie beyond the current price, on the far side from the entry';

  @override
  String get planFormRuleStopLong =>
      'a stop entry must be above the current price; it has been reached, so use a market entry';

  @override
  String get planFormRuleStopShort =>
      'a stop entry must be below the current price; it has been reached, so use a market entry';

  @override
  String get planFormDirectionLong => 'long';

  @override
  String get planFormDirectionShort => 'short';

  @override
  String planFormEditTitle(String pair) {
    return 'Edit plan $pair';
  }

  @override
  String planFormNotEditable(String status) {
    return 'Only draft plans can be edited. This plan is $status.';
  }

  @override
  String planFormCapitalValue(String amount) {
    return '$amount USDT';
  }

  @override
  String planFormFeeShareValue(String share) {
    return 'Fees and slippage are $share% of the risk';
  }

  @override
  String planFormDeviationValue(String value) {
    return '$value R';
  }

  @override
  String planFormErrNumber(String field) {
    return '$field must be a number.';
  }

  @override
  String planFormErrPositive(String field) {
    return '$field must be greater than 0.';
  }

  @override
  String planFormErrLeverage(String field) {
    return '$field must be a whole number of at least 1.';
  }

  @override
  String planFormErrTooLong(String field, String max) {
    return '$field can be at most $max characters.';
  }

  @override
  String planFormErrDeviation(String field, String max) {
    return '$field must be above 0 and at most $max R.';
  }

  @override
  String get planStatusDraft => 'Draft';

  @override
  String get planStatusActive => 'Active';

  @override
  String get planStatusExecuted => 'Executed';

  @override
  String get planStatusCancelled => 'Cancelled';

  @override
  String get planStatusExpired => 'Expired';

  @override
  String get planStatusInvalidated => 'Invalidated';

  @override
  String get homePerformance => 'Performance';

  @override
  String get homePerformanceTrades => 'Trades';

  @override
  String get homePerformanceWinRate => 'Win rate';

  @override
  String get homePerformanceNetPnl => 'Net P/L (USDT)';

  @override
  String get homePerformanceEmpty => 'No closed trades yet.';

  @override
  String get homePerformanceUnavailable => 'Performance is not available yet.';

  @override
  String get homeNews => 'Latest news';

  @override
  String get homeNewsEmpty => 'No news in the last 7 days.';

  @override
  String get newsBullish => 'Bullish';

  @override
  String get newsNeutral => 'Neutral';

  @override
  String get newsBearish => 'Bearish';

  @override
  String get homeAcademy => 'Academy';

  @override
  String homeAcademyPath(int done, int total) {
    return 'Beginner path $done/$total';
  }

  @override
  String get homeAcademyStart => 'Learn crypto step by step';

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
  String get navTrade => 'Trade';

  @override
  String get navAssets => 'Assets';

  @override
  String get paperDemoBanner =>
      'Demo · virtual funds. Orders never reach an exchange.';

  @override
  String get tradeSpot => 'Spot';

  @override
  String get tradeFutures => 'Futures';

  @override
  String get tradeChoosePair => 'Choose a pair';

  @override
  String get tradeBuy => 'Buy';

  @override
  String get tradeSell => 'Sell';

  @override
  String tradeBuyAsset(String asset) {
    return 'Buy $asset';
  }

  @override
  String tradeSellAsset(String asset) {
    return 'Sell $asset';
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
  String get tradeTrailing => 'Trailing % (optional)';

  @override
  String get tradePendingPrice => 'Then the other way at';

  @override
  String get tradeTifGtc => 'GTC · good till cancelled';

  @override
  String get tradeTifIoc => 'IOC · fill now, cancel the rest';

  @override
  String get tradeTifFok => 'FOK · fill all now or cancel';

  @override
  String get tradePrice => 'Price';

  @override
  String get tradeAmount => 'Amount';

  @override
  String get tradeTotal => 'Total';

  @override
  String get tradeStop => 'Stop';

  @override
  String get tradeTakeProfit => 'Take profit';

  @override
  String get tradeStopLoss => 'Stop loss';

  @override
  String get tradeStopLimit => 'Stop limit (optional)';

  @override
  String get tradeByAmount => 'By amount';

  @override
  String get tradeByTotal => 'By total';

  @override
  String tradeAvailable(String amount, String asset) {
    return 'Avbl $amount $asset';
  }

  @override
  String get tradeConfirmTitle => 'Confirm the demo order';

  @override
  String get tradeConfirm => 'Confirm';

  @override
  String get tradePlaced => 'Demo order placed.';

  @override
  String tradeOpenOrders(int count) {
    return 'Open orders ($count)';
  }

  @override
  String get tradeMarketTrades => 'Market trades';

  @override
  String get tradeCancel => 'Cancel';

  @override
  String get tradeCancelAll => 'Cancel all';

  @override
  String get tradeCanceled => 'Order canceled.';

  @override
  String get tradeNoOpenOrders => 'No open orders on this pair.';

  @override
  String get tradeNoTrades => 'No trades yet.';

  @override
  String tradeTick(String size) {
    return 'Tick $size';
  }

  @override
  String get tradeBookPrice => 'Price';

  @override
  String get tradeBookAmount => 'Amount';

  @override
  String get accountConfirmOrders => 'Confirm demo orders before they go';

  @override
  String get paperErrRequired => 'Required.';

  @override
  String get paperErrPositive => 'Enter a number above 0.';

  @override
  String paperErrStep(String limit) {
    return 'Enter a multiple of $limit.';
  }

  @override
  String paperErrAtLeast(String limit) {
    return 'Enter at least $limit.';
  }

  @override
  String paperErrAtMost(String limit) {
    return 'Enter at most $limit.';
  }

  @override
  String paperErrMinNotional(String limit, String asset) {
    return 'The order value must be at least $limit $asset.';
  }

  @override
  String paperErrMaxNotional(String limit, String asset) {
    return 'The order value must be at most $limit $asset.';
  }

  @override
  String paperErrPercentBelow(String limit) {
    return 'Too far below the last price: enter at least $limit.';
  }

  @override
  String paperErrPercentAbove(String limit) {
    return 'Too far above the last price: enter at most $limit.';
  }

  @override
  String get paperErrStopSide => 'The stop is on the wrong side of the price.';

  @override
  String get paperErrTakeProfitSide =>
      'The take profit is on the wrong side of the price.';

  @override
  String get paperErrInsufficient =>
      'Not enough available balance for this order.';

  @override
  String get paperErrNotOpen => 'This order is no longer open.';

  @override
  String get paperErrWouldTake => 'A maker-only order would trade at once.';

  @override
  String get paperErrWouldTrigger =>
      'The stop is already met at the last price.';

  @override
  String paperErrTooManyOrders(String limit) {
    return 'Too many open orders on this pair (at most $limit).';
  }

  @override
  String paperErrTooManyStops(String limit) {
    return 'Too many open stops on this pair (at most $limit).';
  }

  @override
  String get paperErrNotValued =>
      'This pair cannot be valued in USDT right now.';

  @override
  String get assetsTotal => 'Estimated total';

  @override
  String assetsUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get assetsHidden => '••••••';

  @override
  String get assetsShowBalances => 'Show balances';

  @override
  String get assetsHideBalances => 'Hide balances';

  @override
  String get assetsSpot => 'Spot wallet';

  @override
  String get assetsFutures => 'Futures wallet';

  @override
  String get assetsHideSmall => 'Hide coins under 1 USDT';

  @override
  String get assetsIncomplete =>
      'Some coins have no price now and are left out of the total.';

  @override
  String assetsFree(String amount) {
    return 'Available $amount';
  }

  @override
  String assetsLocked(String amount) {
    return 'In orders $amount';
  }

  @override
  String get assetsNoCoins => 'No coins to show.';

  @override
  String get assetsTransfer => 'Transfer';

  @override
  String get assetsHistory => 'History';

  @override
  String get assetsTradeDemo => 'Trade (demo)';

  @override
  String get assetsSevenDay => '7-day change';

  @override
  String get assetsActionTrade => 'Trade';

  @override
  String get assetsActionPnl => 'PnL';

  @override
  String assetsApprox(String amount) {
    return '≈ $amount USDT';
  }

  @override
  String get assetsEquity => 'Equity';

  @override
  String assetsEquityDays(int days) {
    return '${days}D';
  }

  @override
  String assetsEquityChart(int days) {
    return 'Demo account equity, last $days days';
  }

  @override
  String get assetsEquityEmpty =>
      'The equity history starts after the first day.';

  @override
  String assetsCoinPnl(String cost, String pnl) {
    return 'Avg cost $cost · PnL $pnl';
  }

  @override
  String assetsSpotUpnl(String amount) {
    return 'Spot unrealized PnL $amount USDT';
  }

  @override
  String get assetsPnlIncomplete =>
      'Some coins have no cost or price yet; the totals leave them out.';

  @override
  String get assetsFuturesPnl => 'Unrealized PnL';

  @override
  String get assetsFuturesMargin => 'Margin balance';

  @override
  String get assetsFuturesAvailable => 'Available';

  @override
  String get transferTitle => 'Transfer USDT';

  @override
  String transferFrom(String wallet) {
    return 'From $wallet';
  }

  @override
  String transferTo(String wallet) {
    return 'To $wallet';
  }

  @override
  String get transferSwap => 'Swap';

  @override
  String get transferAmount => 'Amount (USDT)';

  @override
  String get transferMax => 'Max';

  @override
  String get transferSend => 'Transfer';

  @override
  String get transferDone => 'Transferred.';

  @override
  String get transferOver => 'More than the wallet holds.';

  @override
  String get transferTooPrecise => 'At most 8 decimals.';

  @override
  String get transferOverFutures =>
      'More than can leave Futures: margin in use and unrealized profit stay.';

  @override
  String get historyOrders => 'Orders';

  @override
  String get historyFills => 'Fills';

  @override
  String get historyLedger => 'Ledger';

  @override
  String get historyLedgerInitialGrant => 'Initial grant';

  @override
  String get historyLedgerTrade => 'Trade';

  @override
  String get historyLedgerFee => 'Fee';

  @override
  String get historyLedgerRealizedPnl => 'Realized P/L';

  @override
  String get historyLedgerFundingFee => 'Funding fee';

  @override
  String get historyLedgerTransfer => 'Transfer';

  @override
  String get historyLedgerLiquidationFee => 'Liquidation fee';

  @override
  String get historyLedgerInsuranceCover => 'Insurance fund cover';

  @override
  String get historyLedgerReset => 'Wallet reset';

  @override
  String get historyTransfers => 'Transfers';

  @override
  String get futHistPositions => 'Positions';

  @override
  String get futHistIncome => 'Income';

  @override
  String get futHistConditional => 'Conditional';

  @override
  String get futHistLiquidations => 'Liquidations';

  @override
  String get futHistMargin => 'Margin';

  @override
  String get futHistAllPairs => 'All pairs';

  @override
  String get futHistAdded => 'Added';

  @override
  String get futHistReduced => 'Reduced';

  @override
  String futHistClosed(String quantity) {
    return 'Closed $quantity';
  }

  @override
  String get historyAll => 'All';

  @override
  String get historyDay => '1D';

  @override
  String get historyWeek => '1W';

  @override
  String get historyMonth => '1M';

  @override
  String get historyQuarter => '3M';

  @override
  String get historyEmpty => 'Nothing in this period.';

  @override
  String get historyAllStatuses => 'Any status';

  @override
  String get historyAllTypes => 'Any type';

  @override
  String get orderStatusNew => 'Open';

  @override
  String get orderStatusPendingNew => 'Pending';

  @override
  String get orderStatusPartiallyFilled => 'Partially filled';

  @override
  String get orderStatusFilled => 'Filled';

  @override
  String get orderStatusCanceled => 'Cancelled';

  @override
  String get orderStatusExpired => 'Expired';

  @override
  String get orderStatusRejected => 'Rejected';

  @override
  String get orderTypeLimitMaker => 'Limit maker';

  @override
  String get orderTypeStopLoss => 'Stop loss';

  @override
  String get orderTypeStopLossLimit => 'Stop limit';

  @override
  String get orderTypeTakeProfit => 'Take profit';

  @override
  String get orderTypeTakeProfitLimit => 'Take profit limit';

  @override
  String get orderReasonOcoOtherExecuted =>
      'The other order of the OCO executed.';

  @override
  String get orderReasonPairNotTrading =>
      'Cancelled: the pair stopped trading on the exchange.';

  @override
  String get orderReasonNotFillableOnArrival =>
      'It could not fill when it arrived, so it expired.';

  @override
  String get orderReasonPostOnlyWouldTake =>
      'Post only: at its price it would have filled at once as a taker.';

  @override
  String get orderReasonInsufficientBalance =>
      'Not enough available balance when it was to be placed.';

  @override
  String get orderReasonDepthExhausted =>
      'Part of it filled beyond the visible order book, at its last price.';

  @override
  String get homeDemo => 'Demo account';

  @override
  String homeDemoToday(String pnl) {
    return 'Today $pnl';
  }

  @override
  String get homeDemoStart => 'Practise trading with virtual funds';

  @override
  String tradeFilled(
    String side,
    String quantity,
    String symbol,
    String price,
  ) {
    return 'Demo fill: $side $quantity $symbol at $price';
  }

  @override
  String get paperErrInsufficientMargin =>
      'Not enough available margin for this order.';

  @override
  String get paperErrReduceOnly =>
      'A reduce-only order cannot open or grow a position.';

  @override
  String get paperErrMaxPosition =>
      'This position is larger than the leverage allows. Lower the leverage or the size.';

  @override
  String get paperErrLeverageMargin =>
      'The leverage cannot change with the margin this position holds.';

  @override
  String get paperErrMarginTypeLocked =>
      'The margin mode cannot change while a position or an order is open.';

  @override
  String get paperErrPositionModeLocked =>
      'Close every Futures position and cancel every order to change the position mode.';

  @override
  String get futModeOneWay => 'One-way';

  @override
  String get futModeHedge => 'Hedge';

  @override
  String get futModeTitle => 'Position mode';

  @override
  String get futModeOneWayHint => 'One position per pair, Long or Short.';

  @override
  String get futModeHedgeHint =>
      'A Long and a Short position per pair at once.';

  @override
  String get futOpen => 'Open';

  @override
  String get futCloseTab => 'Close';

  @override
  String get futCloseLong => 'Close Long';

  @override
  String get futCloseShort => 'Close Short';

  @override
  String get paperErrInLiquidation =>
      'The account is being liquidated. Try again in a moment.';

  @override
  String get paperErrPositionMargin =>
      'The margin cannot change by that amount.';

  @override
  String get futBuyLong => 'Buy / Long';

  @override
  String get futSellShort => 'Sell / Short';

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
    return 'Leverage (max ${max}x)';
  }

  @override
  String get futMarginTitle => 'Margin mode';

  @override
  String get futSave => 'Save';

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
  String get futActivation => 'Activation price (optional)';

  @override
  String get futErrCallback => 'Enter 0.1 to 20.';

  @override
  String get futTifGtx => 'GTX · post-only';

  @override
  String get futTifGtd => 'GTD · good till a date';

  @override
  String get futGtdHour => '1 hour';

  @override
  String get futGtdDay => '1 day';

  @override
  String get futGtdWeek => '7 days';

  @override
  String get futAmend => 'Edit';

  @override
  String get calcOpen => 'Calculator';

  @override
  String calcTitle(String symbol) {
    return '$symbol calculator';
  }

  @override
  String get calcPnl => 'PnL';

  @override
  String get calcTarget => 'Target price';

  @override
  String get calcLiquidation => 'Liquidation price';

  @override
  String get calcMaxOpen => 'Max open';

  @override
  String get calcOpenPrice => 'Open price';

  @override
  String get calcEntry => 'Entry price';

  @override
  String get calcExit => 'Exit price';

  @override
  String get calcRoe => 'ROE % (negative for a loss)';

  @override
  String get calcWallet => 'Wallet balance (USDT)';

  @override
  String get calcWalletIsolated => 'Isolated margin (USDT, optional)';

  @override
  String get calcAddLot => 'Add a part';

  @override
  String get calcRemoveLot => 'Remove this part';

  @override
  String get calcLotsMissing => 'Enter at least one price and quantity.';

  @override
  String get calcCalculate => 'Calculate';

  @override
  String get calcInitialMargin => 'Initial margin';

  @override
  String get calcPnlResult => 'PnL (USDT)';

  @override
  String get calcRoeResult => 'ROE';

  @override
  String get calcTargetResult => 'Target price';

  @override
  String get calcLiquidationResult => 'Liquidation price';

  @override
  String get calcMaxQuantity => 'Max quantity';

  @override
  String get calcMaxNotional => 'Max value (USDT)';

  @override
  String get calcOpenPriceResult => 'Average open price';

  @override
  String get calcTotalQuantity => 'Total quantity';

  @override
  String get futAmendTitle => 'Edit the demo order';

  @override
  String get futTrigger => 'Trigger price';

  @override
  String get futSize => 'Size';

  @override
  String futSizeCoin(String asset) {
    return '$asset';
  }

  @override
  String get futSizeUsdt => 'USDT';

  @override
  String get futMark => 'Mark';

  @override
  String get futLast => 'Last';

  @override
  String get futReduceOnly => 'Reduce-only';

  @override
  String get futTpSl => 'TP/SL';

  @override
  String futAvailable(String amount) {
    return 'Avbl $amount USDT';
  }

  @override
  String futCost(String amount) {
    return 'Cost $amount USDT';
  }

  @override
  String futLiq(String price) {
    return 'Est. liq. price $price';
  }

  @override
  String get futConfirmTitle => 'Confirm the demo order';

  @override
  String get futBlocked => 'This order cannot go: fix what is marked.';

  @override
  String futPositions(int count) {
    return 'Positions ($count)';
  }

  @override
  String futOrders(int count) {
    return 'Open orders ($count)';
  }

  @override
  String get futNoPositions => 'No open positions.';

  @override
  String get futNoOrders => 'No open orders.';

  @override
  String get futLong => 'Long';

  @override
  String get futShort => 'Short';

  @override
  String futEntry(String price) {
    return 'Entry $price';
  }

  @override
  String futMarkPrice(String price) {
    return 'Mark $price';
  }

  @override
  String futLiqShort(String price) {
    return 'Liq. $price';
  }

  @override
  String futPnl(String amount) {
    return 'PnL $amount';
  }

  @override
  String get futClose => 'Close';

  @override
  String get futMarketClose => 'Market close';

  @override
  String get futCloseAll => 'Close all';

  @override
  String futCostMax(String cost, String max) {
    return 'Cost $cost · Max $max';
  }

  @override
  String futCostOnly(String cost) {
    return 'Cost $cost';
  }

  @override
  String futMaxOnly(String max) {
    return 'Max $max';
  }

  @override
  String get futStepUp => 'One step up';

  @override
  String get futStepDown => 'One step down';

  @override
  String futTpSlLine(String tp, String sl) {
    return 'TP $tp · SL $sl';
  }

  @override
  String get futWarnInsufficientMargin => 'Insufficient margin';

  @override
  String get futWarnSlBeyondLiquidation => 'Stop loss past liquidation';

  @override
  String get futWarnHighLeverage => 'High leverage';

  @override
  String get futWarnOversizedPosition => 'Oversized position';

  @override
  String get futWarnLowRr => 'Low reward to risk';

  @override
  String get futWarnHighFundingRate => 'High funding rate';

  @override
  String get futWarnWideStopLoss => 'Wide stop loss';

  @override
  String get futCloseAllAsk => 'Close every demo position at market?';

  @override
  String futMarketCloseAsk(String symbol) {
    return 'Close the whole $symbol demo position at market?';
  }

  @override
  String get futCardPnl => 'Unrealized PnL (USDT)';

  @override
  String get futCardRoi => 'ROI';

  @override
  String futCardSize(String asset) {
    return 'Size ($asset)';
  }

  @override
  String get futCardMargin => 'Margin (USDT)';

  @override
  String get futCardMarginRatio => 'Margin ratio';

  @override
  String get futCardEntry => 'Entry price';

  @override
  String get futCardMark => 'Mark price';

  @override
  String get futCardLiq => 'Liq. price';

  @override
  String futMarginOf(String amount) {
    return 'Margin $amount';
  }

  @override
  String futMarginRatio(String percent) {
    return 'Margin ratio $percent';
  }

  @override
  String get futCloseTitle => 'Close the position';

  @override
  String get futCloseLimit => 'Limit price (empty: Market)';

  @override
  String get futMargin => 'Margin';

  @override
  String get futMarginAdd => 'Add';

  @override
  String get futMarginRemove => 'Remove';

  @override
  String get futAmountUsdt => 'Amount (USDT)';

  @override
  String get futTakeProfit => 'Take profit';

  @override
  String get futStopLoss => 'Stop loss';

  @override
  String get futDone => 'Done.';

  @override
  String futMarginCall(String symbol, String ratio) {
    return 'Margin call on $symbol: margin ratio $ratio. Add margin or reduce the position.';
  }

  @override
  String get futErrTpSlReduceOnly => 'TP/SL cannot go with reduce-only.';

  @override
  String msg61(String orderCode) {
    return 'You already have an order awaiting payment ($orderCode). Finish it or wait until it expires.';
  }

  @override
  String get msg62 =>
      'An administrator account cannot be banned from a moderation decision.';

  @override
  String msg63(String market, String since, String state) {
    return 'Trading on $market is paused since $since ($state). Try again when it reopens.';
  }

  @override
  String get msg64 => 'This account status change is not allowed.';

  @override
  String get mktSpot => 'Spot';

  @override
  String get mktFutures => 'Futures';

  @override
  String mktPausedTitle(String market) {
    return '$market trading is paused';
  }

  @override
  String mktPausedBody(String since) {
    return 'Exchange data has been unavailable since $since. Your orders, positions and plans are kept; nothing is filled, liquidated or charged until the data is back.';
  }

  @override
  String mktMaintenanceTitle(String market) {
    return '$market is under maintenance';
  }

  @override
  String get mktMaintenanceBody =>
      'Trading is closed. Your orders, positions and plans are kept.';

  @override
  String mktExpectedEnd(String time) {
    return 'Expected to end at $time.';
  }

  @override
  String mktRetryAt(String time) {
    return 'The exchange accepts calls again at about $time.';
  }

  @override
  String mktRecoveringTitle(String market) {
    return '$market is catching up';
  }

  @override
  String get mktRecoveringBody =>
      'Exchange data is back. The missed period is being applied as the exchange traded; trading reopens when it is done.';

  @override
  String mktProgress(String done, String total) {
    return '$done of $total pairs caught up';
  }

  @override
  String mktResumedTitle(String market) {
    return '$market trading has reopened';
  }

  @override
  String mktResumedBody(String since, String resumed) {
    return 'The period from $since to $resumed was applied at the exchange\'s prices. Check your notifications for what changed.';
  }

  @override
  String get mktReferenceOkx => 'Reference prices from OKX, for display only.';

  @override
  String get mktReferenceNone => 'No reference price is available.';

  @override
  String get mktDismiss => 'Dismiss';

  @override
  String get mktReasonStreamLost => 'The exchange stream sends nothing.';

  @override
  String get mktReasonRestUnavailable => 'The exchange does not answer.';

  @override
  String get mktReasonRateLimited => 'The exchange limits our calls.';

  @override
  String get mktReasonIpBanned => 'The exchange blocked the server.';

  @override
  String get mktReasonMaintenance => 'Maintenance.';

  @override
  String mktBlocked(String market) {
    return '$market trading is paused: orders cannot be placed, changed or cancelled now.';
  }

  @override
  String mktPairBlocked(String symbol) {
    return 'Data for $symbol is unavailable: trading this pair is paused.';
  }

  @override
  String mktReferencePrice(String price) {
    return 'Reference price $price';
  }

  @override
  String mktSourceAsOf(String time) {
    return 'Source: OKX (reference), as of $time';
  }

  @override
  String get mktDiverged =>
      'This reference price may differ markedly from the exchange.';

  @override
  String get mktNoReference => 'No reference price for this pair.';

  @override
  String get mktBookPaused =>
      'Paused: the order book and trades return when exchange data is back.';

  @override
  String get drawingOpenChart => 'Draw on the chart';

  @override
  String get chartMoreTimeframes => 'More timeframes';

  @override
  String drawingChartTitle(String symbol) {
    return '$symbol chart';
  }

  @override
  String get drawingTools => 'Drawing tools';

  @override
  String get drawingGroupLines => 'Lines';

  @override
  String get drawingGroupFibonacci => 'Fibonacci';

  @override
  String get drawingGroupShapes => 'Shapes';

  @override
  String get drawingGroupPositions => 'Positions';

  @override
  String get drawingGroupMeasure => 'Measure';

  @override
  String get drawingGroupPatterns => 'Patterns';

  @override
  String get drawingGroupElliott => 'Elliott waves';

  @override
  String get drawingGroupAnnotation => 'Text';

  @override
  String get drawingToolTrendLine => 'Trend line';

  @override
  String get drawingToolRay => 'Ray';

  @override
  String get drawingToolExtendedLine => 'Extended line';

  @override
  String get drawingToolHorizontalLine => 'Horizontal line';

  @override
  String get drawingToolHorizontalRay => 'Horizontal ray';

  @override
  String get drawingToolVerticalLine => 'Vertical line';

  @override
  String get drawingToolParallelChannel => 'Parallel channel';

  @override
  String get drawingToolArrow => 'Arrow';

  @override
  String get drawingToolFibRetracement => 'Fib retracement';

  @override
  String get drawingToolFibExtension => 'Fib extension';

  @override
  String get drawingToolRectangle => 'Rectangle';

  @override
  String get drawingToolLongPosition => 'Long position';

  @override
  String get drawingToolShortPosition => 'Short position';

  @override
  String get drawingToolPriceRange => 'Price range';

  @override
  String get drawingToolDateRange => 'Date range';

  @override
  String get drawingToolText => 'Text';

  @override
  String get drawingToolXabcd => 'XABCD pattern';

  @override
  String get drawingToolCypher => 'Cypher pattern';

  @override
  String get drawingToolAbcd => 'ABCD pattern';

  @override
  String get drawingToolThreeDrives => 'Three drives pattern';

  @override
  String get drawingToolHeadAndShoulders => 'Head and shoulders';

  @override
  String get drawingToolTrianglePattern => 'Triangle pattern';

  @override
  String get drawingToolElliottImpulse => 'Elliott impulse wave (12345)';

  @override
  String get drawingToolElliottCorrection => 'Elliott correction wave (ABC)';

  @override
  String get drawingToolElliottTriangle => 'Elliott triangle wave (ABCDE)';

  @override
  String get drawingToolElliottDoubleCombo => 'Elliott double combo wave (WXY)';

  @override
  String get drawingToolElliottTripleCombo =>
      'Elliott triple combo wave (WXYXZ)';

  @override
  String drawingPlaceHint(String tool) {
    return '$tool: touch where each point goes and lift your finger.';
  }

  @override
  String get drawingCancel => 'Cancel';

  @override
  String get drawingUndo => 'Undo';

  @override
  String get drawingRedo => 'Redo';

  @override
  String get drawingMore => 'Drawing options';

  @override
  String get drawingMagnet => 'Magnet: snap to open, high, low or close';

  @override
  String get drawingStayInDrawing => 'Stay in drawing mode';

  @override
  String get drawingLockAll => 'Lock all drawings';

  @override
  String get drawingHideAll => 'Hide all drawings';

  @override
  String drawingShowHidden(int count) {
    return 'Show $count hidden drawings';
  }

  @override
  String get drawingRemoveAll => 'Remove all drawings';

  @override
  String get drawingRemoveAllTitle => 'Remove all drawings?';

  @override
  String drawingRemoveAllBody(String layout, String symbol) {
    return 'Every drawing of \"$layout\" on $symbol is removed, locked ones included, from both the Spot and the Futures chart. This cannot be undone.';
  }

  @override
  String get drawingRemoveAllConfirm => 'Remove all';

  @override
  String get drawingSelected => 'Selected drawing';

  @override
  String get drawingColor => 'Colour';

  @override
  String get drawingWidth => 'Line width';

  @override
  String drawingWidthOption(int width) {
    return '$width px';
  }

  @override
  String get drawingLineStyle => 'Line style';

  @override
  String get drawingLineSolid => 'Solid';

  @override
  String get drawingLineDashed => 'Dashed';

  @override
  String get drawingLineDotted => 'Dotted';

  @override
  String get drawingSettings => 'Settings';

  @override
  String get drawingLock => 'Lock';

  @override
  String get drawingUnlock => 'Unlock';

  @override
  String get drawingHide => 'Hide';

  @override
  String get drawingRemove => 'Remove';

  @override
  String drawingSettingsTitle(String tool) {
    return '$tool settings';
  }

  @override
  String get drawingFill => 'Fill';

  @override
  String get drawingExtendLeft => 'Extend left';

  @override
  String get drawingExtendRight => 'Extend right';

  @override
  String get drawingText => 'Text';

  @override
  String get drawingTextPlaceholder => 'Your note';

  @override
  String get drawingFontSize => 'Font size';

  @override
  String drawingPointPrice(int n) {
    return 'Point $n price';
  }

  @override
  String get drawingEntryPrice => 'Entry price';

  @override
  String get drawingStopPrice => 'Stop price';

  @override
  String get drawingTargetPrice => 'Target price';

  @override
  String get drawingInvalidPrice => 'Enter a price greater than 0.';

  @override
  String get drawingInvalidPosition =>
      'The stop and the target must lie on their sides of the entry.';

  @override
  String get drawingSave => 'Save';

  @override
  String get drawingTextTitle => 'Add text';

  @override
  String get drawingAdd => 'Add';

  @override
  String get drawingSaveFailed =>
      'The drawing could not be saved. Your drawings were loaded again.';

  @override
  String get drawingLimitReached =>
      'This copy already holds the most drawings allowed (200). Remove one to add another.';

  @override
  String get drawingLoadFailed => 'The drawings could not be loaded.';

  @override
  String drawingCopies(String symbol) {
    return 'Chart copies of $symbol';
  }

  @override
  String drawingCopyName(int n) {
    return 'Copy $n';
  }

  @override
  String drawingCopyCount(int count) {
    return '$count drawings';
  }

  @override
  String get drawingNewCopy => 'New copy';

  @override
  String get drawingDuplicate => 'Duplicate this copy';

  @override
  String get drawingRename => 'Rename';

  @override
  String get drawingNameLabel => 'Name of the copy';

  @override
  String get drawingRemoveCopy => 'Remove this copy';

  @override
  String drawingRemoveCopyTitle(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String drawingRemoveCopyBody(int count) {
    return 'The copy and its $count drawings are removed from both the Spot and the Futures chart. This cannot be undone.';
  }

  @override
  String get drawingRemoveCopyConfirm => 'Remove copy';

  @override
  String get drawingCopyLimit => 'A pair holds at most 10 copies.';

  @override
  String get drawingLayoutLimit =>
      'This pair already holds the most copies allowed (10). Remove one to add another.';

  @override
  String get drawingLayoutFailed => 'The copy could not be saved. Try again.';

  @override
  String get newsTitle => 'News';

  @override
  String get newsSubtitle =>
      'Aggregated crypto news, summarized in Vietnamese by AI, newest first.';

  @override
  String get newsCoin => 'Coin';

  @override
  String get newsCoinHint => 'Coin, e.g. BTC';

  @override
  String get newsClearFilters => 'Clear filters';

  @override
  String get newsSentimentAny => 'Any sentiment';

  @override
  String get newsRange24h => '24 hours';

  @override
  String get newsRange7d => '7 days';

  @override
  String get newsRange30d => '30 days';

  @override
  String get newsEmpty => 'No news yet';

  @override
  String get newsEmptyHint =>
      'Articles appear a few minutes after the sources publish them.';

  @override
  String get newsEmptyFiltered => 'No article matches these filters.';

  @override
  String get newsDisclaimer =>
      'AI summaries and sentiment describe the article; they are not advice to buy or sell.';

  @override
  String get newsGone => 'This article is not available';

  @override
  String get newsGoneHint => 'It may have been removed from the feed.';

  @override
  String get newsAll => 'All news';

  @override
  String newsPublished(String date) {
    return 'Published $date';
  }

  @override
  String newsOriginalTitle(String title) {
    return 'Original headline: $title';
  }

  @override
  String newsOfCoin(String coin) {
    return 'News about $coin';
  }

  @override
  String newsImageCredit(String source) {
    return 'Image: $source';
  }

  @override
  String get newsBodyPending =>
      'The full article is still being written; here is its summary for now.';

  @override
  String get newsExcerptOnly =>
      'AI has not edited this article yet; here is the excerpt from the source. Read the original for the whole story.';

  @override
  String get newsSource => 'Source';

  @override
  String get newsReadOriginal => 'Read the original article';

  @override
  String get newsAiRewritten =>
      'This article was rewritten and shortened by AI from the original. Figures and quotes come from the source; check it for details. It is not advice to buy or sell.';

  @override
  String get accountNews => 'News';

  @override
  String msg35(String plan, String start, String end) {
    return 'Payment successful. Your $plan subscription is active from $start until $end.';
  }

  @override
  String get msg36 =>
      'Payment was not completed. Your subscription has not been changed.';

  @override
  String msg37(String gateway) {
    return 'We are confirming your payment with $gateway. Please wait...';
  }

  @override
  String get billingTitle => 'Plans';

  @override
  String get billingSubtitle =>
      'Choose a plan. It changes only after the payment gateway confirms the payment.';

  @override
  String get billingCurrentTitle => 'Your plan';

  @override
  String get billingCurrentFree => 'You are on the Free plan.';

  @override
  String billingCurrentPaid(String plan, String end) {
    return '$plan, active until $end';
  }

  @override
  String billingCurrentBonus(String days) {
    return 'Includes $days bonus days from your previous plan';
  }

  @override
  String get billingPeriodLabel => 'Billing period';

  @override
  String get billingMonthly => 'Monthly';

  @override
  String get billingYearly => 'Yearly';

  @override
  String billingPerDays(String days) {
    return '/ $days days';
  }

  @override
  String get billingFreePrice => 'Free';

  @override
  String get billingChoose => 'Choose';

  @override
  String get billingRenew => 'Renew';

  @override
  String get billingUpgrade => 'Upgrade';

  @override
  String get billingCurrentBadge => 'Current plan';

  @override
  String get billingLowerTier => 'Lower than your plan';

  @override
  String get billingNotForSale => 'Not on sale';

  @override
  String get billingUnlimited => 'Unlimited';

  @override
  String get billingLimitPlans => 'Active trading plans';

  @override
  String get billingLimitWatchlist => 'Watchlist pairs';

  @override
  String get billingLimitAlerts => 'Active alerts';

  @override
  String get billingAiQuota => 'AI questions a day';

  @override
  String get billingFeatureFuturesAnalysis => 'Futures analysis';

  @override
  String get billingFeatureScoreComponents => 'Setup score breakdown';

  @override
  String get billingFeatureIndicatorAlert => 'Indicator alerts';

  @override
  String get billingFeatureExternalAlertChannels => 'Alerts by email and push';

  @override
  String get billingFeatureAdvancedPerformance => 'Advanced performance';

  @override
  String get billingFeatureAiPerformanceContext => 'AI reads your performance';

  @override
  String get billingFeatureVideoPost => 'Video posts';

  @override
  String get billingIncluded => 'Included';

  @override
  String get billingNotIncluded => 'Not included';

  @override
  String get billingNoPackages => 'No plans are on sale right now.';

  @override
  String billingQuoteTitle(String plan) {
    return 'Confirm $plan';
  }

  @override
  String get billingTypeNew => 'New subscription';

  @override
  String get billingTypeRenew => 'Renewal';

  @override
  String get billingTypeUpgrade => 'Upgrade';

  @override
  String get billingPeriod => 'Plan period';

  @override
  String billingPeriodValue(String start, String end) {
    return '$start → $end';
  }

  @override
  String billingPeriodDays(String days) {
    return '$days days';
  }

  @override
  String get billingCarriedValue => 'Value carried from your current plan';

  @override
  String get billingBonusDays => 'Bonus days';

  @override
  String billingBonusValue(String days) {
    return '+$days days';
  }

  @override
  String get billingPayWith => 'Pay with';

  @override
  String get billingGatewaySepay => 'Bank transfer / QR';

  @override
  String get billingGatewayMomo => 'MoMo e-wallet';

  @override
  String get billingGatewayVnpay => 'VNPAY';

  @override
  String get billingNoGateway =>
      'Payments are paused right now. Please try again later.';

  @override
  String get billingQuoteNote =>
      'You will be taken to a secure payment page to finish. Stay on it until it sends you back.';

  @override
  String billingPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get billingRedirecting => 'Opening the payment page…';

  @override
  String get billingCancel => 'Cancel';

  @override
  String get billingErrorDowngrade =>
      'You cannot buy a lower plan while yours is active.';

  @override
  String get billingErrorNotOnSale => 'This package is not on sale any more.';

  @override
  String get billingErrorGatewayOff =>
      'This payment method is turned off. Choose another one.';

  @override
  String get billingErrorGatewayDown =>
      'The payment gateway cannot be reached. Please try again later.';

  @override
  String get billingOpenPending => 'Open that order';

  @override
  String get billingPaymentTitle => 'Payment';

  @override
  String get billingClosePayment => 'Close the payment page';

  @override
  String get billingPageFailed => 'The payment page did not load.';

  @override
  String get billingLeaveTitle => 'Leave the payment?';

  @override
  String get billingLeaveBody =>
      'If you have paid, your plan changes as soon as the gateway confirms it.';

  @override
  String get billingLeaveStay => 'Keep paying';

  @override
  String get billingLeaveCheck => 'Check the result';

  @override
  String get billingLeaveCancel => 'Cancel the payment';

  @override
  String get billingResultTitle => 'Payment result';

  @override
  String billingResultOrder(String code) {
    return 'Order $code';
  }

  @override
  String get billingResultMissing => 'This page needs an order code.';

  @override
  String get billingResultPendingTitle =>
      'Waiting for the payment confirmation';

  @override
  String get billingResultPendingNote =>
      'This page refreshes on its own. Do not pay the same order again.';

  @override
  String get billingResultSlowTitle =>
      'The confirmation is taking longer than usual';

  @override
  String get billingResultSlowBody =>
      'If you paid, the plan is activated as soon as the gateway confirms it. Check your payment history later.';

  @override
  String get billingResultCancelledTitle => 'You cancelled the payment';

  @override
  String get billingResultPaidTitle => 'Payment confirmed';

  @override
  String billingResultRenewBody(String plan) {
    return 'Your $plan renewal is paid. The new period starts when the current one ends.';
  }

  @override
  String get billingResultFailedTitle => 'Payment failed';

  @override
  String get billingResultExpiredTitle => 'Order expired';

  @override
  String get billingResultExpiredBody =>
      'The order was not paid in time. Create a new one to continue.';

  @override
  String get billingCheckAgain => 'Check again';

  @override
  String get billingBackToPlans => 'Back to plans';

  @override
  String get billingViewHistory => 'Payment history';

  @override
  String get billingHistoryTitle => 'Payment history';

  @override
  String get billingHistorySubtitle => 'Paid and failed orders, newest first.';

  @override
  String get billingHistoryEmpty => 'No payments yet.';

  @override
  String billingCreatedAt(String time) {
    return 'Created $time';
  }

  @override
  String billingPaidAt(String time) {
    return 'Paid $time';
  }

  @override
  String get billingStatusPending => 'Pending';

  @override
  String get billingStatusPaid => 'Paid';

  @override
  String get billingStatusFailed => 'Failed';

  @override
  String get billingStatusExpired => 'Expired';

  @override
  String get accountSubscriptionFree => 'Free plan';

  @override
  String accountSubscriptionUntil(String plan, String date) {
    return '$plan · until $date';
  }

  @override
  String get guestSignInTitle => 'Sign in to continue';

  @override
  String get guestSignInBody =>
      'Reading is open to everyone. Plans, alerts, the demo exchange, the journal, AI analysis and taking part in the community need a free account.';

  @override
  String get guestSignIn => 'Sign in';

  @override
  String get guestCreateAccount => 'Create free account';

  @override
  String get guestBanner => 'Browsing as a guest';

  @override
  String get guestBrowse => 'Browse without an account';

  @override
  String get communityNavTopics => 'Topics';

  @override
  String get communityNavArticles => 'Articles';

  @override
  String get communityNavRules => 'Community rules';

  @override
  String get communityTopicsSubtitle =>
      'The coins the community talks about this week.';

  @override
  String get communityTopicsEmpty => 'No coin was tagged this week.';

  @override
  String communityTopicsOpen(String coin) {
    return 'Open the $coin feed';
  }

  @override
  String get communityDiscussionDay => 'Posts in 24h';

  @override
  String get communityDiscussionWeek => 'Posts in 7 days';

  @override
  String get communityDiscussionLast => 'Latest post';

  @override
  String get communityArticlesSubtitle =>
      'Education, platform updates and announcements from the CryptoPilot team.';

  @override
  String get communityArticlesEmpty => 'No articles yet.';

  @override
  String get communityArticlesAll => 'All';

  @override
  String get communityCategoryAnnouncement => 'Announcement';

  @override
  String get communityCategoryPlatformUpdate => 'Platform update';

  @override
  String get communityCategoryEducation => 'Education';

  @override
  String get communitySignInTitle => 'Sign in to join the discussion';

  @override
  String get communitySignInBody =>
      'Reading is open to everyone. Posting, commenting, liking, saving and reporting need a free account.';

  @override
  String get communityRulesTitle => 'Community Rules';

  @override
  String get communityRulesUpdated => 'Updated November 2026';

  @override
  String get communityRulesIntro =>
      'CryptoPilot Community is a place to share analysis, trading plans and questions, and to learn from one another. Everyone is welcome, as long as the discussion stays respectful, honest and free of spam. These rules say what belongs here and what does not; by posting, commenting or voting you agree to follow them.';

  @override
  String get communityRulesEnforcement =>
      'Posts and comments that break these rules are hidden or removed by the moderators. Depending on how serious a case is and whether it repeats, a member may first be warned, then lose the ability to post and comment, and finally be banned from CryptoPilot.';

  @override
  String get communityRulesNotAdviceTitle => 'Not investment advice';

  @override
  String get communityRulesNotAdviceBody =>
      'Everything posted here is the opinion of its author. CryptoPilot trades on paper only, and nothing in the community is a recommendation to buy or sell. Do not present a post as a guaranteed signal, and always manage your own risk.';

  @override
  String get communityRulesIpTitle => 'Intellectual property';

  @override
  String get communityRulesIpBody =>
      'Only post images, logos, names and texts you have the right to use. Content that infringes someone else\'s rights is removed without notice, and a post must never suggest that CryptoPilot or another company endorses it.';

  @override
  String get communityRulesRespectTitle => 'Respect, no abuse';

  @override
  String get communityRulesRespectBody =>
      'Members come from many backgrounds and will often disagree. Disagree with ideas, never attack people. The following are not allowed:';

  @override
  String get communityRulesThreatsTitle => 'Threats and violence';

  @override
  String get communityRulesThreatsBody =>
      'Threatening, wishing or encouraging harm to anyone, or offering a reward for it.';

  @override
  String get communityRulesInsultsTitle => 'Insults';

  @override
  String get communityRulesInsultsBody =>
      'Insulting words or images aimed at a member or a group, whatever the reason.';

  @override
  String get communityRulesHarassmentTitle => 'Harassment';

  @override
  String get communityRulesHarassmentBody =>
      'Targeting someone for their gender, race, age, religion, origin, disability, beliefs or anything else, including unwanted sexual content or advances.';

  @override
  String get communityRulesVulgarTitle => 'Vulgar content';

  @override
  String get communityRulesVulgarBody =>
      'Obscene language or images, even when they slip past the automatic filters.';

  @override
  String get communityRulesPromotionTitle => 'Promotion and referral links';

  @override
  String get communityRulesPromotionBody =>
      'Explaining a project, a product or a technology is welcome. Advertising discounts, sales, airdrops, referral codes or paid groups is not, and such posts may be removed.';

  @override
  String get communityRulesSpamTitle => 'Spam';

  @override
  String get communityRulesSpamBody =>
      'Do not post the same or nearly the same message again and again, in one place or across many. Repeated posts make the feed harder for everyone to read.';

  @override
  String get communityRulesScamsTitle => 'Scams and fraud';

  @override
  String get communityRulesScamsBody =>
      'Fake giveaways, requests for private keys or seed phrases, impersonation and any other attempt to trick members are removed at once, and their authors may be banned.';

  @override
  String get communityRulesManipulationTitle =>
      'Market manipulation and misleading information';

  @override
  String get communityRulesManipulationBody =>
      'Many members look for trading ideas here, so keep information accurate. Do not spread rumours, coordinate pumps or dumps, cheerlead or bash a coin to move its price, or use several accounts to make an opinion look more popular.';

  @override
  String get communityRulesIllegalTitle => 'Illegal activity';

  @override
  String get communityRulesIllegalBody =>
      'Do not offer, buy or sell illegal goods or services, and do not describe or encourage unlawful acts.';

  @override
  String get communityRulesBotsTitle => 'Bots and automation';

  @override
  String get communityRulesBotsBody =>
      'Posting, commenting or voting with automated tools, or flooding the service with requests, is not allowed.';

  @override
  String get communityRulesSourcesTitle => 'Plagiarism and sources';

  @override
  String get communityRulesSourcesBody =>
      'Sharing someone else\'s chart or article is fine when you say where it comes from. Do not copy another author\'s work and present it as your own.';

  @override
  String get communityRulesPersonalTitle => 'Personal information';

  @override
  String get communityRulesPersonalBody =>
      'Protect yourself and others: never post email addresses, phone numbers, wallet addresses, API keys or other private details. Posts that reveal them are hidden from public view.';

  @override
  String get communityRulesReportTitle => 'Reporting a post or a comment';

  @override
  String get communityRulesReportBody =>
      'If something breaks these rules, open its “…” menu and choose Report, with the reason that fits best: spam, scam, abuse, misleading information or another reason. Reports go to the moderators and are never shown to the author.';

  @override
  String get communityRulesNextTitle => 'What happens next';

  @override
  String get communityRulesRelated => 'Related';

  @override
  String get communityRulesRelatedArticles =>
      'Announcements and guides from the team';

  @override
  String get communityRulesRelatedTopics => 'Coins the community talks about';

  @override
  String get communityRulesRelatedAcademy => 'Crypto Academy: learn the basics';

  @override
  String get communityRulesRelatedGlossary =>
      'Crypto glossary: the terms you will meet';

  @override
  String get guestTrackProgress => 'Sign in to track your progress';

  @override
  String get guestAcademy => 'Academy';

  @override
  String get paperResetTitle => 'Reset the demo wallets';

  @override
  String get paperResetIntro =>
      'The Spot and Futures wallets both go back to the funds the demo account opened with, as one reset. Your orders, trades, positions and journal stay in the history.';

  @override
  String get paperResetBlocked =>
      'Cancel the working orders of both wallets and close every Futures position first.';

  @override
  String paperResetLeft(int remaining, int allowed) {
    return '$remaining of $allowed resets left in this paid period.';
  }

  @override
  String get paperResetFree =>
      'Resetting a demo wallet comes with PRO (5 per paid period) and PREMIUM (10).';

  @override
  String get paperResetSeePlans => 'See plans';

  @override
  String get paperResetSubmit => 'Reset wallets';

  @override
  String get paperResetDone => 'Both wallets are back to their opening funds.';

  @override
  String paperResetOpenOrders(String wallet) {
    return 'The $wallet has working orders. Cancel them first; neither wallet was reset.';
  }

  @override
  String get paperResetOpenPositions =>
      'You have open Futures positions. Close them first.';

  @override
  String get paperResetLimit => 'Every reset of this paid period is used.';

  @override
  String get paperResetNoPeriod =>
      'Your plan was granted without a payment, so it has no paid period to count resets in.';

  @override
  String get paperResetSpotWallet => 'Spot wallet';

  @override
  String get paperResetFuturesWallet => 'Futures wallet';

  @override
  String get pnlPageTitle => 'PnL analysis';

  @override
  String get pnlPageSubtitle =>
      'Demo account worth and its PnL, valued at the last price. Every figure comes from the server.';

  @override
  String get pnlPageOpen => 'PnL analysis';

  @override
  String get pnlPageTotal => 'Account worth';

  @override
  String pnlPageWallets(String spot, String futures) {
    return 'Spot $spot · Futures $futures';
  }

  @override
  String get pnlPageToday => 'Today\'s PnL';

  @override
  String get pnlPageTodayUnknown => 'Known once today has a snapshot.';

  @override
  String get pnlPageSpotUnrealized => 'Spot unrealised PnL';

  @override
  String get pnlPagePeriod => 'Period';

  @override
  String pnlPageDays(int days) {
    return '${days}D';
  }

  @override
  String get pnlPageChartTitle => 'Account worth at the start of each day';

  @override
  String pnlPageChartLabel(int days) {
    return 'Account worth over the last $days days, in USDT';
  }

  @override
  String get pnlPageNoHistory =>
      'The chart starts once two days have a snapshot.';

  @override
  String get pnlPageAnalysisTitle => 'Analysis';

  @override
  String get pnlPageWallet => 'Wallet';

  @override
  String get pnlPageAll => 'All';

  @override
  String get pnlPageSpot => 'Spot';

  @override
  String get pnlPageFutures => 'Futures';

  @override
  String pnlPageCumulative(int days) {
    return 'PnL, last $days days';
  }

  @override
  String get pnlPageDrawdown => 'Max drawdown';

  @override
  String get pnlPageWinRate => 'Win rate';

  @override
  String pnlPageRecord(int closed, int wins, int losses) {
    return '$closed closed: $wins won, $losses lost';
  }

  @override
  String get pnlPageProfitFactor => 'Profit factor';

  @override
  String pnlPageAverages(String win, String loss) {
    return 'Avg win $win · avg loss $loss';
  }

  @override
  String pnlPageAnalysisChartLabel(int days) {
    return 'PnL of each day over the last $days days as bars, and its running total as a line, in USDT';
  }

  @override
  String get pnlPageNoDays => 'No day of this period has its snapshots yet.';

  @override
  String get pnlPageAnalysisNote =>
      'Days in UTC. Transfers between the wallets are not PnL. A trade is a closed Futures position or a Spot sale, counted by its net result.';

  @override
  String get pnlPageAnalysisIncomplete =>
      'Some coins have no price yet, so today is left out.';

  @override
  String pnlPageFuturesTitle(int days) {
    return 'Futures, last $days days';
  }

  @override
  String get pnlPageFuturesUnrealized => 'Unrealized PnL';

  @override
  String get pnlPageFuturesRealized => 'Realized PnL';

  @override
  String get pnlPageFuturesFundingFees => 'Funding and fees';

  @override
  String pnlPageFuturesSplit(String funding, String fees) {
    return 'Funding $funding · fees $fees USDT';
  }

  @override
  String get pnlPageFuturesNet => 'Net of balance changes';

  @override
  String get pnlPageClosedPositions => 'Closed positions';
}
