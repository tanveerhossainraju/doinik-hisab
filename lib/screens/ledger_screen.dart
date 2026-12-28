import 'package:material_ui/material_ui.dart';
import '../l10n.dart';
import '../models.dart';
import 'home_screen.dart';

class LedgerScreen extends StatefulWidget {
  final L10n l10n;
  final DateTime selectedMonth;
  final List<ExpenseEntry> monthEntries;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<ExpenseEntry> onEditEntry;
  final ValueChanged<ExpenseEntry> onDeleteEntry;

  const LedgerScreen({
    super.key,
    required this.l10n,
    required this.selectedMonth,
    required this.monthEntries,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onEditEntry,
    required this.onDeleteEntry,
  });

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  String _search = '';
  String _typeFilter = 'all'; // all, expense, income
  String _categoryFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    final filtered = widget.monthEntries.where((e) {
      if (_typeFilter == 'expense' && e.isIncome) return false;
      if (_typeFilter == 'income' && !e.isIncome) return false;
      if (_categoryFilter != 'all' && e.categoryId != _categoryFilter) {
        return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        final cat = findCategory(e.categoryId, isIncome: e.isIncome);
        final hay =
            '${e.note} ${cat.labelBn} ${cat.labelEn} ${l10n.paymentLabel(e.paymentMethod)}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Group by calendar day
    final grouped = <DateTime, List<ExpenseEntry>>{};
    for (final e in filtered) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      grouped.putIfAbsent(key, () => []).add(e);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final filteredExpense = filtered
        .where((e) => !e.isIncome)
        .fold<double>(0, (s, e) => s + e.amount);
    final filteredIncome = filtered
        .where((e) => e.isIncome)
        .fold<double>(0, (s, e) => s + e.amount);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Text(
                  l10n.t('সব হিসাব', 'All Entries'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: widget.onPrevMonth,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Text(
                  l10n.monthYear(widget.selectedMonth),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D6E5E),
                  ),
                ),
                IconButton(
                  onPressed: widget.onNextMonth,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText:
                    l10n.t('খুঁজুন (যেমন: ডিম, ডায়াপার, বিকাশ)', 'Search entries...'),
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Filter Chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterPill(
                  label: l10n.t('সব', 'All'),
                  selected: _typeFilter == 'all' && _categoryFilter == 'all',
                  onTap: () => setState(() {
                    _typeFilter = 'all';
                    _categoryFilter = 'all';
                  }),
                ),
                const SizedBox(width: 6),
                _FilterPill(
                  label: l10n.t('শুধু খরচ', 'Expense'),
                  selected: _typeFilter == 'expense',
                  onTap: () => setState(() {
                    _typeFilter = _typeFilter == 'expense' ? 'all' : 'expense';
                  }),
                ),
                const SizedBox(width: 6),
                _FilterPill(
                  label: l10n.t('বাড়তি আয়', 'Income'),
                  selected: _typeFilter == 'income',
                  onTap: () => setState(() {
                    _typeFilter = _typeFilter == 'income' ? 'all' : 'income';
                  }),
                ),
                const SizedBox(width: 8),
                ...kExpenseCategories.map((cat) {
                  final sel = _categoryFilter == cat.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterPill(
                      label: cat.label(l10n.isBn),
                      selected: sel,
                      accentColor: cat.color,
                      onTap: () => setState(() {
                        _categoryFilter = sel ? 'all' : cat.id;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Summary Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                children: [
                  Text(
                    '${l10n.digits(filtered.length.toString())} ${l10n.t('টি হিসাব', 'entries')}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF065F46),
                    ),
                  ),
                  const Spacer(),
                  if (filteredIncome > 0) ...[
                    Text(
                      '+${l10n.taka(filteredIncome)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    '-${l10n.taka(filteredExpense)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Grouped List
          Expanded(
            child: sortedDays.isEmpty
                ? Center(
                    child: Text(
                      l10n.t('কোনো হিসাব পাওয়া যায়নি', 'No matching entries'),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: sortedDays.length,
                    itemBuilder: (context, idx) {
                      final day = sortedDays[idx];
                      final items = grouped[day]!;
                      final daySpend = items
                          .where((e) => !e.isIncome)
                          .fold<double>(0, (s, e) => s + e.amount);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            child: Row(
                              children: [
                                Text(
                                  l10n.shortDate(day),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.fullDate(day),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                const Spacer(),
                                if (daySpend > 0)
                                  Text(
                                    '-${l10n.taka(daySpend)}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ...items.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: EntryTile(
                                entry: e,
                                l10n: l10n,
                                onTap: () => widget.onEditEntry(e),
                                onDelete: () => widget.onDeleteEntry(e),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? accentColor;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = accentColor ?? const Color(0xFF0D6E5E);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? active : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? active : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
