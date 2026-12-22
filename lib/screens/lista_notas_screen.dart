import 'package:flutter/material.dart';

import '../data/notas_db.dart';
import '../models/nota.dart';
import 'editor_nota_screen.dart';

class ListaNotasScreen extends StatefulWidget {
  final bool oscuro;
  final ValueChanged<bool> alCambiarTema;

  const ListaNotasScreen({
    super.key,
    required this.oscuro,
    required this.alCambiarTema,
  });

  @override
  State<ListaNotasScreen> createState() => _ListaNotasScreenState();
}

class _ListaNotasScreenState extends State<ListaNotasScreen> {
  List<Nota> _notas = [];
  String _busqueda = '';
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final notas = await NotasDb.listar(_busqueda);
    if (!mounted) return;
    setState(() {
      _notas = notas;
      _cargando = false;
    });
  }

  // El mismo editor sirve para crear (sin nota) y para editar (con nota).
  Future<void> _abrirEditor([Nota? nota]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorNotaScreen(nota: nota)),
    );
    _cargar();
  }

  Future<void> _confirmarBorrado(Nota nota) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar nota?'),
        content: Text('Se borrará "${nota.titulo}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    await NotasDb.borrar(nota.id!);
    _cargar();
  }

  String _formatoFecha(DateTime f) {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(f.day)}/${dos(f.month)}/${f.year} ${dos(f.hour)}:${dos(f.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis notas'),
        actions: [
          Icon(widget.oscuro ? Icons.dark_mode : Icons.light_mode),
          Switch(value: widget.oscuro, onChanged: widget.alCambiarTema),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar notas',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (texto) {
                _busqueda = texto;
                _cargar();
              },
            ),
          ),
          Expanded(child: _lista()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirEditor(),
        tooltip: 'Nueva nota',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _lista() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_notas.isEmpty) {
      return Center(
        child: Text(
          _busqueda.isEmpty
              ? 'Todavía no hay notas.\nToca + para crear la primera.'
              : 'No se encontraron notas.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _notas.length,
      itemBuilder: (context, i) {
        final nota = _notas[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: Icon(nota.importante ? Icons.star : Icons.note_outlined),
            title: Text(nota.titulo),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nota.contenido,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(_formatoFecha(nota.fecha)),
              ],
            ),
            onTap: () => _abrirEditor(nota),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Borrar',
              onPressed: () => _confirmarBorrado(nota),
            ),
          ),
        );
      },
    );
  }
}
