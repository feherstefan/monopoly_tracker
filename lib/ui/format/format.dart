import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../domain/engine/rule_error.dart';
import '../../domain/models/board.dart';
import '../../domain/models/macro_event.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../net/lan_client.dart';
import '../../net/protocol.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Thousands-grouped money for the current locale, with a true minus sign.
  String money(int amount) {
    final f =
        NumberFormat.decimalPattern(Localizations.localeOf(this).toString());
    final s = f.format(amount.abs());
    return amount < 0 ? '−$s' : s;
  }
}

String groupName(AppLocalizations l, ColorGroup g) => switch (g) {
      ColorGroup.brown => l.grpBrown,
      ColorGroup.lightBlue => l.grpLightBlue,
      ColorGroup.pink => l.grpPink,
      ColorGroup.orange => l.grpOrange,
      ColorGroup.red => l.grpRed,
      ColorGroup.yellow => l.grpYellow,
      ColorGroup.green => l.grpGreen,
      ColorGroup.darkBlue => l.grpDarkBlue,
      ColorGroup.railroad => l.grpRailroad,
      ColorGroup.utility => l.grpUtility,
    };

String macroName(AppLocalizations l, MacroEventType t) => switch (t) {
      MacroEventType.inflation => l.macroInflation,
      MacroEventType.rateHike => l.macroRateHike,
      MacroEventType.blackFriday => l.macroBlackFriday,
    };

String macroBody(AppLocalizations l, MacroEventType t) => switch (t) {
      MacroEventType.inflation => l.macroInflationBody,
      MacroEventType.rateHike => l.macroRateHikeBody,
      MacroEventType.blackFriday => l.macroBlackFridayBody,
    };

String ruleErrorText(AppLocalizations l, RuleError e) => switch (e) {
      RuleError.insufficientCash => l.errInsufficientCash,
      RuleError.invalidAmount => l.errInvalidAmount,
      RuleError.samePlayer => l.errSamePlayer,
      RuleError.playerBankrupt => l.errPlayerBankrupt,
      RuleError.alreadyOwned => l.errAlreadyOwned,
      RuleError.notOwner => l.errNotOwner,
      RuleError.notStreet => l.errNotStreet,
      RuleError.incompleteSet => l.errIncompleteSet,
      RuleError.groupMortgaged => l.errGroupMortgaged,
      RuleError.unevenBuilding => l.errUnevenBuilding,
      RuleError.maxBuildings => l.errMaxBuildings,
      RuleError.noBuildings => l.errNoBuildings,
      RuleError.groupHasBuildings => l.errGroupHasBuildings,
      RuleError.alreadyMortgaged => l.errAlreadyMortgaged,
      RuleError.notMortgaged => l.errNotMortgaged,
      RuleError.diceRequired => l.errDiceRequired,
      RuleError.tradeInvalid => l.errTradeInvalid,
      RuleError.notRomanian => l.errNotRomanian,
      RuleError.promptMissing => l.errPromptMissing,
      RuleError.noJailCard => l.errNoJailCard,
      RuleError.notInJail => l.errNotInJail,
      RuleError.loanAlreadyActive => l.errLoanAlreadyActive,
      RuleError.loanOverCap => l.errLoanOverCap,
      RuleError.gamblingWithLoan => l.errGamblingWithLoan,
      RuleError.gamblingTooPoor => l.errGamblingTooPoor,
      RuleError.alreadySpun => l.errAlreadySpun,
      RuleError.betTooHigh => l.errBetTooHigh,
      RuleError.thiefCooldown => l.errThiefCooldown,
      RuleError.victimShielded => l.errVictimShielded,
    };

String netFaultText(AppLocalizations l, NetFault f) => switch (f) {
      NetFault.offline => l.faultOffline,
      NetFault.timeout => l.faultTimeout,
      NetFault.malformed => l.faultMalformed,
      NetFault.unknownCommand => l.faultUnknownCommand,
      NetFault.forbidden => l.faultForbidden,
      NetFault.failed => l.faultFailed,
    };

String joinErrorText(AppLocalizations l, JoinError e) => switch (e) {
      JoinError.unreachable => l.joinUnreachable,
      JoinError.timeout => l.joinTimeout,
      JoinError.badRoom => l.joinBadRoom,
      JoinError.protocol => l.joinProtocol,
      JoinError.kicked => l.joinKicked,
      JoinError.hostClosed => l.joinHostClosed,
    };
