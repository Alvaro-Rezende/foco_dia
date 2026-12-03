import 'package:flutter_test/flutter_test.dart';
import 'package:foco_dia/core/app_failure.dart';
import 'package:foco_dia/features/anexos/imagem_service.dart';
import 'package:foco_dia/features/clima/clima_model.dart';
import 'package:foco_dia/features/clima/clima_service.dart';
import 'package:foco_dia/features/tarefas/tarefa_model.dart';
import 'package:foco_dia/features/tarefas/tarefas_repository.dart';
import 'package:foco_dia/features/tarefas/tarefas_view_model.dart';

class FakeTarefasRepository implements TarefasRepository {
  bool deveFalhar = false;
  bool retornarOffline = false;
  final List<Tarefa> bancoMemoria = [];

  @override
  Future<ListaTarefasResultado> listarTarefas(String uid) async {
    if (deveFalhar) {
      throw const AppFailure('Falha simulada de rede');
    }
    return ListaTarefasResultado(
      tarefas: List.from(bancoMemoria),
      isOffline: retornarOffline,
      horarioCache: retornarOffline ? '10:30' : null,
    );
  }

  @override
  Future<void> criarTarefa(Tarefa tarefa) async {
    bancoMemoria.add(tarefa.copyWith(id: 'id_${bancoMemoria.length + 1}'));
  }

  @override
  Future<void> atualizarTarefa(Tarefa tarefa) async {
    final idx = bancoMemoria.indexWhere((t) => t.id == tarefa.id);
    if (idx != -1) bancoMemoria[idx] = tarefa;
  }

  @override
  Future<void> removerTarefa(String uid, String tarefaId) async {
    bancoMemoria.removeWhere((t) => t.id == tarefaId);
  }

  @override
  Future<void> limparSessaoLocal(String uid) async {}
}

class FakeClimaService extends ClimaService {
  @override
  Future<Clima> buscarClimaAtual({
    double latitude = -21.245,
    double longitude = -44.999,
  }) async {
    return const Clima(
      temperatura: 24.5,
      velocidadeVento: 10.0,
      codigoClima: 0,
    );
  }
}

void main() {
  test(
    'Deve transitar de erro para sucesso apos retry e carregar tarefa',
    () async {
      final repo = FakeTarefasRepository()..deveFalhar = true;
      final viewModel = TarefasViewModel(
        repository: repo,
        climaService: FakeClimaService(),
        imagemService: ImagemService(),
        uid: 'uid_teste_123',
      );

      // 1. Primeira tentativa falha
      await viewModel.carregarTarefas();
      expect(viewModel.state is TarefasError, isTrue);

      // 2. Simula recuperacao da rede e adiciona tarefa
      repo.deveFalhar = false;
      await repo.criarTarefa(
        const Tarefa(
          id: '',
          ownerId: 'uid_teste_123',
          titulo: 'Estudar Flutter',
        ),
      );

      // 3. Retry conclui em sucesso
      await viewModel.carregarTarefas();
      expect(viewModel.state is TarefasSuccess, isTrue);

      final success = viewModel.state as TarefasSuccess;
      expect(success.tarefas.length, 1);
      expect(success.tarefas.first.titulo, 'Estudar Flutter');
    },
  );
}
