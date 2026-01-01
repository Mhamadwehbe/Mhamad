import 'package:flutter/material.dart';
import 'book_screen.dart';
import 'appointments.dart';
import '../core/session.dart';
import 'login.dart';

class PatientHome extends StatelessWidget {
  const PatientHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Patient Home"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Session.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const Login()),
                    (_) => false,
              );
            },
          )
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(24),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _card(context, Icons.calendar_today, "Book", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BookScreen()));
          }),
          _card(context, Icons.list, "My Appointments", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAppointments()));
          }),
        ],
      ),
    );
  }

  Widget _card(BuildContext c, IconData i, String t, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(i, size: 40),
          const SizedBox(height: 12),
          Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
