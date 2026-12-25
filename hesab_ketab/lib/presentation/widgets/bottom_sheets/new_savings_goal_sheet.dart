import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../data/models/goal_model.dart';
import '../../../providers/app_provider.dart';

class NewSavingsGoalSheet extends StatefulWidget {
  final GoalModel? existingGoal;

  const NewSavingsGoalSheet({
    super.key,
    this.existingGoal,
  });

  @override
  State<NewSavingsGoalSheet> createState() => _NewSavingsGoalSheetState();
}

class _NewSavingsGoalSheetState extends State<NewSavingsGoalSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _currentController = TextEditingController();

  int _selectedColorValue = AppColors.gold.value;
  int _selectedIconCodePoint = Icons.savings_rounded.codePoint;

  static const List<({IconData icon, String fa, String en})> _goalIcons = [
    (icon: Icons.savings_rounded, fa: 'پس‌انداز', en: 'Savings'),
    (icon: Icons.directions_car_rounded, fa: 'خودرو', en: 'Car'),
    (icon: Icons.home_rounded, fa: 'مسکن', en: 'Home'),
    (icon: Icons.flight_takeoff_rounded, fa: 'سفر', en: 'Travel'),
    (icon: Icons.laptop_mac_rounded, fa: 'لپ‌تاپ', en: 'Laptop'),
    (icon: Icons.phone_iphone_rounded, fa: 'موبایل', en: 'Phone'),
    (icon: Icons.school_rounded, fa: 'تحصیل', en: 'Education'),
    (icon: Icons.fitness_center_rounded, fa: 'ورزش', en: 'Fitness'),
    (icon: Icons.diamond_rounded, fa: 'طلا و سرمایه', en: 'Gold'),
    (icon: Icons.favorite_rounded, fa: 'ازدواج', en: 'Wedding'),
    (icon: Icons.local_hospital_rounded, fa: 'سلامت', en: 'Health'),
    (icon: Icons.card_giftcard_rounded, fa: 'هدیه', en: 'Gift'),
  ];

  void _openFullIconPicker(BuildContext context, bool isPersian, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = IconHelper.library.where((entry) {
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return entry.categoryFa.toLowerCase().contains(q) ||
                  entry.keywords.toLowerCase().contains(q);
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 14,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.68,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isPersian ? 'انتخاب از مجموعه کامل آیکون‌ها' : 'Choose from Full Icon Library',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => setModalState(() => query = v),
                        decoration: InputDecoration(
                          hintText: isPersian ? 'جستجوی آیکون (مثلاً خانه، سفر، طلا...)' : 'Search icon...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final entry = filtered[idx];
                            final isSel = entry.codePoint == _selectedIconCodePoint;
                            final label = entry.keywords.split(' ').first;
                            return InkWell(
                              onTap: () {
                                setState(() => _selectedIconCodePoint = entry.codePoint);
                                Navigator.of(ctx).pop();
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? AppColors.gold.withOpacity(0.18)
                                      : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSel
                                        ? AppColors.gold
                                        : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                    width: isSel ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      entry.icon,
                                      size: 24,
                                      color: isSel
                                          ? AppColors.gold
                                          : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      isPersian ? label : entry.categoryFa,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                        color: isSel
                                            ? AppColors.gold
                                            : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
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

  @override
  void initState() {
    super.initState();
    if (widget.existingGoal != null) {
      final g = widget.existingGoal!;
      _titleController.text = g.title;
      _targetController.text = CurrencyFormatter.formatNumber(g.targetAmount);
      _currentController.text = CurrencyFormatter.formatNumber(g.currentAmount);
      _selectedColorValue = g.colorValue;
      _selectedIconCodePoint = g.iconCodePoint;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _currentController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    final provider = context.read<AppProvider>();
    final l10n = context.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.goalTitlePrompt)),
      );
      return;
    }

    final target = CurrencyFormatter.parseAmount(_targetController.text);
    if (target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.goalAmountPrompt)),
      );
      return;
    }

    final current = CurrencyFormatter.parseAmount(_currentController.text);

    if (widget.existingGoal != null) {
      final updated = widget.existingGoal!.copyWith(
        title: title,
        targetAmount: target,
        currentAmount: current,
        colorValue: _selectedColorValue,
        iconCodePoint: _selectedIconCodePoint,
      );
      provider.updateGoal(updated);
    } else {
      final newGoal = GoalModel(
        id: 'goal_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        targetAmount: target,
        currentAmount: current,
        deadlineDate: DateTime.now().add(const Duration(days: 180)),
        colorValue: _selectedColorValue,
        iconCodePoint: _selectedIconCodePoint,
        bookId: provider.activeBookId,
      );
      provider.addGoal(newGoal);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = provider.currency == 'IRT' ? (isPersian ? 'تومان' : 'Toman') : provider.currency;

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
                  child: const Icon(Icons.stars_rounded, color: AppColors.gold, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.existingGoal == null
                      ? l10n.newGoalSheetTitle
                      : l10n.editGoalSheetTitle,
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
                labelText: l10n.goalTitleLabel,
                prefixIcon: const Icon(Icons.flag_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.finalTargetAmountLabel,
                suffixText: currency,
                prefixIcon: const Icon(Icons.monetization_on_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _currentController,
              keyboardType: TextInputType.number,
              inputFormatters: const [ThousandsSeparatorInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.collectedAmountSoFar,
                hintText: '۰',
                suffixText: currency,
                prefixIcon: const Icon(Icons.account_balance_wallet_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.chooseGoalIcon,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openFullIconPicker(context, isPersian, isDark),
                  icon: const Icon(Icons.apps_rounded, size: 16, color: AppColors.gold),
                  label: Text(
                    isPersian ? 'آیکون‌های بیشتر' : 'More Icons',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            if (!_goalIcons.any((g) => g.icon.codePoint == _selectedIconCodePoint)) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(IconHelper.getIcon(_selectedIconCodePoint), color: AppColors.gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isPersian ? 'آیکون انتخاب‌شده از کتابخانه' : 'Selected from icon library',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.94,
              ),
              itemCount: _goalIcons.length,
              itemBuilder: (context, index) {
                final item = _goalIcons[index];
                final isSel = item.icon.codePoint == _selectedIconCodePoint;
                return InkWell(
                  onTap: () => setState(() => _selectedIconCodePoint = item.icon.codePoint),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.gold.withOpacity(0.18)
                          : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                      borderRadius: BorderRadius.circular(14),
                      border: isSel
                          ? Border.all(color: AppColors.gold, width: 2)
                          : Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          color: isSel
                              ? AppColors.gold
                              : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          size: 24,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isPersian ? item.fa : item.en,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                            color: isSel
                                ? AppColors.gold
                                : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(
                widget.existingGoal == null
                    ? l10n.createSavingsGoalAction
                    : l10n.editGoalAction,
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