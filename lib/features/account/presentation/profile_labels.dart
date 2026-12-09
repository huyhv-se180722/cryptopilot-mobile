import '../../../core/i18n/app_localizations.dart';
import '../domain/profile.dart';

String tradingStyleLabel(AppLocalizations l, TradingStyle style) =>
    switch (style) {
      TradingStyle.scalping => l.profileStyleScalping,
      TradingStyle.day => l.profileStyleDay,
      TradingStyle.swing => l.profileStyleSwing,
      TradingStyle.position => l.profileStylePosition,
    };

String riskProfileLabel(AppLocalizations l, RiskProfile risk) => switch (risk) {
  RiskProfile.conservative => l.profileRiskConservative,
  RiskProfile.balanced => l.profileRiskBalanced,
  RiskProfile.aggressive => l.profileRiskAggressive,
};
