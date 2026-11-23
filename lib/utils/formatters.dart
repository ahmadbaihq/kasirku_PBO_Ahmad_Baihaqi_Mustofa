import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

final DateFormat _tanggal = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

String formatRupiah(num nilai) => _rupiah.format(nilai);

String formatTanggal(DateTime waktu) => _tanggal.format(waktu.toLocal());
