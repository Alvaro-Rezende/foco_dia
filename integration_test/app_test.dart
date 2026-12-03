import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:foco_dia/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Jornada E2E: login, criacao e exclusao de tarefa', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Preenche credenciais da conta de teste criada no Firebase Auth
    await tester.enterText(
      find.byKey(const Key('campo_email')),
      'teste.m2@unilavras.edu.br',
    );
    await tester.enterText(find.byKey(const Key('campo_senha')), '123456');
    await tester.tap(find.byKey(const Key('botao_entrar')));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // Abre dialogo e cria tarefa E2E
    await tester.tap(find.byKey(const Key('fab_nova_tarefa')));
    await tester.pumpAndSettle();

    const tituloE2E = 'E2E - Revisar M2';
    await tester.enterText(
      find.byKey(const Key('campo_titulo_tarefa')),
      tituloE2E,
    );
    await tester.tap(find.byKey(const Key('botao_salvar_tarefa')));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verifica se a tarefa apareceu na tela
    expect(find.text(tituloE2E), findsOneWidget);

    // Remove a tarefa para manter o ambiente limpo
    await tester.tap(find.byKey(const Key('excluir_$tituloE2E')));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text(tituloE2E), findsNothing);
  });
}
