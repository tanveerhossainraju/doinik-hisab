import 'models.dart';

const List<String> _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

const List<String> _monthsBn = [
  'জানুয়ারি',
  'ফেব্রুয়ারি',
  'মার্চ',
  'এপ্রিল',
  'মে',
  'জুন',
  'জুলাই',
  'আগস্ট',
  'সেপ্টেম্বর',
  'অক্টোবর',
  'নভেম্বর',
  'ডিসেম্বর',
];

const List<String> _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class L10n {
  final bool isBn;
  final bool bnDigits;

  const L10n({required this.isBn, required this.bnDigits});

  String t(String bn, String en) => isBn ? bn : en;

  String digits(String input) {
    if (!bnDigits) return input;
    final buf = StringBuffer();
    for (final ch in input.runes) {
      if (ch >= 48 && ch <= 57) {
        buf.write(_bnDigits[ch - 48]);
      } else {
        buf.writeCharCode(ch);
      }
    }
    return buf.toString();
  }

  /// Parses numbers typed in either Bengali (০-৯) or English (0-9) digits.
  static double? parseAmount(String raw) {
    var cleaned = raw.trim().replaceAll(',', '').replaceAll('৳', '').replaceAll(' ', '');
    if (cleaned.isEmpty) return null;
    final buf = StringBuffer();
    for (final ch in cleaned.runes) {
      final s = String.fromCharCode(ch);
      final idx = _bnDigits.indexOf(s);
      if (idx >= 0) {
        buf.write(idx);
      } else {
        buf.write(s);
      }
    }
    return double.tryParse(buf.toString());
  }

  /// Formats integer-style Bangladeshi grouping: 1,25,000
  String formatNumber(num value) {
    final rounded = value.round();
    final isNeg = rounded < 0;
    final s = rounded.abs().toString();
    String grouped;
    if (s.length <= 3) {
      grouped = s;
    } else {
      final last3 = s.substring(s.length - 3);
      var rest = s.substring(0, s.length - 3);
      final parts = <String>[];
      while (rest.length > 2) {
        parts.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) {
        parts.insert(0, rest);
      }
      grouped = '${parts.join(',')},$last3';
    }
    return digits('${isNeg ? '-' : ''}$grouped');
  }

  String taka(num value) {
    final rounded = value.round();
    final isNeg = rounded < 0;
    return '${isNeg ? '-' : ''}৳${formatNumber(rounded.abs())}';
  }

  String monthYear(DateTime dt) {
    final m = isBn ? _monthsBn[dt.month - 1] : _monthsEn[dt.month - 1];
    return '$m ${digits(dt.year.toString())}';
  }

  String shortDate(DateTime dt) {
    final now = DateTime.now();
    if (isSameDay(dt, now)) return isBn ? 'আজ' : 'Today';
    final yesterday = now.subtract(const Duration(days: 1));
    if (isSameDay(dt, yesterday)) return isBn ? 'গতকাল' : 'Yesterday';
    final m = isBn ? _monthsBn[dt.month - 1] : _monthsEn[dt.month - 1].substring(0, 3);
    return '${digits(dt.day.toString())} $m';
  }

  String fullDate(DateTime dt) {
    final m = isBn ? _monthsBn[dt.month - 1] : _monthsEn[dt.month - 1].substring(0, 3);
    return '${digits(dt.day.toString())} $m ${digits(dt.year.toString())}';
  }

  String paymentLabel(String method) {
    switch (method) {
      case 'bkash':
        return isBn ? 'বিকাশ' : 'bKash';
      case 'nagad':
        return isBn ? 'নগদ অ্যাপ' : 'Nagad';
      case 'bank':
        return isBn ? 'ব্যাংক' : 'Bank';
      default:
        return isBn ? 'নগদ' : 'Cash';
    }
  }
}
