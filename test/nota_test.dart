import 'package:flutter_test/flutter_test.dart';
import 'package:notas_sqlite/models/nota.dart';

void main() {
  test('toMap y fromMap convierten la fecha y el booleano', () {
    final original = Nota(
      id: 1,
      titulo: "Reunión con D'Angelo",
      contenido: 'Sala 2',
      fecha: DateTime(2026, 12, 22, 10, 30),
      importante: true,
    );
    final map = original.toMap();
    expect(map['fecha'], original.fecha.millisecondsSinceEpoch);
    expect(map['importante'], 1);

    final copia = Nota.fromMap(map);
    expect(copia.titulo, original.titulo);
    expect(copia.fecha, original.fecha);
    expect(copia.importante, isTrue);
  });
}
