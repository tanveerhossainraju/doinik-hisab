import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n.dart';
import '../models.dart';

class AddEntrySheet extends StatefulWidget {
  final L10n l10n;
  final ExpenseEntry? initialEntry;
  final DateTime defaultDate;
  final ValueChanged<ExpenseEntry> onSave;
  final VoidCallback? onDelete;

  const AddEntrySheet({
    super.key,
    required this.l10n,
    this.initialEntry,
    required this.defaultDate,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<AddEntrySheet> {
  late bool _isIncome;
  late String _categoryId;
  late DateTime _selectedDate;
  late String _paymentMethod;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEntry;
    _isIncome = e?.isIncome ?? false;
    _categoryId = e?.categoryId ?? (_isIncome ? 'bonus' : 'groceries');
    _selectedDate = e?.date ?? widget.defaultDate;
    _paymentMethod = e?.paymentMethod ?? 'cash';
    _amountCtrl = TextEditingController(
      text: e != null
          ? (e.amount == e.amount.roundToDouble()
              ? e.amount.round().toString()
              : e.amount.toString())
          : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _addQuickAmount(int delta) {
    final current = L10n.parseAmount(_amountCtrl.text) ?? 0;
    final next = current + delta;
    setState(() {
      _amountCtrl.text = next.round().toString();
      _errorText = null;
    });
    HapticFeedback.selectionClick();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0D6E5E),
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    final parsed = L10n.parseAmount(_amountCtrl.text);
    if (parsed == null || parsed <= 0) {
      setState(() {
        _errorText = widget.l10n.t(
          'সঠিক টাকার পরিমাণ লিখুন',
          'Please enter a valid amount',
        );
      });
      return;
    }

    final entry = ExpenseEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      amount: parsed,
      isIncome: _isIncome,
      categoryId: _categoryId,
      note: _noteCtrl.text.trim(),
      date: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        DateTime.now().hour,
        DateTime.now().minute,
        DateTime.now().second,
      ),
      paymentMethod: _paymentMethod,
    );

    HapticFeedback.lightImpact();
    widget.onSave(entry);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final cats = _isIncome ? kIncomeCategories : kExpenseCategories;
    final activeCat = findCategory(_categoryId, isIncome: _isIncome);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  widget.initialEntry == null
                      ? l10n.t('নতুন হিসাব যোগ করুন', 'Add Entry')
                      : l10n.t('হিসাব পরিবর্তন করুন', 'Edit Entry'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                if (widget.onDelete != null)
                  IconButton(
                    tooltip: l10n.t('মুছে ফেলুন', 'Delete'),
                    onPressed: () {
                      widget.onDelete!();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Color(0xFFE63946)),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Expense / Income Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TypePill(
                      label: l10n.t('খরচ', 'Expense'),
                      icon: Icons.arrow_upward_rounded,
                      selected: !_isIncome,
                      activeColor: const Color(0xFFE63946),
                      onTap: () {
                        setState(() {
                          _isIncome = false;
                          _categoryId = 'groceries';
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: _TypePill(
                      label: l10n.t('বাড়তি আয়', 'Extra Income'),
                      icon: Icons.arrow_downward_rounded,
                      selected: _isIncome,
                      activeColor: const Color(0xFF0D6E5E),
                      onTap: () {
                        setState(() {
                          _isIncome = true;
                          _categoryId = 'bonus';
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Amount Input
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _errorText != null
                      ? const Color(0xFFE63946)
                      : const Color(0xFFCBD5E1),
                  width: 1.4,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    '৳',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _isIncome
                          ? const Color(0xFF0D6E5E)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      autofocus: widget.initialEntry == null,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.digits('0'),
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() => _errorText = null);
                        }
                      },
                    ),
                  ),
                  if (_amountCtrl.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 20),
                      onPressed: () => setState(() => _amountCtrl.clear()),
                    ),
                ],
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 4),
              Text(
                _errorText!,
                style: const TextStyle(
                  color: Color(0xFFE63946),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),

            // Quick amount chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [50, 100, 200, 500, 1000].map((v) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        '+${l10n.digits(v.toString())}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: Color(0xFF0D6E5E),
                        ),
                      ),
                      backgroundColor: const Color(0xFFECFDF5),
                      side: const BorderSide(color: Color(0xFFA7F3D0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onPressed: () => _addQuickAmount(v),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Category Label
            Text(
              l10n.t('খাত নির্বাচন করুন', 'Category'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),

            // Category Grid
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cats.map((cat) {
                final selected = cat.id == _categoryId;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() => _categoryId = cat.id);
                    HapticFeedback.selectionClick();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? cat.color.withValues(alpha: 0.14)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? cat.color : const Color(0xFFE2E8F0),
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat.icon, size: 17, color: cat.color),
                        const SizedBox(width: 6),
                        Text(
                          cat.label(l10n.isBn),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? const Color(0xFF0F172A)
                                : Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Note input
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                hintText: l10n.t('বিবরণ লিখুন (যেমন: ডিম, ডায়াপার, বাস)',
                    'Note (e.g., Eggs, Diapers, Bus)'),
                prefixIcon: const Icon(Icons.edit_note_rounded),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFF0D6E5E), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Note suggestion chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: activeCat.suggestions(l10n.isBn).map((sug) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _noteCtrl.text = sug),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          sug,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Date & Payment row
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 16, color: Color(0xFF0D6E5E)),
                        const SizedBox(width: 6),
                        Text(
                          l10n.shortDate(_selectedDate),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['cash', 'bkash', 'nagad', 'bank'].map((pm) {
                        final sel = pm == _paymentMethod;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              l10n.paymentLabel(pm),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: sel
                                    ? Colors.white
                                    : const Color(0xFF334155),
                              ),
                            ),
                            selected: sel,
                            selectedColor: const Color(0xFF0D6E5E),
                            backgroundColor: const Color(0xFFF1F5F9),
                            showCheckmark: false,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            onSelected: (_) =>
                                setState(() => _paymentMethod = pm),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Save Button
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: _isIncome
                      ? const Color(0xFF059669)
                      : const Color(0xFF0D6E5E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  widget.initialEntry == null
                      ? l10n.t('সেভ করুন', 'Save Entry')
                      : l10n.t('আপডেট করুন', 'Update Entry'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _TypePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? activeColor : Colors.grey.shade600,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? activeColor : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
