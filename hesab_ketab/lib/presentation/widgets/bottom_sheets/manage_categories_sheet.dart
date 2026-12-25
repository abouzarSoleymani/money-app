import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../data/models/category_model.dart';
import '../../../providers/app_provider.dart';

class ManageCategoriesSheet extends StatefulWidget {
  const ManageCategoriesSheet({super.key});

  @override
  State<ManageCategoriesSheet> createState() => _ManageCategoriesSheetState();
}

class _ManageCategoriesSheetState extends State<ManageCategoriesSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const List<int> _availableColors = [
    0xFF157F65, // Emerald
    0xFF2A9D82, // Income Green
    0xFFF0603B, // Expense Coral
    0xFF2A78D6, // Blue
    0xFF4A3AA7, // Violet
    0xFFEDA100, // Gold
    0xFFEB6834, // Orange
    0xFFE87BA4, // Pink
    0xFF8A9793, // Slate Grey
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddOrEditCategoryDialog(BuildContext context, {CategoryModel? existing}) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final budgetCtrl = TextEditingController(
      text: existing?.budgetLimit != null ? CurrencyFormatter.formatNumber(existing!.budgetLimit!) : '',
    );
    bool isExpense = existing?.isExpense ?? (_tabController.index == 0);
    int selectedColor = existing?.colorValue ?? _availableColors[0];
    int selectedIconCode = existing?.iconCodePoint ?? IconHelper.library.first.codePoint;
    String iconQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 20,
                  end: 20,
                  top: 16,
                  bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 16,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        existing == null
                            ? l10n.addCategory
                            : l10n.editCategory,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),

                      // Type Selector (Expense vs Income)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setSheetState(() => isExpense = true),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isExpense
                                        ? AppColors.coral.withOpacity(0.18)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    border: isExpense
                                        ? Border.all(color: AppColors.coral)
                                        : null,
                                  ),
                                  child: Text(
                                    l10n.expense,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: isExpense ? AppColors.coral : AppColors.textSecondaryDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: () => setSheetState(() => isExpense = false),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: !isExpense
                                        ? AppColors.emerald.withOpacity(0.18)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    border: !isExpense
                                        ? Border.all(color: AppColors.emerald)
                                        : null,
                                  ),
                                  child: Text(
                                    l10n.income,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: !isExpense ? AppColors.emerald : AppColors.textSecondaryDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category Name
                      TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.categoryName,
                          prefixIcon: const Icon(Icons.label_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Optional Budget Limit
                      if (isExpense) ...[
                        TextField(
                          controller: budgetCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [ThousandsSeparatorInputFormatter()],
                          decoration: InputDecoration(
                            labelText: l10n.categoryBudget,
                            hintText: '۰ تومان (اختیاری)',
                            prefixIcon: const Icon(Icons.speed_rounded),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Color Palette
                      Text(
                        'انتخاب رنگ',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _availableColors.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final col = _availableColors[idx];
                            final isSel = selectedColor == col;
                            return InkWell(
                              onTap: () => setSheetState(() => selectedColor = col),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Color(col),
                                  shape: BoxShape.circle,
                                  border: isSel
                                      ? Border.all(color: Colors.white, width: 3)
                                      : null,
                                  boxShadow: isSel
                                      ? [BoxShadow(color: Color(col).withOpacity(0.5), blurRadius: 6)]
                                      : null,
                                ),
                                child: isSel
                                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Icon Picker Grid with Search
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'انتخاب نماد و آیکون (${CurrencyFormatter.formatDigits(IconHelper.library.length, usePersianDigits: true)})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Color(selectedColor).withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              IconHelper.getIcon(selectedIconCode),
                              size: 20,
                              color: Color(selectedColor),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'جستجوی آیکون (مثلاً غذا، سفر، بانک، ورزش...)',
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (v) => setSheetState(() => iconQuery = v.trim().toLowerCase()),
                      ),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (_) {
                          final filteredIcons = iconQuery.isEmpty
                              ? IconHelper.library
                              : IconHelper.library.where((entry) {
                                  return entry.categoryFa.toLowerCase().contains(iconQuery) ||
                                      entry.keywords.toLowerCase().contains(iconQuery);
                                }).toList();
                          return Container(
                            height: 180,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            ),
                            child: filteredIcons.isEmpty
                                ? Center(
                                    child: Text(
                                      'آیکونی یافت نشد',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  )
                                : GridView.builder(
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 6,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                    ),
                                    itemCount: filteredIcons.length,
                                    itemBuilder: (context, idx) {
                                      final entry = filteredIcons[idx];
                                      final isSel = selectedIconCode == entry.codePoint;
                                      return InkWell(
                                        onTap: () => setSheetState(() => selectedIconCode = entry.codePoint),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: isSel ? Color(selectedColor).withOpacity(0.2) : Colors.transparent,
                                            borderRadius: BorderRadius.circular(10),
                                            border: isSel ? Border.all(color: Color(selectedColor), width: 1.5) : null,
                                          ),
                                          child: Icon(
                                            entry.icon,
                                            size: 22,
                                            color: isSel
                                                ? Color(selectedColor)
                                                : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(dialogCtx),
                              child: Text(l10n.cancel),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(selectedColor),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                final name = nameCtrl.text.trim();
                                final provider = context.read<AppProvider>();
                                if (name.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(provider.isPersian ? 'نام دسته‌بندی الزامی است' : 'Category name is required'),
                                      backgroundColor: AppColors.coral,
                                    ),
                                  );
                                  return;
                                }

                                final isDuplicate = provider.categories.any(
                                  (c) => c.id != existing?.id && c.isExpense == isExpense && c.name.trim().toLowerCase() == name.toLowerCase(),
                                );
                                if (isDuplicate) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(provider.isPersian ? 'دسته‌بندی با این نام قبلاً ایجاد شده است' : 'A category with this name already exists'),
                                      backgroundColor: AppColors.coral,
                                    ),
                                  );
                                  return;
                                }

                                final double? budgetVal = budgetCtrl.text.trim().isNotEmpty
                                    ? CurrencyFormatter.parseAmount(budgetCtrl.text)
                                    : null;
                                if (existing == null) {
                                  final newCat = CategoryModel(
                                    id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                                    name: name,
                                    iconCodePoint: selectedIconCode,
                                    colorValue: selectedColor,
                                    isExpense: isExpense,
                                    budgetLimit: budgetVal,
                                  );
                                  provider.addCategory(newCat);
                                } else {
                                  final updated = existing.copyWith(
                                    name: name,
                                    iconCodePoint: selectedIconCode,
                                    colorValue: selectedColor,
                                    isExpense: isExpense,
                                    budgetLimit: budgetVal,
                                  );
                                  provider.updateCategory(updated);
                                }
                                Navigator.pop(dialogCtx);
                              },
                              child: Text(l10n.save),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCategory(BuildContext context, CategoryModel cat) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteCategory),
        content: Text(l10n.deleteCategoryConfirmWithName(cat.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral, foregroundColor: Colors.white),
            onPressed: () {
              context.read<AppProvider>().deleteCategory(cat.id);
              Navigator.pop(ctx);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currencyName;

    final expenseCategories = provider.categories.where((c) => c.isExpense).toList();
    final incomeCategories = provider.categories.where((c) => !c.isExpense).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.manageCategories,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                IconButton(
                  onPressed: () => _showAddOrEditCategoryDialog(context),
                  icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.emerald, size: 26),
                  tooltip: l10n.addCategory,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tab Bar (Expense vs Income)
            TabBar(
              controller: _tabController,
              labelColor: AppColors.emerald,
              unselectedLabelColor: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight,
              indicatorColor: AppColors.emerald,
              tabs: [
                Tab(text: '${l10n.expenseCategories} (${expenseCategories.length})'),
                Tab(text: '${l10n.incomeCategories} (${incomeCategories.length})'),
              ],
            ),
            const SizedBox(height: 12),

            // Tab View List
            SizedBox(
              height: 380,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCategoryList(context, expenseCategories, isDark, currency),
                  _buildCategoryList(context, incomeCategories, isDark, currency),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, List<CategoryModel> cats, bool isDark, String currency) {
    final l10n = context.l10n;
    final isPersian = context.read<AppProvider>().isPersian;
    if (cats.isEmpty) {
      return Center(
        child: Text(
          l10n.noCategoriesInSection,
          style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
        ),
      );
    }

    return ListView.separated(
      itemCount: cats.length,
      separatorBuilder: (_, __) => Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
      itemBuilder: (context, idx) {
        final cat = cats[idx];
        final parentCat = cat.parentId != null
            ? cats.where((c) => c.id == cat.parentId).firstOrNull
            : null;
        String? subText;
        if (parentCat != null) {
          subText = l10n.subCategoryOf(parentCat.name);
        }
        if (cat.budgetLimit != null && cat.budgetLimit! > 0) {
          final budgetStr = '${l10n.budgetLimit}: ${CurrencyFormatter.formatAmount(cat.budgetLimit!, currency: currency, usePersianDigits: isPersian)}';
          subText = subText != null ? '$subText • $budgetStr' : budgetStr;
        }

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(cat.colorValue).withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              IconHelper.getIcon(cat.iconCodePoint),
              color: Color(cat.colorValue),
              size: 20,
            ),
          ),
          title: Text(
            cat.name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          subtitle: subText != null
              ? Text(
                  subText,
                  style: TextStyle(
                    fontSize: 11,
                    color: cat.budgetLimit != null && cat.budgetLimit! > 0
                        ? AppColors.emerald
                        : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                  ),
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () => _showAddOrEditCategoryDialog(context, existing: cat),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.coral),
                onPressed: () => _confirmDeleteCategory(context, cat),
              ),
            ],
          ),
        );
      },
    );
  }
}
