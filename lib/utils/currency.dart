import 'package:intl/intl.dart';

class Currency {
  static final NumberFormat _formatter =
      NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(dynamic nominal) {
    if (nominal == null) {
      return _formatter.format(0);
    }

    if (nominal is int) {
      return _formatter.format(nominal);
    }

    if (nominal is double) {
      return _formatter.format(nominal);
    }

    if (nominal is num) {
      return _formatter.format(nominal);
    }

    if (nominal is String) {
      final angka = nominal.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );

      return _formatter.format(
        int.tryParse(angka) ?? 0,
      );
    }

    return _formatter.format(0);
  }

  static int toInt(String value) {
    value = value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    return int.tryParse(value) ?? 0;
  }

  static String clean(String value) {
    return value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
  }
}