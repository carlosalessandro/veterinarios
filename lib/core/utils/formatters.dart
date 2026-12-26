import 'package:intl/intl.dart';

/// Formatacao de datas/horas para exibicao (pt-BR: 25/12/2026 14:30).
abstract final class Formatters {
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _time = DateFormat('HH:mm');

  /// Valor em reais: R$ 1.234,56 (sem depender de dados de locale do intl).
  static String money(double value) {
    final fixed = value.abs().toStringAsFixed(2);
    final parts = fixed.split('.');
    final integer = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]}.',
    );
    final sign = value < 0 ? '-' : '';
    return '${sign}R\$ $integer,${parts[1]}';
  }

  static String dateTime(DateTime value) => _dateTime.format(value);
  static String date(DateTime value) => _date.format(value);
  static String time(DateTime value) => _time.format(value);
}
