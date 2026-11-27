String formatearPrecio(int centimos, String moneda) {
  final euros = centimos ~/ 100;
  final fraccion = (centimos % 100).toString().padLeft(2, '0');
  final cantidad = '$euros,$fraccion';
  return moneda == 'EUR' ? '$cantidad €' : '$cantidad $moneda';
}
