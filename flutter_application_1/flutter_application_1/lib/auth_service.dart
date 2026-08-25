// this is the authentication service that handles
// all the authentication related tasks such as sign in, sign out, create account, reset password, update user name,
// delete account and reset user password.
//-------------------------------------------------------------------------------------------------------------------
// Este es el servicio de autenticación que maneja
// todas las tareas relacionadas con la autenticación, como iniciar sesión, cerrar sesión, crear
// cuenta, restablecer contraseña, actualizar nombre de usuario, eliminar cuenta y restablecer contraseña de usuario.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

ValueNotifier<AuthService> authService = ValueNotifier(AuthService());
// sirve para notificar a los widgets que dependen de AuthService cuando hay cambios en el estado de autenticación.
//------------------------------------------------------------------------------------------------------------------
// is for a notifier that notifies widgets that depend on AuthService when there are changes in the authentication state.

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Usuario actual y Stream de estado
  User? get currentUser => _firebaseAuth.currentUser;
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Iniciar sesión (Verifica si el correo ya fue confirmado)
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Bloquear acceso si no ha verificado el correo
      if (credential.user != null && !credential.user!.emailVerified) {
        await _firebaseAuth.signOut();
        throw 'Por favor verifica tu correo electrónico antes de iniciar sesión. Te hemos enviado un enlace.';
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Crear cuenta y enviar enlace de verificación
  Future<UserCredential> createAccount({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      UserCredential credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Si se pasa un nombre, lo actualiza en el perfil de Firebase
      if (name != null && name.isNotEmpty) {
        await credential.user?.updateDisplayName(name);
      }

      // Enviar correo de verificación
      await sendEmailVerification();

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Enviar correo de verificación
  Future<void> sendEmailVerification() async {
    try {
      await currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Comprobar si el usuario actual ha verificado su correo
  Future<bool> isEmailVerified() async {
    final user = currentUser;
    if (user != null) {
      await user.reload(); // Recarga los datos del servidor para ver si cambió el estado
      return user.emailVerified;
    }
    return false;
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  // Restablecer contraseña vía email
  Future<void> resetPassword({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Actualizar nombre
  Future<void> updateUserName({required String displayName}) async {
    await currentUser?.updateDisplayName(displayName);
    await currentUser?.reload(); // Sincroniza los datos locales del usuario
  }

  // Eliminar cuenta
  Future<void> deleteAccount({
    required String email,
    required String password,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No hay un usuario autenticado.');

      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Cambiar contraseña estando logueado
  Future<void> resetUserPassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('No hay un usuario autenticado.');

      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Traductor centralizado de errores de Firebase
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe ninguna cuenta asociada a este correo.';
      case 'wrong-password':
        return 'Credenciales incorrectas. Por favor, verifica tu correo y contraseña.';
      case 'email-already-in-use':
        return 'El correo ya está en uso. Por favor, utiliza otro correo.';
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'weak-password':
        return 'La contraseña es demasiado débil. Por favor, utiliza una contraseña más segura.';
      case 'requires-recent-login':
        return 'Se requiere un inicio de sesión reciente para realizar esta acción. Por favor, vuelve a iniciar sesión e inténtalo de nuevo.';
      case 'too-many-requests':
        return 'Hemos bloqueado las solicitudes de este dispositivo debido a actividad inusual. Inténtalo más tarde.';
      default:
        return 'Ocurrió un error inesperado: ${e.message}';
    }
  }
}