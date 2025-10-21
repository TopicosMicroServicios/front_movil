class InscripcionException implements Exception {
  final String message;
  InscripcionException(this.message);

  @override
  String toString() => 'InscripcionException: $message';
}
