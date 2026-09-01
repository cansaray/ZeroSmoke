extension IntExtensions on int {
  /// Sayıyı soluna sıfır ekleyerek 2 haneli string'e dönüştürür.
  String get padTwo => toString().padLeft(2, '0');
}
