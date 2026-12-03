import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'tarefa_model.dart';

class CacheResultado {
  final List<Tarefa> tarefas;
  final String? atualizadoEm;

  const CacheResultado({required this.tarefas, this.atualizadoEm});
}

class TarefasLocalSource {
  static const _prefixoDados = 'cache_tarefas_';
  static const _prefixoHora = 'cache_hora_';

  Future<void> salvarCache(String uid, List<Tarefa> tarefas) async {
    final prefs = await SharedPreferences.getInstance();
    final listaMap = tarefas.map((t) => {'id': t.id, ...t.toMap()}).toList();
    final agora = DateTime.now();
    final horaFormatada =
        '${agora.hour.toString().padLeft(2, '0')}:${agora.minute.toString().padLeft(2, '0')}';

    await prefs.setString('$_prefixoDados$uid', jsonEncode(listaMap));
    await prefs.setString('$_prefixoHora$uid', horaFormatada);
  }

  Future<CacheResultado?> lerCache(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefixoDados$uid');
    if (raw == null) return null;

    final hora = prefs.getString('$_prefixoHora$uid');
    final decoded = jsonDecode(raw) as List<dynamic>;
    final tarefas = decoded.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final id = map.remove('id') as String;
      return Tarefa.fromMap(id, map);
    }).toList();

    return CacheResultado(tarefas: tarefas, atualizadoEm: hora);
  }

  Future<void> limparCache(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefixoDados$uid');
    await prefs.remove('$_prefixoHora$uid');
  }
}
