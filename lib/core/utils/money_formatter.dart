String formatRupees(int paise) {
  final rupees = paise.abs() ~/ 100;
  final grouped = rupees.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  final fraction = (paise.abs() % 100).toString().padLeft(2, '0');
  return '${paise < 0 ? '-' : ''}₹$grouped.$fraction';
}

String formatSignedRupees(int paise) =>
    '${paise > 0
        ? '+'
        : paise < 0
        ? '-'
        : ''}${formatRupees(paise.abs())}';
