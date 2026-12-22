import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants.dart';
import '../auth/presentation/providers/user_provider.dart';

final Provider<MonetizationService> monetizationServiceProvider = Provider<MonetizationService>((Ref ref) => MonetizationService(ref));

class MonetizationService {
  final Ref ref;

  MonetizationService(this.ref);

  Future<void> init() async {
    await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.error);

    PurchasesConfiguration? configuration;
    if (Platform.isAndroid) {
      configuration = PurchasesConfiguration(MonetizationConstants.revenueCatGoogleKey);
    } else if (Platform.isIOS) {
      configuration = PurchasesConfiguration(MonetizationConstants.revenueCatAppleKey);
    }

    if (configuration != null) {
      await Purchases.configure(configuration);
      await _updateCustomerStatus();
    }
  }

  Future<void> _updateCustomerStatus() async {
    try {
      final CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      final bool isPremium = customerInfo.entitlements.all[MonetizationConstants.premiumEntitlementId]?.isActive ?? false;
      
      // Update local user state
      await ref.read(userNotifierProvider.notifier).setPremium(isPremium);
    } catch (e) {
      debugPrint('Error updating customer status: $e');
    }
  }

  Future<bool> purchasePremium() async {
    try {
      final Offerings offerings = await Purchases.getOfferings();
      if (offerings.current != null && offerings.current!.availablePackages.isNotEmpty) {
        final CustomerInfo customerInfo = await Purchases.purchasePackage(offerings.current!.availablePackages.first);
        final bool isPremium = customerInfo.entitlements.all[MonetizationConstants.premiumEntitlementId]?.isActive ?? false;
        await ref.read(userNotifierProvider.notifier).setPremium(isPremium);
        return isPremium;
      }
    } catch (e) {
      debugPrint('Purchase failed: $e');
    }
    return false;
  }

  Future<void> restorePurchases() async {
    try {
      final CustomerInfo customerInfo = await Purchases.restorePurchases();
      final bool isPremium = customerInfo.entitlements.all[MonetizationConstants.premiumEntitlementId]?.isActive ?? false;
      await ref.read(userNotifierProvider.notifier).setPremium(isPremium);
    } catch (e) {
      debugPrint('Restore failed: $e');
    }
  }
}
