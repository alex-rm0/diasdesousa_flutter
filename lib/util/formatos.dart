import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_PT', symbol: '€', decimalDigits: 2);
final _numero = NumberFormat.decimalPattern('pt_PT');
final _data = DateFormat('dd/MM/yyyy', 'pt_PT');
final _hora = DateFormat('HH:mm', 'pt_PT');

String euros(double v) => _moeda.format(v);

/// Número sem casas decimais desnecessárias (ex.: 3 → "3", 2,5 → "2,5").
String numero(double v) => _numero.format(v);

String formatarData(DateTime d) => _data.format(d);

String hora(DateTime d) => _hora.format(d);

/// Converte texto em número aceitando vírgula ou ponto decimal.
double? lerNumero(String texto) {
  final t = texto.trim().replaceAll(' ', '').replaceAll('€', '').replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}
