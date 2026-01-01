import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api.dart';

class Register extends StatefulWidget {
  const Register({super.key});
  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  void msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> register() async {
    if (name.text.isEmpty || email.text.isEmpty || password.text.isEmpty) {
      msg("Fill all fields");
      return;
    }
    if (password.text.length < 6) {
      msg("Password min 6 chars");
      return;
    }

    setState(() => loading = true);

    await http.post(
      Api.url("register.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name.text.trim(),
        "email": email.text.trim(),
        "password": password.text,
      }),
    );

    setState(() => loading = false);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
          TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
          TextField(controller: password, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
          const SizedBox(height: 20),
          loading
              ? const CircularProgressIndicator()
              : ElevatedButton(onPressed: register, child: const Text("Register")),
        ]),
      ),
    );
  }
}
