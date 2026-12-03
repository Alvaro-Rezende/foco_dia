import 'package:flutter/material.dart';

import '../../core/app_failure.dart';
import 'auth_service.dart';

class LoginPage extends StatefulWidget {
  final AuthService authService;

  const LoginPage({super.key, required this.authService});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isCadastro = false;
  bool _carregando = false;
  String? _erro;

  Future<void> _submeter() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      if (_isCadastro) {
        await widget.authService.cadastrar(
          _emailController.text,
          _senhaController.text,
        );
      } else {
        await widget.authService.entrar(
          _emailController.text,
          _senhaController.text,
        );
      }
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FocoDia — Acesso')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isCadastro ? 'Criar nova conta' : 'Entrar na sua conta',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              key: const Key('campo_email'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('campo_senha'),
              controller: _senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha (mín. 6 caracteres)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _erro!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ElevatedButton(
              key: const Key('botao_entrar'),
              onPressed: _carregando ? null : _submeter,
              child: _carregando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isCadastro ? 'Cadastrar' : 'Entrar'),
            ),
            TextButton(
              onPressed: _carregando
                  ? null
                  : () => setState(() {
                      _isCadastro = !_isCadastro;
                      _erro = null;
                    }),
              child: Text(
                _isCadastro
                    ? 'Já tenho conta — Fazer login'
                    : 'Não tem conta? Cadastre-se',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
