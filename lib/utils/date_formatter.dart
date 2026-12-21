const List<String> _bulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _bulanLengkap = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// Contoh output: "21 Des 2026 · 22:04"
String formatTanggalWaktu(DateTime dateTime) {
  final local = dateTime.toLocal();
  final bulan = _bulanSingkat[local.month - 1];
  final jam = _twoDigits(local.hour);
  final menit = _twoDigits(local.minute);
  return '${local.day} $bulan ${local.year} · $jam:$menit';
}

/// Contoh output: "21 Desember 2026, 22:04"
String formatTanggalLengkap(DateTime dateTime) {
  final local = dateTime.toLocal();
  final bulan = _bulanLengkap[local.month - 1];
  final jam = _twoDigits(local.hour);
  final menit = _twoDigits(local.minute);
  return '${local.day} $bulan ${local.year}, $jam:$menit';
}
