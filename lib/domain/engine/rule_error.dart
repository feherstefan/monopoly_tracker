/// Why the engine refused an action. The UI localises these by name, so the
/// guardrails in the spec are enforced in one place and explained everywhere.
enum RuleError {
  insufficientCash,
  invalidAmount,
  samePlayer,
  playerBankrupt,
  alreadyOwned,
  notOwner,
  notStreet,
  incompleteSet,
  groupMortgaged,
  unevenBuilding,
  maxBuildings,
  noBuildings,
  groupHasBuildings,
  alreadyMortgaged,
  notMortgaged,
  diceRequired,
  tradeInvalid,
  notRomanian,
  promptMissing,
  noJailCard,
  notInJail,
  // Romanian guardrails
  loanAlreadyActive,
  loanOverCap,
  gamblingWithLoan,
  gamblingTooPoor,
  alreadySpun,
  betTooHigh,
  thiefCooldown,
  victimShielded,
}

class RuleException implements Exception {
  const RuleException(this.error);
  final RuleError error;

  @override
  String toString() => 'RuleException(${error.name})';
}

/// Throws [RuleException] with [error] unless [ok].
void require(bool ok, RuleError error) {
  if (!ok) throw RuleException(error);
}
