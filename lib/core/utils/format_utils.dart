import 'package:intl/intl.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

const List<String> _trMonths = <String>[
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const List<String> _trShortMonths = <String>[
  'Oca',
  'Şub',
  'Mar',
  'Nis',
  'May',
  'Haz',
  'Tem',
  'Ağu',
  'Eyl',
  'Eki',
  'Kas',
  'Ara',
];

String formatTrMonthYear(int year, int month) {
  final idx = (month - 1).clamp(0, 11);
  return '${_trMonths[idx]} $year';
}

String formatWallosDate(DateTime? date) {
  if (date == null) return '-';
  final idx = (date.month - 1).clamp(0, 11);
  return '${date.day} ${_trShortMonths[idx]} ${date.year}';
}

String formatYmd(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatCurrencyAmount(
  double amount,
  WallosCurrency? currency, {
  String fallbackSymbol = '',
  String fallbackCode = '',
}) {
  final formatted = NumberFormat('#,##0.00', 'tr_TR').format(amount);
  final symbol = (currency?.symbol ?? fallbackSymbol).trim();
  final code = (currency?.code ?? fallbackCode).trim();
  if (symbol.isNotEmpty) {
    if (symbol == r'$' || symbol == '€' || symbol == '£') {
      return '$symbol$formatted';
    }
    return '$formatted $symbol';
  }
  if (code.isNotEmpty) {
    return '$formatted $code';
  }
  return formatted;
}
