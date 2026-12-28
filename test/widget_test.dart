import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doinik_hisab/l10n.dart';
import 'package:doinik_hisab/main.dart';
import 'package:doinik_hisab/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.doinikhisab/native');

  String? storedJson;

  setUp(() {
    storedJson = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'loadData':
          return storedJson;
        case 'saveData':
          storedJson = (call.arguments as Map)['json'] as String?;
          return true;
        case 'shareText':
          return true;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Bengali and English digit parsing and formatting', () {
    expect(L10n.parseAmount('১২,৫০০'), 12500);
    expect(L10n.parseAmount('৳300.50'), 300.5);
    expect(L10n.parseAmount('২৫০'), 250);

    const bn = L10n(isBn: true, bnDigits: true);
    expect(bn.taka(54000), '৳৫৪,০০০');
    expect(bn.taka(125000), '৳১,২৫,০০০');
    expect(bn.taka(-250), '-৳২৫০');

    const en = L10n(isBn: false, bnDigits: false);
    expect(en.taka(24000), '৳24,000');
  });

  test('Both budget presets total exactly 24,000 BDT', () {
    final noRentTotal = AppSettings.presetBudgets(withRent: false)
        .values
        .fold<double>(0, (s, v) => s + v);
    final withRentTotal = AppSettings.presetBudgets(withRent: true)
        .values
        .fold<double>(0, (s, v) => s + v);

    expect(noRentTotal, 24000);
    expect(withRentTotal, 24000);
    expect(AppSettings.defaults().spendableBudget, 24000);
  });

  test('AppData JSON round-trip preserves settings and entries', () {
    final original = AppData(
      settings: AppSettings.defaults().copyWith(
        loanMonthsLeft: 18,
        paidLoanMonths: {'2026-12'},
      ),
      entries: [
        ExpenseEntry(
          id: '1',
          amount: 450,
          isIncome: false,
          categoryId: 'groceries',
          note: 'ডিম ও সবজি',
          date: DateTime(2026, 12, 28, 10, 0),
          paymentMethod: 'cash',
        ),
      ],
    );

    final restored = AppData.fromJsonString(original.toJsonString());
    expect(restored.settings.salary, 54000);
    expect(restored.settings.loanEmi, 30000);
    expect(restored.settings.loanMonthsLeft, 18);
    expect(restored.settings.paidLoanMonths.contains('2026-12'), isTrue);
    expect(restored.entries.length, 1);
    expect(restored.entries.first.note, 'ডিম ও সবজি');
  });

  testWidgets('App renders home screen and saves an expense end-to-end',
      (tester) async {
    await tester.pumpWidget(const DoinikHisabApp());
    await tester.pumpAndSettle();

    expect(find.text('দৈনিক হিসাব'), findsOneWidget);
    expect(find.text('৳২৪,০০০'), findsOneWidget);
    expect(find.text('খরচ যোগ'), findsOneWidget);

    // Tap FAB to open add expense sheet
    await tester.tap(find.text('খরচ যোগ'));
    await tester.pumpAndSettle();

    // Tap quick +৫০০ chip and save
    await tester.tap(find.text('+৫০০'));
    await tester.pump();
    await tester.ensureVisible(find.text('সেভ করুন'));
    await tester.tap(find.text('সেভ করুন'));
    await tester.pumpAndSettle();

    // Balance updated: 24,000 - 500 = 23,500
    expect(find.text('৳২৩,৫০০'), findsOneWidget);
    expect(storedJson, isNotNull);
    expect(storedJson!.contains('500'), isTrue);
  });
}
