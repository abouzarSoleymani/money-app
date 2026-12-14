import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/app_provider.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  void _showAddBookDialog(BuildContext context) {
    final controller = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(l10n.createBookDialogTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.bookNameDialogLabel,
              hintText: l10n.bookNameDialogHint,
              prefixIcon: const Icon(Icons.menu_book_rounded),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  context.read<AppProvider>().addBook(text);
                  Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(l10n.createBookAction),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final currency = provider.currencyName;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(l10n.booksManagementTitle),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showAddBookDialog(context),
            icon: const Icon(Icons.add_rounded, color: AppColors.emerald),
            tooltip: l10n.addNewBook,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Contextual Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: AppColors.emerald, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.multiBookBannerTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.multiBookBannerDesc,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Ledger Cards List
              ...provider.books.map((book) {
                final isActive = book.id == provider.activeBookId;
                // Calculate book-specific stats
                final bookAccounts = provider.allAccounts
                    .where((a) => a.bookId == book.id || (a.bookId.isEmpty && book.id == 'book_default'))
                    .toList();
                final bookTransactions = provider.allTransactions
                    .where((t) => t.bookId == book.id || (t.bookId.isEmpty && book.id == 'book_default'))
                    .toList();
                final bookBalance = bookAccounts.fold(0.0, (acc, a) => acc + a.balance);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isActive
                          ? AppColors.emerald
                          : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      width: isActive ? 2 : 1,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.emerald.withOpacity(0.12),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.emerald.withOpacity(0.18)
                                      : (isDark ? AppColors.darkElevated : AppColors.lightElevated),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: isActive ? AppColors.emerald : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isActive ? l10n.activeBookStatus : l10n.secondaryBookStatus,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isActive ? AppColors.emerald : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight),
                                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.emerald.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.emerald.withOpacity(0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.activeBadge,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.emerald),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Metrics Container
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.bookAggregateBalance,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.formatAmount(bookBalance, currency: currency, usePersianDigits: isPersian),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.credit_card_rounded, size: 14, color: AppColors.emerald),
                                const SizedBox(width: 4),
                                Text(
                                  '${CurrencyFormatter.formatDigits(bookAccounts.length, usePersianDigits: isPersian)} ${l10n.connectedAccountsSuffix}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Icon(Icons.swap_horiz_rounded, size: 14, color: AppColors.cyan),
                                const SizedBox(width: 4),
                                Text(
                                  '${CurrencyFormatter.formatDigits(bookTransactions.length, usePersianDigits: isPersian)} ${l10n.transactionsCountSuffix}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Action Button
                      if (!isActive)
                        ElevatedButton.icon(
                          onPressed: () {
                            provider.switchBook(book.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.bookSwitchedToast(book.name))),
                            );
                          },
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                          label: Text(l10n.switchToBookAction),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? AppColors.darkElevated : AppColors.lightBorder,
                            foregroundColor: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _showAddBookDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addNewBookAction),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  side: const BorderSide(color: AppColors.emerald),
                  foregroundColor: AppColors.emerald,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
