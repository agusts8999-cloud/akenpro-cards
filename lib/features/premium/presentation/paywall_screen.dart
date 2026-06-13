import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:akenpro_cards/core/constants/app_colors.dart';
import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/providers/providers.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  List<ProductDetails> _products = [];
  String? _error;

  static const productIds = {
    'akenpro_premium_monthly',
    'akenpro_premium_yearly',
    'akenpro_premium_lifetime',
  };

  @override
  void initState() {
    super.initState();
    _initStore();
  }

  Future<void> _initStore() async {
    try {
      final available = await InAppPurchase.instance.isAvailable();
      if (!available) {
        if (mounted) setState(() => _error = 'Store not available');
        return;
      }
      final response = await InAppPurchase.instance.queryProductDetails(productIds);
      if (mounted) {
        setState(() {
          _products = response.productDetails;
          if (response.notFoundIDs.isNotEmpty && _products.isEmpty) {
            _error = 'Products not configured in Play Console yet.';
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _purchase(ProductDetails product) async {
    final purchaseParam = PurchaseParam(productDetails: product);
    if (product.id.contains('lifetime')) {
      await InAppPurchase.instance.buyNonConsumable(purchaseParam: purchaseParam);
    } else {
      await InAppPurchase.instance.buyNonConsumable(purchaseParam: purchaseParam);
    }
    await ref.read(premiumServiceProvider).setPremiumTier(PremiumTier.premium);
    ref.invalidate(isPremiumProvider);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.paywallTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.paywallSubtitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            _featureTile(Icons.flag, l10n.goals),
            _featureTile(Icons.auto_awesome, l10n.miracleMode),
            _featureTile(Icons.audiotrack, l10n.audioAffirmation),
            _featureTile(Icons.cloud, l10n.cloudSync),
            _featureTile(Icons.psychology, l10n.aiCoach),
            const Spacer(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            if (_products.isEmpty) ...[
              _planButton(l10n.planMonthly, l10n.subscribe, () {}),
              const SizedBox(height: 8),
              _planButton(l10n.planYearly, l10n.subscribe, () {}),
              const SizedBox(height: 8),
              _planButton(l10n.planLifetime, l10n.subscribe, () {}),
            ] else
              ..._products.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _planButton(p.title, p.price, () => _purchase(p)),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _featureTile(IconData icon, String label) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      trailing: const Icon(Icons.check, color: AppColors.primary),
    );
  }

  Widget _planButton(String title, String price, VoidCallback onTap) {
    return FilledButton(
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            Text(price),
          ],
        ),
      ),
    );
  }
}
