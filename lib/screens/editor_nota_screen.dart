import 'package:flutter/material.dart';

import '../data/notas_db.dart';
import '../models/nota.dart';

class EditorNotaScreen extends StatefulWidget {
  final Nota? nota; // null = crear, con valor = editar

  const EditorNotaScreen({super.key, this.nota});

  @override
  State<EditorNotaScreen> createState() => _EditorNotaScreenState();
}

class _EditorNotaScreenState extends State<EditorNotaScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.nota?.titulo);
  late final _contenido = TextEditingController(text: widget.nota?.contenido);
  late bool _importante = widget.nota?.importante ?? false;

  @override
  void dispose() {
    _titulo.dispose();
    _contenido.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final nota = Nota(
      id: widget.nota?.id,
      titulo: _titulo.text.trim(),
      contenido: _contenido.text.trim(),
      fecha: DateTime.now(),
      importante: _importante,
    );

    if (widget.nota == null) {
      await NotasDb.crear(nota);
    } else {
      await NotasDb.editar(nota);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nota == null ? 'Nueva nota' : 'Editar nota'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe un título'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contenido,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Contenido',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              title: const Text('Importante'),
              value: _importante,
              onChanged: (v) => setState(() => _importante = v),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
