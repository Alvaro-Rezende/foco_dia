import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'features/anexos/imagem_service.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/login_page.dart';
import 'features/clima/clima_service.dart';
import 'features/tarefas/tarefas_page.dart';
import 'features/tarefas/tarefas_repository.dart';
import 'features/tarefas/tarefas_view_model.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FocoDiaApp());
}

class FocoDiaApp extends StatelessWidget {
  const FocoDiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return MaterialApp(
      title: 'FocoDia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: StreamBuilder<User?>(
        stream: authService.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            return LoginPage(authService: authService);
          }

          final imagemService = ImagemService();
          final repository = FirestoreTarefasRepository();
          final viewModel = TarefasViewModel(
            repository: repository,
            climaService: ClimaService(),
            imagemService: imagemService,
            uid: user.uid,
          );

          return TarefasPage(
            viewModel: viewModel,
            imagemService: imagemService,
            onLogout: () async {
              await repository.limparSessaoLocal(user.uid);
              await authService.sair();
            },
          );
        },
      ),
    );
  }
}
