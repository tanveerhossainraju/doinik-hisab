import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../l10n.dart';
import '../models.dart';

class HomeScreen extends StatelessWidget {
  final L10n l10n;
  final AppSettings settings;
  final DateTime selectedMonth;
  final List<ExpenseEntry> monthEntries;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleLoanPaid;
  final VoidCallback onOpenLedger;
  final VoidCallback onOpenBudgets;
  final ValueChanged<ExpenseEntry> onEditEntry;
  final ValueChanged<ExpenseEntry> onDeleteEntry;

  const HomeScreen({
    super.key,
    required this.l10n,
    required this.settings,
    required this.selectedMonth,
    required this.monthEntries,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onToggleLanguage,
    required this.onToggleLoanPaid,
    required this.onOpenLedger,
    required this.onOpenBudgets,
    required this.onEditEntry,
    required this.onDeleteEntry,
  });

  @override
  Widget build(BuildContext context) {
    final totalExpense = monthEntries
        .where((e) => !e.isIncome)
        .fold<double>(0, (s, e) => s + e.amount);
    final extraIncome = monthEntries
        .where((e) => e.isIncome)
        .fold<double>(0, (s, e) => s + e.amount);

    final now = DateTime.now();
    final todayExpense = monthEntries
        .where((e) => !e.isIncome && isSameDay(e.date, now))
        .fold<double>(0, (s, e) => s + e.amount);

    final spendableTotal = settings.spendableBudget + extraIncome;
    final remaining = spendableTotal - totalExpense;
    final usedRatio = spendableTotal > 0
        ? (totalExpense / spendableTotal).clamp(0.0, 1.5)
        : 0.0;
    final usedPct = spendableTotal > 0
        ? ((totalExpense / spendableTotal) * 100).round()
        : 0;

    final isLoanPaid = settings.paidLoanMonths.contains(monthKey(selectedMonth));

    // Daily safe limit calculation
    final daysInMonth =
        DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    int daysLeft = daysInMonth;
    if (isSameMonth(selectedMonth, now)) {
      daysLeft = math.max(1, daysInMonth - now.day + 1);
    } else if (selectedMonth.isBefore(DateTime(now.year, now.month, 1))) {
      daysLeft = 0;
    }
    final dailySafe =
        (daysLeft > 0 && remaining > 0) ? remaining / daysLeft : 0.0;

    // Weekly Grocery Pace
    final groceryBudget = settings.categoryBudgets['groceries'] ?? 0;
    final weeklyGroceryBudget = groceryBudget / 4.0;
    final weekIdx = isSameMonth(selectedMonth, now)
        ? math.min(4, ((now.day - 1) ~/ 7) + 1)
        : 1;
    final weekStartDay = (weekIdx - 1) * 7 + 1;
    final weekEndDay = weekIdx == 4 ? daysInMonth : weekIdx * 7;
    final weekGrocerySpent = monthEntries
        .where((e) =>
            !e.isIncome &&
            e.categoryId == 'groceries' &&
            e.date.day >= weekStartDay &&
            e.date.day <= weekEndDay)
        .fold<double>(0, (s, e) => s + e.amount);

    final recent = List<ExpenseEntry>.from(monthEntries)
      ..sort((a, b) => b.date.compareTo(a.date));
    final topRecent = recent.take(6).toList();

    final progressColor = usedRatio >= 1.0
        ? const Color(0xFFFF6B6B)
        : usedRatio >= 0.8
            ? const Color(0xFFFCD34D)
            : const Color(0xFF6EE7B7);

    return CustomScrollView(
      slivers: [
        // Top Header
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A5C4F), Color(0xFF0D7A68)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Title + Language Button
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('দৈনিক হিসাব', 'Doinik Hisab'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.t('মাসিক বাজেট ও খরচের খাতা',
                                  'Daily Expense Tracker'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onToggleLanguage,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            l10n.isBn ? 'EN' : 'বাংলা',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Month switcher
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: onPrevMonth,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.chevron_left_rounded,
                            color: Colors.white),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l10n.monthYear(selectedMonth),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onNextMonth,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.chevron_right_rounded,
                            color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Hero Balance Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              remaining >= 0
                                  ? l10n.t('এই মাসে হাতে আছে', 'Remaining Budget')
                                  : l10n.t('বাজেট ছাড়িয়ে গেছে!', 'Over Budget!'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: progressColor.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${l10n.digits(usedPct.toString())}% ${l10n.t('ব্যবহার', 'used')}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.taka(remaining),
                            style: TextStyle(
                              color: remaining >= 0
                                  ? Colors.white
                                  : const Color(0xFFFFD1D1),
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: usedRatio.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(progressColor),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: l10n.t('মাসিক বেতন', 'Salary'),
                                value: l10n.taka(settings.salary),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: l10n.t('ব্যাংক লোন', 'Loan EMI'),
                                value: l10n.taka(settings.loanEmi),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: l10n.t('মোট খরচ', 'Spent'),
                                value: l10n.taka(totalExpense),
                              ),
                            ),
                          ],
                        ),
                        if (extraIncome > 0) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add_circle_outline_rounded,
                                    color: Color(0xFFA7F3D0), size: 15),
                                const SizedBox(width: 6),
                                Text(
                                  '${l10n.t('বাড়তি আয়', 'Extra income')}: +${l10n.taka(extraIncome)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Daily safe limit pill
                  if (daysLeft > 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: remaining >= 0
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              remaining >= 0
                                  ? Icons.lightbulb_outline_rounded
                                  : Icons.warning_amber_rounded,
                              size: 18,
                              color: remaining >= 0
                                  ? const Color(0xFF0D6E5E)
                                  : const Color(0xFFE63946),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              remaining >= 0
                                  ? l10n.t(
                                      'বাকি ${l10n.digits(daysLeft.toString())} দিনে দৈনিক নিরাপদ সীমা: ${l10n.taka(dailySafe)}',
                                      'Safe daily limit (${l10n.digits(daysLeft.toString())} days left): ${l10n.taka(dailySafe)}',
                                    )
                                  : l10n.t(
                                      'এই মাসে ${l10n.taka(remaining.abs())} বেশি খরচ হয়েছে — খরচ কমান',
                                      'Over budget by ${l10n.taka(remaining.abs())} this month',
                                    ),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: remaining >= 0
                                    ? const Color(0xFF0F172A)
                                    : const Color(0xFFB91C1C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        // Quick Action Row: Today's Expense + Loan Paid Toggle
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.today_rounded,
                                size: 16, color: Color(0xFF0D6E5E)),
                            const SizedBox(width: 6),
                            Text(
                              l10n.t('আজকের খরচ', 'Today'),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.taka(todayExpense),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onToggleLoanPaid,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isLoanPaid
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isLoanPaid
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFFFCD34D),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isLoanPaid
                                    ? Icons.check_circle_rounded
                                    : Icons.schedule_rounded,
                                size: 16,
                                color: isLoanPaid
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFD97706),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  l10n.t('লোনের কিস্তি', 'Loan EMI'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isLoanPaid
                                        ? const Color(0xFF047857)
                                        : const Color(0xFFB45309),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isLoanPaid
                                ? l10n.t('পরিশোধিত ✓', 'Paid ✓')
                                : l10n.t('ট্যাপ করে টিক দিন', 'Tap to mark'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isLoanPaid
                                  ? const Color(0xFF065F46)
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Weekly Grocery Pace Card
        if (groceryBudget > 0)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverToBoxAdapter(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onOpenBudgets,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D9488)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.shopping_basket_rounded,
                              size: 18,
                              color: Color(0xFF0D9488),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.t(
                                'সপ্তাহ ${l10n.digits(weekIdx.toString())} বাজার বাজেট',
                                'Week ${l10n.digits(weekIdx.toString())} Grocery Pace',
                              ),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Text(
                            '${l10n.taka(weekGrocerySpent)} / ${l10n.taka(weeklyGroceryBudget)}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: weekGrocerySpent > weeklyGroceryBudget
                                  ? const Color(0xFFE63946)
                                  : const Color(0xFF0D9488),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: weeklyGroceryBudget > 0
                              ? (weekGrocerySpent / weeklyGroceryBudget)
                                  .clamp(0.0, 1.0)
                              : 0,
                          minHeight: 7,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            weekGrocerySpent > weeklyGroceryBudget
                                ? const Color(0xFFE63946)
                                : const Color(0xFF0D9488),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // Recent Entries Header
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 20, 12, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Text(
                  l10n.t('সাম্প্রতিক হিসাব', 'Recent Entries'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                if (monthEntries.isNotEmpty)
                  TextButton(
                    onPressed: onOpenLedger,
                    child: Text(
                      l10n.t('সব দেখুন', 'See all'),
                      style: const TextStyle(
                        color: Color(0xFF0D6E5E),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Recent Entries List / Empty State
        if (topRecent.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 34),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: Color(0xFFECFDF5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        size: 32,
                        color: Color(0xFF0D6E5E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.t('এই মাসে এখনো কোনো হিসাব নেই',
                          'No entries for this month yet'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.t(
                        'নিচের "+ খরচ যোগ" বাটনে ট্যাপ করে আজকের প্রথম খরচটি লিখে ফেলুন।',
                        'Tap "+ Add" below to record your first expense today.',
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList.separated(
              itemCount: topRecent.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = topRecent[index];
                return EntryTile(
                  entry: entry,
                  l10n: l10n,
                  onTap: () => onEditEntry(entry),
                  onDelete: () => onDeleteEntry(entry),
                );
              },
            ),
          ),

        if (topRecent.isEmpty)
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class EntryTile extends StatelessWidget {
  final ExpenseEntry entry;
  final L10n l10n;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const EntryTile({
    super.key,
    required this.entry,
    required this.l10n,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = findCategory(entry.categoryId, isIncome: entry.isIncome);
    final title =
        entry.note.isNotEmpty ? entry.note : cat.label(l10n.isBn);
    final subtitleParts = <String>[
      cat.label(l10n.isBn),
      l10n.shortDate(entry.date),
      l10n.paymentLabel(entry.paymentMethod),
    ];

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFE63946),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' • '),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${entry.isIncome ? '+' : '-'}${l10n.taka(entry.amount)}',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: entry.isIncome
                        ? const Color(0xFF059669)
                        : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
