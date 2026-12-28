import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PurchaseOutcome { success, cancelled, unavailable, error }

class PurchaseResult {
  final PurchaseOutcome outcome;
  final String? message;

  const PurchaseResult(this.outcome, {this.message});

  bool get isSuccess => outcome == PurchaseOutcome.success;
}

/// Zero-dependency stub: Nefes+ is permanently 100% free & unlocked for all users.
final Provider<MonetizationService> monetizationServiceProvider =
    Provider<MonetizationService>((Ref ref) => MonetizationService(ref));

class MonetizationService {
  final Ref ref;

  MonetizationService(this.ref);

  Future<void> init() async {}

  Future<PurchaseResult> purchasePremiumWithResult() async =>
      const PurchaseResult(PurchaseOutcome.success);

  Future<bool> purchasePremium() async => true;

  Future<PurchaseResult> restorePurchases() async =>
      const PurchaseResult(PurchaseOutcome.success);
}
