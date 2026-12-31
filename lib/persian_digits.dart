/// Formats numeric characters for Persian learner-facing text.
String persianDigits(Object value) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const latin = '0123456789';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().split('').map((char) {
    final index = latin.indexOf(char);
    if (index >= 0) return persian[index];
    final arabicIndex = arabic.indexOf(char);
    return arabicIndex >= 0 ? persian[arabicIndex] : char;
  }).join();
}
