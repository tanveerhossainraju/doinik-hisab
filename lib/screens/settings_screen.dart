import 'package:material_ui/material_ui.dart';
import '../l10n.dart';
import '../models.dart';

class SettingsScreen extends StatelessWidget {
  final L10n l10n;
  final AppSettings settings;
  final DateTime selectedMonth;
  final ValueChanged<AppSettings> onUpdateSettings;
  final ValueChanged<bool> onApplyPreset;
  final VoidCallback onResetMonth;
  final VoidCallback onClearAll;

  const SettingsScreen({
    super.key,
    required this.l10n,
    required this.settings,
    required this.selectedMonth,
    required this.onUpdateSettings,
    required this.onApplyPreset,
    required this.onResetMonth,
    required this.onClearAll,
  });

  Future<void> _editNumberDialog(
    BuildContext context, {
    required String title,
    required double current,
    required String prefix,
    required ValueChanged<double> onSave,
  }) async {
    final ctrl = TextEditingController(
      text: current > 0 ? current.round().toString() : '',
    );
    final res = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixText: prefix,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.t('বাতিল', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0D6E5E),
            ),
            onPressed: () {
              final parsed = L10n.parseAmount(ctrl.text) ?? 0;
              Navigator.pop(ctx, parsed < 0 ? 0 : parsed);
            },
            child: Text(l10n.t('সেভ করুন', 'Save')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null) onSave(res);
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmText,
    required VoidCallback onConfirm,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.t('না', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE63946),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Text(
            l10n.t('সেটিংস', 'Settings'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),

          // Salary & Loan Section
          _SectionLabel(l10n.t('আয় ও ব্যাংক লোন', 'Income & Bank Loan')),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.payments_rounded,
                iconColor: const Color(0xFF0D6E5E),
                title: l10n.t('মাসিক বেতন', 'Monthly Salary'),
                trailingText: l10n.taka(settings.salary),
                onTap: () => _editNumberDialog(
                  context,
                  title: l10n.t('মাসিক বেতন লিখুন', 'Edit Monthly Salary'),
                  current: settings.salary,
                  prefix: '৳ ',
                  onSave: (v) => onUpdateSettings(settings.copyWith(salary: v)),
                ),
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.account_balance_rounded,
                iconColor: const Color(0xFFE63946),
                title: l10n.t('ব্যাংক লোনের কিস্তি', 'Monthly Bank Loan EMI'),
                trailingText: l10n.taka(settings.loanEmi),
                onTap: () => _editNumberDialog(
                  context,
                  title: l10n.t('মাসিক লোনের কিস্তি', 'Edit Loan EMI'),
                  current: settings.loanEmi,
                  prefix: '৳ ',
                  onSave: (v) => onUpdateSettings(settings.copyWith(loanEmi: v)),
                ),
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.hourglass_bottom_rounded,
                iconColor: const Color(0xFFF59E0B),
                title: l10n.t('লোনের বাকি মাস (ঐচ্ছিক)', 'Loan Months Remaining'),
                trailingText: settings.loanMonthsLeft > 0
                    ? '${l10n.digits(settings.loanMonthsLeft.toString())} ${l10n.t('মাস', 'mo')}'
                    : l10n.t('সেট করা নেই', 'Not set'),
                onTap: () => _editNumberDialog(
                  context,
                  title: l10n.t('আর কত মাস কিস্তি বাকি?', 'Remaining loan months'),
                  current: settings.loanMonthsLeft.toDouble(),
                  prefix: '',
                  onSave: (v) => onUpdateSettings(
                    settings.copyWith(loanMonthsLeft: v.round()),
                  ),
                ),
              ),
              const Divider(height: 1, indent: 56),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.calculate_rounded,
                        size: 20, color: Color(0xFF0D9488)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.t('হাতে থাকা মাসিক বাজেট', 'Spendable Monthly Budget'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ),
                    Text(
                      l10n.taka(settings.spendableBudget),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D6E5E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Ready Budget Presets
          _SectionLabel(l10n.t('রেডিমেড বাজেট প্রিসেট (২৪,০০০৳)', 'Quick Budget Presets (৳24,000)')),
          Row(
            children: [
              Expanded(
                child: _PresetCard(
                  title: l10n.t('বাসা ভাড়া নেই', 'No Rent'),
                  subtitle: l10n.t(
                    'বাজার ১০k • ছোট মেয়ে ৪k\nবিল ৩k • যাতায়াত ২k',
                    'Grocery 10k • Baby 4k\nBills 3k • Travel 2k',
                  ),
                  selected: !settings.useRentPreset,
                  onTap: () => onApplyPreset(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PresetCard(
                  title: l10n.t('বাসা ভাড়া সহ', 'With Rent (7k)'),
                  subtitle: l10n.t(
                    'ভাড়া ৭k • বাজার ৭.৫k\nছোট মেয়ে ৩k • বিল ২k',
                    'Rent 7k • Grocery 7.5k\nBaby 3k • Bills 2k',
                  ),
                  selected: settings.useRentPreset,
                  onTap: () => onApplyPreset(true),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Display & Language
          _SectionLabel(l10n.t('ভাষা ও প্রদর্শন', 'Language & Display')),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary:
                    const Icon(Icons.translate_rounded, color: Color(0xFF0D6E5E)),
                title: Text(
                  l10n.t('বাংলা ভাষা', 'Bangla Language'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                ),
                subtitle: Text(
                  settings.isBangla ? 'বাংলা চালু আছে' : 'English active',
                  style: const TextStyle(fontSize: 12),
                ),
                value: settings.isBangla,
                activeTrackColor: const Color(0xFF0D6E5E),
                onChanged: (v) =>
                    onUpdateSettings(settings.copyWith(isBangla: v)),
              ),
              const Divider(height: 1, indent: 56),
              SwitchListTile(
                secondary: const Icon(Icons.pin_rounded, color: Color(0xFF3B82F6)),
                title: Text(
                  l10n.t('বাংলা সংখ্যা (১২৩)', 'Bangla Digits (১২৩)'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                ),
                subtitle: Text(
                  settings.useBanglaDigits ? '৳২৪,০০০' : '৳24,000',
                  style: const TextStyle(fontSize: 12),
                ),
                value: settings.useBanglaDigits,
                activeTrackColor: const Color(0xFF0D6E5E),
                onChanged: (v) =>
                    onUpdateSettings(settings.copyWith(useBanglaDigits: v)),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Data Management
          _SectionLabel(l10n.t('ডেটা ব্যবস্থাপনা', 'Data Management')),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.event_busy_rounded,
                iconColor: const Color(0xFFF59E0B),
                title: l10n.t(
                  '${l10n.monthYear(selectedMonth)}-এর হিসাব মুছুন',
                  'Clear ${l10n.monthYear(selectedMonth)} entries',
                ),
                trailingText: '',
                onTap: () => _confirmAction(
                  context,
                  title: l10n.t('এই মাসের হিসাব মুছবেন?', 'Clear this month?'),
                  message: l10n.t(
                    'শুধু ${l10n.monthYear(selectedMonth)} মাসের সব খরচ ও আয়ের হিসাব মুছে যাবে। অন্য মাসের হিসাব থাকবে।',
                    'All entries from ${l10n.monthYear(selectedMonth)} will be permanently removed.',
                  ),
                  confirmText: l10n.t('মুছুন', 'Clear'),
                  onConfirm: onResetMonth,
                ),
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.delete_forever_rounded,
                iconColor: const Color(0xFFE63946),
                title: l10n.t('সব ডেটা রিসেট করুন', 'Reset All App Data'),
                trailingText: '',
                onTap: () => _confirmAction(
                  context,
                  title: l10n.t('সব ডেটা মুছে ফেলবেন?', 'Reset everything?'),
                  message: l10n.t(
                    'সব মাসের হিসাব মুছে যাবে এবং সেটিংস ডিফল্ট (৫৪,০০০৳ বেতন ও ৩০,০০০৳ লোন) হয়ে যাবে।',
                    'All entries will be deleted and settings reset to defaults.',
                  ),
                  confirmText: l10n.t('সব মুছুন', 'Reset'),
                  onConfirm: onClearAll,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Offline Privacy Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_user_rounded,
                    color: Color(0xFF0D6E5E), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('দৈনিক হিসাব • ১০০% অফলাইন',
                            'Doinik Hisab • 100% Offline'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF065F46),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.t(
                          'এই অ্যাপ চালাতে কোনো ইন্টারনেট, লগইন বা অ্যাকাউন্ট লাগে না। আপনার সব হিসাব শুধু আপনার ফোনেই নিরাপদভাবে সেভ থাকে।',
                          'No internet, login, or account needed. All data stays privately on your phone.',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF047857),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String trailingText;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 19),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText.isNotEmpty)
            Text(
              trailingText,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D6E5E),
              ),
            ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
        ],
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PresetCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECFDF5) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFF0D6E5E)
                : const Color(0xFFE2E8F0),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? const Color(0xFF065F46)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle_rounded,
                      size: 18, color: Color(0xFF0D6E5E)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
