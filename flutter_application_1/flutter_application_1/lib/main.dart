import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'firebase_options.dart';
import 'auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final WebViewController controller;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'AuthChannel',
        onMessageReceived: (JavaScriptMessage message) {
          _handleAuthAction(message.message);
        },
      )
      ..loadFlutterAsset('assets/web/loginAndRegister/index.html');
  }

  Future<void> _handleAuthAction(String jsonString) async {
  try {
    final data = jsonDecode(jsonString);
    final String action = data['action'];

    if (action == 'login') {
      await _authService.signIn(
        email: data['email'],
        password: data['password'],
      );
      _goToHome();
    } else if (action == 'register') {
      await _authService.createAccount(
        email: data['email'],
        password: data['password'],
        name: data['name'],
      );
      controller.runJavaScript(
        "showError('Registro exitoso. Revisa tu bandeja de entrada y confirma tu correo antes de iniciar sesión.');"
      );
    } else if (action == 'resetPassword') {
      await _authService.resetPassword(email: data['email']);
      controller.runJavaScript(
        "showError('Te hemos enviado un correo para restablecer tu contraseña. Revisa tu bandeja de entrada.');"
      );
    } else if (action == 'logout') {
      // 1. Cierra sesión en Firebase
      await _authService.signOut();
      // 2. Redirige de vuelta al login
      _goToLogin();
    }
  } catch (e) {
    final cleanError = e
        .toString()
        .replaceAll("'", "\\'")
        .replaceAll('\n', ' ');
    controller.runJavaScript("showError('$cleanError');");
  }
}

// Método para recargar el login
void _goToLogin() {
  controller.loadFlutterAsset('assets/web/loginAndRegister/index.html');
}

  void _goToHome() {
    controller.loadFlutterAsset('assets/web/home/index.html');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Titan Gym',
      home: Scaffold(
        body: SafeArea(
          child: WebViewWidget(controller: controller),
        ),
      ),
    );
  }
}