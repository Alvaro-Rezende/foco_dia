import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/app_failure.dart';
import 'tarefa_model.dart';
import 'tarefas_local_source.dart';

class ListaTarefasResultado {
  final List<Tarefa> tarefas;
  final bool isOffline;
  final String? horarioCache;

  const ListaTarefasResultado({
    required this.tarefas,
    required this.isOffline,
    this.horarioCache,
  });
}

abstract class TarefasRepository {
  Future<ListaTarefasResultado> listarTarefas(String uid);
  Future<void> criarTarefa(Tarefa tarefa);
  Future<void> atualizarTarefa(Tarefa tarefa);
  Future<void> removerTarefa(String uid, String tarefaId);
  Future<void> limparSessaoLocal(String uid);
}

class FirestoreTarefasRepository implements TarefasRepository {
  final FirebaseFirestore _firestore;
  final TarefasLocalSource _localSource;

  FirestoreTarefasRepository({
    FirebaseFirestore? firestore,
    TarefasLocalSource? localSource,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _localSource = localSource ?? TarefasLocalSource();

  CollectionReference get _colecao => _firestore.collection('tarefas');

  @override
  Future<ListaTarefasResultado> listarTarefas(String uid) async {
    try {
      final snapshot = await _colecao
          .where('ownerId', isEqualTo: uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));

      final tarefas = snapshot.docs
          .map(
            (doc) => Tarefa.fromMap(doc.id, doc.data() as Map<String, dynamic>),
          )
          .toList();

      await _localSource.salvarCache(uid, tarefas);
      return ListaTarefasResultado(tarefas: tarefas, isOffline: false);
    } catch (_) {
      final cache = await _localSource.lerCache(uid);
      if (cache != null) {
        return ListaTarefasResultado(
          tarefas: cache.tarefas,
          isOffline: true,
          horarioCache: cache.atualizadoEm,
        );
      }
      throw const AppFailure(
        'Sem conexão com a internet e nenhum dado salvo localmente.',
      );
    }
  }

  @override
  Future<void> criarTarefa(Tarefa tarefa) async {
    try {
      await _colecao.add(tarefa.toMap()).timeout(const Duration(seconds: 5));
    } catch (_) {
      throw const AppFailure(
        'Não foi possível salvar a tarefa. Verifique sua conexão.',
      );
    }
  }

  @override
  Future<void> atualizarTarefa(Tarefa tarefa) async {
    try {
      await _colecao
          .doc(tarefa.id)
          .update(tarefa.toMap())
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      throw const AppFailure('Não foi possível atualizar a tarefa.');
    }
  }

  @override
  Future<void> removerTarefa(String uid, String tarefaId) async {
    try {
      await _colecao.doc(tarefaId).delete().timeout(const Duration(seconds: 5));
    } catch (_) {
      throw const AppFailure('Não foi possível remover a tarefa.');
    }
  }

  @override
  Future<void> limparSessaoLocal(String uid) async {
    await _localSource.limparCache(uid);
  }
}
