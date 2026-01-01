import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api.dart';
import '../core/session.dart';
import 'register.dart';
import 'patient_home.dart';
import 'doctor_dashboard.dart';

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  void msg(String m, {bool ok = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: ok ? Colors.green : Colors.red, content: Text(m)),
    );
  }

  Future<void> login() async {
    if (email.text.isEmpty || password.text.isEmpty) {
      msg("Please enter email and password");
      return;
    }

    setState(() => loading = true);

    final r = await http.post(
      Api.url("login.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email.text.trim(),
        "password": password.text,
      }),
    );

    setState(() => loading = false);

    final j = jsonDecode(r.body);
    if (j['success']) {
      await Session.save(j['user']);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => j['user']['role'] == 'doctor'
              ? const DoctorDashboard()
              : const PatientHome(),
        ),
      );
    } else {
      msg("Incorrect email or password");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.medical_services, size: 60),
                TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
                TextField(controller: password, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
                const SizedBox(height: 20),
                loading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(onPressed: login, child: const Text("Login")),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Register())),
                  child: const Text("Create Account"),
                )
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
