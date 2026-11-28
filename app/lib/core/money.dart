/// The API sends money as integer poisha (1 taka = 100 poisha), so the app
/// never does float arithmetic on amounts. 100000 -> "৳1000.00".
String formatTaka(int poisha) {
  final taka = poisha ~/ 100;
  final rest = (poisha % 100).toString().padLeft(2, '0');
  return '৳$taka.$rest';
}
