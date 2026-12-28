import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'l10n.dart';
import 'models.dart';
import 'screens/budget_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ledger_screen.dart';
import 'screens/settings_screen.dart';
import 'storage.dart';
import 'widgets/add_entry_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DoinikHisabApp());
}

class DoinikHisabApp extends StatelessWidget {
  const DoinikHisabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'দৈনিক হিসাব',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D6E5E),
          surface: const Color(0xFFF4F7F6),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppData _data = AppData.initial();
  bool _loading = true;
  int _tabIndex = 0;
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  L10n get _l10n => L10n(
        isBn: _data.settings.isBangla,
        bnDigits: _data.settings.useBanglaDigits,
      );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final loaded = await NativeStorage.load();
    if (!mounted) return;
    setState(() {
      _data = loaded;
      _loading = false;
    });
  }

  Future<void> _persist(AppData next) async {
    setState(() => _data = next);
    await NativeStorage.save(next);
  }

  List<ExpenseEntry> get _monthEntries => _data.entries
      .where((e) => isSameMonth(e.date, _selectedMonth))
      .toList();

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
  }

  void _showSnack(String msg, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: action,
      ),
    );
  }

  void _openAddSheet({ExpenseEntry? existing}) {
    final now = DateTime.now();
    final defaultDate = isSameMonth(_selectedMonth, now)
        ? now
        : DateTime(_selectedMonth.year, _selectedMonth.month, 1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEntrySheet(
        l10n: _l10n,
        initialEntry: existing,
        defaultDate: defaultDate,
        onSave: (entry) {
          final updated = List<ExpenseEntry>.from(_data.entries);
          final idx = updated.indexWhere((e) => e.id == entry.id);
          if (idx >= 0) {
            updated[idx] = entry;
          } else {
            updated.add(entry);
          }
          _persist(AppData(settings: _data.settings, entries: updated));
          _selectedMonth = DateTime(entry.date.year, entry.date.month);
          _showSnack(
            idx >= 0
                ? _l10n.t('হিসাব আপডেট হয়েছে', 'Entry updated')
                : _l10n.t('হিসাব সেভ হয়েছে ✓', 'Entry saved ✓'),
          );
        },
        onDelete: existing != null ? () => _deleteEntry(existing) : null,
      ),
    );
  }

  void _deleteEntry(ExpenseEntry entry) {
    final prevEntries = List<ExpenseEntry>.from(_data.entries);
    final updated = _data.entries.where((e) => e.id != entry.id).toList();
    _persist(AppData(settings: _data.settings, entries: updated));
    _showSnack(
      _l10n.t('হিসাব মুছে ফেলা হয়েছে', 'Entry deleted'),
      action: SnackBarAction(
        label: _l10n.t('ফিরিয়ে আনুন', 'Undo'),
        textColor: const Color(0xFF6EE7B7),
        onPressed: () {
          _persist(AppData(settings: _data.settings, entries: prevEntries));
        },
      ),
    );
  }

  void _toggleLoanPaid() {
    final key = monthKey(_selectedMonth);
    final nextSet = Set<String>.from(_data.settings.paidLoanMonths);
    bool markedPaid;
    if (nextSet.contains(key)) {
      nextSet.remove(key);
      markedPaid = false;
    } else {
      nextSet.add(key);
      markedPaid = true;
    }
    HapticFeedback.lightImpact();
    _persist(AppData(
      settings: _data.settings.copyWith(paidLoanMonths: nextSet),
      entries: _data.entries,
    ));
    _showSnack(
      markedPaid
          ? _l10n.t('এই মাসের লোনের কিস্তি পরিশোধিত চিহ্নিত হলো ✓',
              'Marked this month\'s loan EMI as paid ✓')
          : _l10n.t('কিস্তি অপরিশোধিত হিসেবে পরিবর্তন করা হলো',
              'Loan EMI marked as pending'),
    );
  }

  void _updateBudget(String categoryId, double newLimit) {
    final nextBudgets =
        Map<String, double>.from(_data.settings.categoryBudgets);
    nextBudgets[categoryId] = newLimit;
    _persist(AppData(
      settings: _data.settings.copyWith(categoryBudgets: nextBudgets),
      entries: _data.entries,
    ));
    _showSnack(_l10n.t('বাজেট আপডেট হয়েছে', 'Budget updated'));
  }

  void _applyPreset(bool withRent) {
    _persist(AppData(
      settings: _data.settings.copyWith(
        useRentPreset: withRent,
        categoryBudgets: AppSettings.presetBudgets(withRent: withRent),
      ),
      entries: _data.entries,
    ));
    _showSnack(
      withRent
          ? _l10n.t('বাসা ভাড়া সহ বাজেট প্রিসেট চালু হয়েছে',
              'Applied "With Rent" preset')
          : _l10n.t('বাসা ভাড়া ছাড়া বাজেট প্রিসেট চালু হয়েছে',
              'Applied "No Rent" preset'),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A5C4F),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    final l10n = _l10n;
    final pages = [
      HomeScreen(
        l10n: l10n,
        settings: _data.settings,
        selectedMonth: _selectedMonth,
        monthEntries: _monthEntries,
        onPrevMonth: () => _shiftMonth(-1),
        onNextMonth: () => _shiftMonth(1),
        onToggleLanguage: () {
          final nextBn = !_data.settings.isBangla;
          _persist(AppData(
            settings: _data.settings.copyWith(
              isBangla: nextBn,
              useBanglaDigits: nextBn,
            ),
            entries: _data.entries,
          ));
        },
        onToggleLoanPaid: _toggleLoanPaid,
        onOpenLedger: () => setState(() => _tabIndex = 1),
        onOpenBudgets: () => setState(() => _tabIndex = 2),
        onEditEntry: (e) => _openAddSheet(existing: e),
        onDeleteEntry: _deleteEntry,
      ),
      LedgerScreen(
        l10n: l10n,
        selectedMonth: _selectedMonth,
        monthEntries: _monthEntries,
        onPrevMonth: () => _shiftMonth(-1),
        onNextMonth: () => _shiftMonth(1),
        onEditEntry: (e) => _openAddSheet(existing: e),
        onDeleteEntry: _deleteEntry,
      ),
      BudgetScreen(
        l10n: l10n,
        settings: _data.settings,
        selectedMonth: _selectedMonth,
        monthEntries: _monthEntries,
        onPrevMonth: () => _shiftMonth(-1),
        onNextMonth: () => _shiftMonth(1),
        onUpdateBudget: _updateBudget,
      ),
      SettingsScreen(
        l10n: l10n,
        settings: _data.settings,
        selectedMonth: _selectedMonth,
        onUpdateSettings: (s) {
          _persist(AppData(settings: s, entries: _data.entries));
        },
        onApplyPreset: _applyPreset,
        onResetMonth: () {
          final kept = _data.entries
              .where((e) => !isSameMonth(e.date, _selectedMonth))
              .toList();
          _persist(AppData(settings: _data.settings, entries: kept));
          _showSnack(
            l10n.t('এই মাসের হিসাব মুছে ফেলা হয়েছে', 'Month entries cleared'),
          );
        },
        onClearAll: () {
          _persist(AppData.initial());
          _showSnack(
            l10n.t('সব ডেটা রিসেট হয়েছে', 'All data reset'),
          );
        },
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            _tabIndex == 0 ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: IndexedStack(
          index: _tabIndex,
          children: pages,
        ),
        floatingActionButton: _tabIndex == 3
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _openAddSheet(),
                backgroundColor: const Color(0xFF0D6E5E),
                foregroundColor: Colors.white,
                elevation: 4,
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  l10n.t('খরচ যোগ', 'Add'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFD1FAE5),
          elevation: 4,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded,
                  color: Color(0xFF0D6E5E)),
              label: l10n.t('হোম', 'Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long_rounded,
                  color: Color(0xFF0D6E5E)),
              label: l10n.t('হিসাব', 'Entries'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.pie_chart_outline_rounded),
              selectedIcon: const Icon(Icons.pie_chart_rounded,
                  color: Color(0xFF0D6E5E)),
              label: l10n.t('বাজেট', 'Budgets'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded,
                  color: Color(0xFF0D6E5E)),
              label: l10n.t('সেটিংস', 'Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
