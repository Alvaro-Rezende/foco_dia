import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foco_dia/features/anexos/imagem_service.dart';
import 'package:foco_dia/features/tarefas/tarefa_model.dart';
import 'package:foco_dia/features/tarefas/tarefas_page.dart';
import 'package:foco_dia/features/tarefas/tarefas_view_model.dart';

import 'tarefas_view_model_test.dart';

void main() {
  testWidgets('Exibe erro com botao retry e recupera lista ao clicar', (
    tester,
  ) async {
    final repo = FakeTarefasRepository()..deveFalhar = true;
    final viewModel = TarefasViewModel(
      repository: repo,
      climaService: FakeClimaService(),
      imagemService: ImagemService(),
      uid: 'uid_widget_1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TarefasPage(
          viewModel: viewModel,
          imagemService: ImagemService(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verifica mensagem de erro e botao de recuperacao
    expect(find.text('Falha simulada de rede'), findsOneWidget);
    expect(find.byKey(const Key('botao_retry_tarefas')), findsOneWidget);

    // Restaura rede e aciona retry
    repo.deveFalhar = false;
    await repo.criarTarefa(
      const Tarefa(
        id: '',
        ownerId: 'uid_widget_1',
        titulo: 'Tarefa Recuperada',
      ),
    );

    await tester.tap(find.byKey(const Key('botao_retry_tarefas')));
    await tester.pumpAndSettle();

    expect(find.text('Tarefa Recuperada'), findsOneWidget);
  });
}
