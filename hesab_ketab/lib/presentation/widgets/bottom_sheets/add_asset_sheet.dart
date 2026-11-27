import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/asset_model.dart';
import '../../../providers/app_provider.dart';

class AddAssetSheet extends StatefulWidget {
  final AssetModel? existingAsset;

  const AddAssetSheet({
    super.key,
    this.existingAsset,
  });

  @override
  State<AddAssetSheet> createState() => _AddAssetSheetState();
}

class _AddAssetSheetState extends State<AddAssetSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _buyPriceController = TextEditingController();
  final TextEditingController _currentPriceController = TextEditingController();

  AssetType _selectedType = AssetType.goldGram;

  @override
  void initState() {
    super.initState();
    if (widget.existingAsset != null) {
      final a = widget.existingAsset!;
      _titleController.text = a.title;
      _quantityController.text = CurrencyFormatter.formatNumber(a.quantity);
      _buyPriceController.text = CurrencyFormatter.formatNumber(a.unitBuyPrice);
      _currentPriceController.text = CurrencyFormatter.formatNumber(a.unitCurrentPrice);
      _selectedType = a.type;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _quantityController.dispose();
    _buyPriceController.dispose();
    _currentPriceController.dispose();
    super.dispose();
  }

  void _saveAsset() {
    final provider = context.read<AppProvider>();
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.assetTitlePrompt)),
      );
      return;
    }

    final quantity = CurrencyFormatter.parseAmount(_quantityController.text);
    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.assetQtyPrompt)),
      );
      return;
    }

    final buyPrice = CurrencyFormatter.parseAmount(_buyPriceController.text);
    final currentPrice = CurrencyFormatter.parseAmount(_currentPriceController.text);

    if (widget.existingAsset != null) {
      final updated = widget.existingAsset!.copyWith(
        title: title,
        type: _selectedType,
        quantity: quantity,
        unitBuyPrice: buyPrice,
        unitCurrentPrice: currentPrice > 0 ? currentPrice : buyPrice,
      );
      provider.updateAsset(updated);
    } else {
      final newAsset = AssetModel(
        id: 'asset_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        type: _selectedType,
        quantity: quantity,
        unitBuyPrice: buyPrice,
        unitCurrentPrice: currentPrice > 0 ? currentPrice : buyPrice,
        bookId: provider.activeBookId,
      );
      provider.addAsset(newAsset);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        start: 20,
        end: 20,
        top: 12,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.diamond_rounded, color: AppColors.gold, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.existingAsset == null
                      ? l10n.addAssetSheetTitle
                      : l10n.editAssetSheetTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.assetTitleLabel,
                prefixIcon: const Icon(Icons.title_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<AssetType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: l10n.assetTypeLabel,
                prefixIcon: const Icon(Icons.category_rounded, size: 20),
              ),
              dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              items: [
                DropdownMenuItem(value: AssetType.goldGram, child: Text(l10n.assetTypeGold)),
                DropdownMenuItem(value: AssetType.goldMesghal, child: Text(l10n.gold)),
                DropdownMenuItem(value: AssetType.goldCoinEmami, child: Text(l10n.assetTypeGoldCoinEmami)),
                DropdownMenuItem(value: AssetType.goldCoinBahar, child: Text(l10n.assetTypeGoldCoinBahar)),
                DropdownMenuItem(value: AssetType.crypto, child: Text(l10n.assetTypeCrypto)),
                DropdownMenuItem(value: AssetType.realEstate, child: Text(l10n.assetTypeRealEstate)),
                DropdownMenuItem(value: AssetType.vehicle, child: Text(l10n.assetTypeVehicle)),
                DropdownMenuItem(value: AssetType.other, child: Text(l10n.cat_other)),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.assetQtyLabel,
                prefixIcon: const Icon(Icons.numbers_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _buyPriceController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.assetPurchasePrice,
                suffixText: currency,
                prefixIcon: const Icon(Icons.shopping_cart_checkout_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _currentPriceController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.assetCurrentUnitPrice,
                suffixText: currency,
                prefixIcon: const Icon(Icons.trending_up_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveAsset,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(
                widget.existingAsset == null
                    ? l10n.saveAssetAction
                    : l10n.editAssetAction,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}