import 'package:cazuela_chapina_app/models/bebida.dart';
import 'package:cazuela_chapina_app/models/tamal.dart';

double obtenerPrecioTamal(Tamal tamal, int tipoVenta) {
  switch (tipoVenta) {
    case 0:
      return (tamal.precioUnidad).toDouble();
    case 1:
      return (tamal.precioMediaDocena).toDouble();
    case 2:
      return (tamal.precioDocena).toDouble();
    default:
      return 0;
  }
}

double obtenerPrecioBebida(Bebida bebida, int tipoVenta) {
  switch (tipoVenta) {
    case 0:
      return (bebida.precioVaso).toDouble();
    case 1:
      return (bebida.precioJarro).toDouble();
    default:
      return 0;
  }
}
