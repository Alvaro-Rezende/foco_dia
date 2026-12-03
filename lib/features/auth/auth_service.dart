import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_failure.dart';

class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> entrar(String email, String senha) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_mapearErro(e.code));
    } catch (_) {
      throw const AppFailure('Erro inesperado ao autenticar.');
    }
  }

  Future<void> cadastrar(String email, String senha) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_mapearErro(e.code));
    } catch (_) {
      throw const AppFailure('Erro inesperado ao criar conta.');
    }
  }

  Future<void> sair() async {
    await _auth.signOut();
  }

  String _mapearErro(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Formato de e-mail inválido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      default:
        return 'Falha na autenticação ($code).';
    }
  }
}
