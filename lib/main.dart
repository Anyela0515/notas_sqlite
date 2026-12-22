import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/lista_notas_screen.dart';

Future<void> main() async {
  // Necesario para usar plugins antes de runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final oscuro = prefs.getBool('modoOscuro') ?? false;
  runApp(NotasApp(oscuroInicial: oscuro));
}

class NotasApp extends StatefulWidget {
  final bool oscuroInicial;

  const NotasApp({super.key, required this.oscuroInicial});

  @override
  State<NotasApp> createState() => _NotasAppState();
}

class _NotasAppState extends State<NotasApp> {
  late bool _oscuro = widget.oscuroInicial;

  Future<void> _cambiarTema(bool valor) async {
    setState(() => _oscuro = valor);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('modoOscuro', valor);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mis notas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: _oscuro ? ThemeMode.dark : ThemeMode.light,
      home: ListaNotasScreen(oscuro: _oscuro, alCambiarTema: _cambiarTema),
    );
  }
}
