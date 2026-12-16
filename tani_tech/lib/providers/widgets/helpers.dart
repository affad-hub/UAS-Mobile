// 1250000 -> Rp1.250.000
String rp(double v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp$b';
}

// 2026-12-14 -> 14 Des 2026
String tgl(String iso) {
  const bln = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return '${d.day} ${bln[d.month - 1]} ${d.year}';
}

// DateTime -> "2026-12-14" (format yang disimpan di database)
String isoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';