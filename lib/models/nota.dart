class Nota {
  final int? id; // null mientras la nota todavía no se guarda
  final String titulo;
  final String contenido;
  final DateTime fecha;
  final bool importante;

  Nota({
    this.id,
    required this.titulo,
    required this.contenido,
    required this.fecha,
    this.importante = false,
  });

  // De objeto a fila de la tabla.
  // SQLite no tiene tipo fecha ni booleano: se guardan como números.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'fecha': fecha.millisecondsSinceEpoch,
      'importante': importante ? 1 : 0,
    };
  }

  // De fila de la tabla a objeto.
  factory Nota.fromMap(Map<String, Object?> map) {
    return Nota(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      contenido: map['contenido'] as String,
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha'] as int),
      importante: map['importante'] == 1,
    );
  }
}
