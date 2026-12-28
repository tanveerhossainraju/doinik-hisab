import 'dart:convert';
import 'package:material_ui/material_ui.dart';

class CategoryItem {
  final String id;
  final String labelBn;
  final String labelEn;
  final IconData icon;
  final Color color;
  final double defaultNoRent;
  final double defaultWithRent;
  final List<String> suggestionsBn;
  final List<String> suggestionsEn;

  const CategoryItem({
    required this.id,
    required this.labelBn,
    required this.labelEn,
    required this.icon,
    required this.color,
    required this.defaultNoRent,
    required this.defaultWithRent,
    required this.suggestionsBn,
    required this.suggestionsEn,
  });

  String label(bool isBangla) => isBangla ? labelBn : labelEn;
  List<String> suggestions(bool isBangla) =>
      isBangla ? suggestionsBn : suggestionsEn;
}

const List<CategoryItem> kExpenseCategories = [
  CategoryItem(
    id: 'groceries',
    labelBn: 'বাজার ও রান্না',
    labelEn: 'Groceries',
    icon: Icons.shopping_basket_rounded,
    color: Color(0xFF0D9488),
    defaultNoRent: 10000,
    defaultWithRent: 7500,
    suggestionsBn: ['চাল-ডাল', 'ডিম', 'সবজি', 'মাছ/মুরগি', 'তেল ও মসলা'],
    suggestionsEn: ['Rice/Dal', 'Eggs', 'Vegetables', 'Fish/Chicken', 'Oil'],
  ),
  CategoryItem(
    id: 'baby_7m',
    labelBn: 'ছোট মেয়ে (৭ মাস)',
    labelEn: 'Baby (7m)',
    icon: Icons.child_friendly_rounded,
    color: Color(0xFFEC4899),
    defaultNoRent: 4000,
    defaultWithRent: 3000,
    suggestionsBn: ['ডায়াপার', 'দুধ/ফর্মুলা', 'সুজি/খিচুড়ি', 'ওয়াইপস', 'ডাক্তার'],
    suggestionsEn: ['Diapers', 'Formula', 'Cereal/Khichuri', 'Wipes', 'Doctor'],
  ),
  CategoryItem(
    id: 'toddler_med',
    labelBn: 'বড় মেয়ে ও চিকিৎসা',
    labelEn: 'Toddler & Med',
    icon: Icons.medical_services_rounded,
    color: Color(0xFF8B5CF6),
    defaultNoRent: 2500,
    defaultWithRent: 1500,
    suggestionsBn: ['নাস্তা/ফল', 'ওষুধ', 'ডাক্তার ভিজিট', 'জামা-কাপড়', 'খেলনা/বই'],
    suggestionsEn: ['Snacks/Fruit', 'Medicine', 'Doctor Fee', 'Clothes', 'Toys'],
  ),
  CategoryItem(
    id: 'utilities',
    labelBn: 'বিল ও মোবাইল',
    labelEn: 'Bills & Net',
    icon: Icons.bolt_rounded,
    color: Color(0xFFF59E0B),
    defaultNoRent: 3000,
    defaultWithRent: 2000,
    suggestionsBn: ['বিদ্যুৎ বিল', 'গ্যাস/সিলিন্ডার', 'পানি বিল', 'ওয়াই-ফাই', 'মোবাইল রিচার্জ'],
    suggestionsEn: ['Electricity', 'Gas/Cylinder', 'Water', 'Wi-Fi', 'Recharge'],
  ),
  CategoryItem(
    id: 'transport',
    labelBn: 'যাতায়াত',
    labelEn: 'Transport',
    icon: Icons.directions_bus_rounded,
    color: Color(0xFF3B82F6),
    defaultNoRent: 2000,
    defaultWithRent: 1500,
    suggestionsBn: ['অফিস বাস', 'রিকশা', 'সিএনজি', 'তেল/বাইক', 'ভ্যান'],
    suggestionsEn: ['Office Bus', 'Rickshaw', 'CNG', 'Fuel', 'Auto'],
  ),
  CategoryItem(
    id: 'rent',
    labelBn: 'বাসা ভাড়া',
    labelEn: 'House Rent',
    icon: Icons.home_rounded,
    color: Color(0xFFEF4444),
    defaultNoRent: 0,
    defaultWithRent: 7000,
    suggestionsBn: ['মাসিক বাসা ভাড়া', 'সার্ভিস চার্জ'],
    suggestionsEn: ['Monthly Rent', 'Service Charge'],
  ),
  CategoryItem(
    id: 'household',
    labelBn: 'সংসারের অন্যান্য',
    labelEn: 'Household',
    icon: Icons.cleaning_services_rounded,
    color: Color(0xFF6366F1),
    defaultNoRent: 1000,
    defaultWithRent: 0,
    suggestionsBn: ['সাবান/ডিটারজেন্ট', 'টুথপেস্ট', 'গৃহস্থালি জিনিস', 'মেরামত'],
    suggestionsEn: ['Soap/Detergent', 'Toothpaste', 'Home item', 'Repair'],
  ),
  CategoryItem(
    id: 'savings',
    labelBn: 'জরুরি সঞ্চয়',
    labelEn: 'Savings',
    icon: Icons.savings_rounded,
    color: Color(0xFF10B981),
    defaultNoRent: 1500,
    defaultWithRent: 1500,
    suggestionsBn: ['ডিপিএস/সঞ্চয়', 'জরুরি ফান্ড', 'বিকাশ সেভিংস'],
    suggestionsEn: ['DPS/Savings', 'Emergency Fund', 'bKash Savings'],
  ),
  CategoryItem(
    id: 'other',
    labelBn: 'অন্যান্য খরচ',
    labelEn: 'Other',
    icon: Icons.more_horiz_rounded,
    color: Color(0xFF64748B),
    defaultNoRent: 0,
    defaultWithRent: 0,
    suggestionsBn: ['চা-নাস্তা', 'উপহার/মেহমান', 'ফটোকপি'],
    suggestionsEn: ['Tea/Snacks', 'Gift/Guest', 'Misc'],
  ),
];

const List<CategoryItem> kIncomeCategories = [
  CategoryItem(
    id: 'bonus',
    labelBn: 'বোনাস / ওভারটাইম',
    labelEn: 'Bonus / OT',
    icon: Icons.card_giftcard_rounded,
    color: Color(0xFF059669),
    defaultNoRent: 0,
    defaultWithRent: 0,
    suggestionsBn: ['ওভারটাইম', 'ঈদ বোনাস', 'ইনসেনটিভ'],
    suggestionsEn: ['Overtime', 'Eid Bonus', 'Incentive'],
  ),
  CategoryItem(
    id: 'side_income',
    labelBn: 'বাড়তি আয়',
    labelEn: 'Extra Income',
    icon: Icons.trending_up_rounded,
    color: Color(0xFF0D9488),
    defaultNoRent: 0,
    defaultWithRent: 0,
    suggestionsBn: ['টিউশনি', 'পার্ট-টাইম', 'কাজ'],
    suggestionsEn: ['Tuition', 'Part-time', 'Freelance'],
  ),
  CategoryItem(
    id: 'other_income',
    labelBn: 'অন্যান্য আয়',
    labelEn: 'Other Income',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF2563EB),
    defaultNoRent: 0,
    defaultWithRent: 0,
    suggestionsBn: ['রিফান্ড', 'উপহার', 'বকেয়া টাকা'],
    suggestionsEn: ['Refund', 'Gift', 'Due received'],
  ),
];

CategoryItem findCategory(String id, {bool isIncome = false}) {
  if (isIncome) {
    for (final c in kIncomeCategories) {
      if (c.id == id) return c;
    }
    return kIncomeCategories.last;
  }
  for (final c in kExpenseCategories) {
    if (c.id == id) return c;
  }
  return kExpenseCategories.last;
}

class ExpenseEntry {
  final String id;
  final double amount;
  final bool isIncome;
  final String categoryId;
  final String note;
  final DateTime date;
  final String paymentMethod; // cash, bkash, nagad, bank

  const ExpenseEntry({
    required this.id,
    required this.amount,
    required this.isIncome,
    required this.categoryId,
    required this.note,
    required this.date,
    required this.paymentMethod,
  });

  ExpenseEntry copyWith({
    String? id,
    double? amount,
    bool? isIncome,
    String? categoryId,
    String? note,
    DateTime? date,
    String? paymentMethod,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      isIncome: isIncome ?? this.isIncome,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'isIncome': isIncome,
        'categoryId': categoryId,
        'note': note,
        'date': date.toIso8601String(),
        'paymentMethod': paymentMethod,
      };

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      isIncome: json['isIncome'] as bool? ?? false,
      categoryId: json['categoryId'] as String? ?? 'other',
      note: json['note'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      paymentMethod: json['paymentMethod'] as String? ?? 'cash',
    );
  }
}

class AppSettings {
  final double salary;
  final double loanEmi;
  final int loanMonthsLeft;
  final bool useRentPreset;
  final bool isBangla;
  final bool useBanglaDigits;
  final Set<String> paidLoanMonths;
  final Map<String, double> categoryBudgets;

  const AppSettings({
    required this.salary,
    required this.loanEmi,
    required this.loanMonthsLeft,
    required this.useRentPreset,
    required this.isBangla,
    required this.useBanglaDigits,
    required this.paidLoanMonths,
    required this.categoryBudgets,
  });

  static Map<String, double> presetBudgets({required bool withRent}) {
    return {
      for (final c in kExpenseCategories)
        c.id: withRent ? c.defaultWithRent : c.defaultNoRent,
    };
  }

  factory AppSettings.defaults() {
    return AppSettings(
      salary: 54000,
      loanEmi: 30000,
      loanMonthsLeft: 0,
      useRentPreset: false,
      isBangla: true,
      useBanglaDigits: true,
      paidLoanMonths: {},
      categoryBudgets: presetBudgets(withRent: false),
    );
  }

  double get spendableBudget => (salary - loanEmi).clamp(0, double.infinity);

  AppSettings copyWith({
    double? salary,
    double? loanEmi,
    int? loanMonthsLeft,
    bool? useRentPreset,
    bool? isBangla,
    bool? useBanglaDigits,
    Set<String>? paidLoanMonths,
    Map<String, double>? categoryBudgets,
  }) {
    return AppSettings(
      salary: salary ?? this.salary,
      loanEmi: loanEmi ?? this.loanEmi,
      loanMonthsLeft: loanMonthsLeft ?? this.loanMonthsLeft,
      useRentPreset: useRentPreset ?? this.useRentPreset,
      isBangla: isBangla ?? this.isBangla,
      useBanglaDigits: useBanglaDigits ?? this.useBanglaDigits,
      paidLoanMonths: paidLoanMonths ?? this.paidLoanMonths,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
    );
  }

  Map<String, dynamic> toJson() => {
        'salary': salary,
        'loanEmi': loanEmi,
        'loanMonthsLeft': loanMonthsLeft,
        'useRentPreset': useRentPreset,
        'isBangla': isBangla,
        'useBanglaDigits': useBanglaDigits,
        'paidLoanMonths': paidLoanMonths.toList(),
        'categoryBudgets': categoryBudgets,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final defaults = AppSettings.defaults();
    final rawBudgets = json['categoryBudgets'];
    final budgets = Map<String, double>.from(defaults.categoryBudgets);
    if (rawBudgets is Map) {
      rawBudgets.forEach((k, v) {
        if (v is num) {
          budgets[k.toString()] = v.toDouble();
        }
      });
    }
    final rawPaid = json['paidLoanMonths'];
    final paid = <String>{};
    if (rawPaid is List) {
      for (final item in rawPaid) {
        paid.add(item.toString());
      }
    }
    return AppSettings(
      salary: (json['salary'] as num?)?.toDouble() ?? 54000,
      loanEmi: (json['loanEmi'] as num?)?.toDouble() ?? 30000,
      loanMonthsLeft: (json['loanMonthsLeft'] as num?)?.toInt() ?? 0,
      useRentPreset: json['useRentPreset'] as bool? ?? false,
      isBangla: json['isBangla'] as bool? ?? true,
      useBanglaDigits: json['useBanglaDigits'] as bool? ?? true,
      paidLoanMonths: paid,
      categoryBudgets: budgets,
    );
  }
}

class AppData {
  final AppSettings settings;
  final List<ExpenseEntry> entries;

  const AppData({required this.settings, required this.entries});

  factory AppData.initial() => AppData(
        settings: AppSettings.defaults(),
        entries: const [],
      );

  String toJsonString() => jsonEncode({
        'settings': settings.toJson(),
        'entries': entries.map((e) => e.toJson()).toList(),
      });

  factory AppData.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return AppData.initial();
    }
    final settingsJson = decoded['settings'];
    final entriesJson = decoded['entries'];
    final entries = <ExpenseEntry>[];
    if (entriesJson is List) {
      for (final e in entriesJson) {
        if (e is Map) {
          entries.add(ExpenseEntry.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }
    return AppData(
      settings: settingsJson is Map
          ? AppSettings.fromJson(Map<String, dynamic>.from(settingsJson))
          : AppSettings.defaults(),
      entries: entries,
    );
  }
}

String monthKey(DateTime dt) =>
    '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;
