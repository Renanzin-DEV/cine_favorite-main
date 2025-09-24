import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailField = TextEditingController();
  final TextEditingController _senhaField = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _ocultarSenha = true;
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);

    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailField.text.trim(),
        password: _senhaField.text,
      );

      // Se login for sucesso -> navega para Tela de Favoritos
      Navigator.pushReplacementNamed(context, "/favoritos");
    } on FirebaseAuthException catch (e) {
      String msg = "Erro ao fazer login";

      if (e.code == "user-not-found") {
        msg = "Usuário não encontrado!";
      } else if (e.code == "wrong-password") {
        msg = "Senha incorreta!";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Campo de Email
            TextField(
              controller: _emailField,
              decoration: const InputDecoration(labelText: "Email"),
              keyboardType: TextInputType.emailAddress,
            ),

            // Campo de Senha
            TextField(
              controller: _senhaField,
              decoration: InputDecoration(
                labelText: "Senha",
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _ocultarSenha = !_ocultarSenha;
                    });
                  },
                  icon: Icon(
                    _ocultarSenha ? Icons.visibility : Icons.visibility_off,
                  ),
                ),
              ),
              obscureText: _ocultarSenha,
            ),

            const SizedBox(height: 20),

            // Botão de Login
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _login,
                    child: const Text("Entrar"),
                  ),

            const SizedBox(height: 10),

            // Link para Registro
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, "/register");
              },
              child: const Text("Criar conta"),
            ),
          ],
        ),
      ),
    );
  }
}
