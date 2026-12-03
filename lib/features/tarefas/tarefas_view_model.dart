import 'package:flutter/foundation.dart';

import '../../core/app_failure.dart';
import '../anexos/imagem_service.dart';
import '../clima/clima_model.dart';
import '../clima/clima_service.dart';
import 'tarefa_model.dart';
import 'tarefas_repository.dart';

sealed class TarefasState {
  const TarefasState();
}

class TarefasLoading extends TarefasState {
  const TarefasLoading();
}

class TarefasEmpty extends TarefasState {
  final bool isOffline;
  const TarefasEmpty({this.isOffline = false});
}

class TarefasSuccess extends TarefasState {
  final List<Tarefa> tarefas;
  final bool isOffline;
  final String? horarioCache;

  const TarefasSuccess({
    required this.tarefas,
    required this.isOffline,
    this.horarioCache,
  });
}

class TarefasError extends TarefasState {
  final String mensagem;
  const TarefasError(this.mensagem);
}

class TarefasViewModel extends ChangeNotifier {
  final TarefasRepository _repository;
  final ClimaService _climaService;
  final ImagemService _imagemService;
  final String uid;

  TarefasState _state = const TarefasLoading();
  TarefasState get state => _state;

  Clima? _clima;
  Clima? get clima => _clima;

  String? _erroClima;
  String? get erroClima => _erroClima;

  int _requestId = 0;

  TarefasViewModel({
    required TarefasRepository repository,
    required ClimaService climaService,
    required ImagemService imagemService,
    required this.uid,
  }) : _repository = repository,
       _climaService = climaService,
       _imagemService = imagemService;

  Future<void> carregarTudo() async {
    await Future.wait([carregarTarefas(), carregarClima()]);
  }

  Future<void> carregarTarefas() async {
    final currentRequest = ++_requestId;
    _state = const TarefasLoading();
    notifyListeners();

    try {
      final resultado = await _repository.listarTarefas(uid);
      if (currentRequest != _requestId) return;

      if (resultado.tarefas.isEmpty) {
        _state = TarefasEmpty(isOffline: resultado.isOffline);
      } else {
        _state = TarefasSuccess(
          tarefas: resultado.tarefas,
          isOffline: resultado.isOffline,
          horarioCache: resultado.horarioCache,
        );
      }
    } on AppFailure catch (e) {
      if (currentRequest != _requestId) return;
      _state = TarefasError(e.message);
    } catch (_) {
      if (currentRequest != _requestId) return;
      _state = const TarefasError('Erro inesperado ao carregar tarefas.');
    }
    notifyListeners();
  }

  Future<void> carregarClima() async {
    _erroClima = null;
    notifyListeners();

    try {
      _clima = await _climaService.buscarClimaAtual();
    } on AppFailure catch (e) {
      _clima = null;
      _erroClima = e.message;
    }
    notifyListeners();
  }

  Future<String?> adicionarTarefa(String titulo, {String? caminhoFoto}) async {
    try {
      final nova = Tarefa(
        id: '',
        ownerId: uid,
        titulo: titulo.trim(),
        caminhoFotoLocal: caminhoFoto,
      );
      await _repository.criarTarefa(nova);
      await carregarTarefas();
      return null;
    } on AppFailure catch (e) {
      return e.message;
    }
  }

  Future<String?> alternarConclusao(Tarefa tarefa) async {
    try {
      final atualizada = tarefa.copyWith(concluida: !tarefa.concluida);
      await _repository.atualizarTarefa(atualizada);
      await carregarTarefas();
      return null;
    } on AppFailure catch (e) {
      return e.message;
    }
  }

  Future<String?> editarTitulo(Tarefa tarefa, String novoTitulo) async {
    try {
      final atualizada = tarefa.copyWith(titulo: novoTitulo.trim());
      await _repository.atualizarTarefa(atualizada);
      await carregarTarefas();
      return null;
    } on AppFailure catch (e) {
      return e.message;
    }
  }

  Future<String?> excluirTarefa(Tarefa tarefa) async {
    try {
      await _repository.removerTarefa(uid, tarefa.id);
      await _imagemService.removerArquivoLocal(tarefa.caminhoFotoLocal);
      await carregarTarefas();
      return null;
    } on AppFailure catch (e) {
      return e.message;
    }
  }
}
