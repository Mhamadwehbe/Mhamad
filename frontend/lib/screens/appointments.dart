import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/api.dart';
import '../core/session.dart';

class MyAppointments extends StatefulWidget {
  const MyAppointments({super.key});

  @override
  State<MyAppointments> createState() => _MyAppointmentsState();
}

class _MyAppointmentsState extends State<MyAppointments> {
  List<Map<String, dynamic>> data = [];
  bool loading = true;
  Future<void> load() async {
    setState(() => loading = true);

    final u = await Session.get();
    if (u == null || u['id'] == null) {
      if (mounted) setState(() => loading = false);
      return;
    }

    try {
      final r = await http.get(
        Api.url(
          "my_appointments.php",
          {"patient_id": u['id'].toString()},
        ),
      );

      final decoded = jsonDecode(r.body);
      if (decoded is List) {
        data = decoded
            .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e),
        )
            .toList();
      } else {
        data = [];
      }
    } catch (_) {
      data = [];
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> cancelAppointment(int appointmentId) async {
    final u = await Session.get();
    final patientId = u?['id'];

    if (patientId == null) {
      throw Exception("Session expired");
    }

    final r = await http.post(
      Api.url("cancel_appointment.php"),
      body: {
        "appointment_id": appointmentId.toString(),
        "patient_id": patientId.toString(),
      },
    );

    final res = jsonDecode(r.body);

    if (res is Map && res['success'] == true) {
      await load();
    } else {
      throw Exception(res['message'] ?? "Cancel failed");
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Appointments")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data.isEmpty
          ? const Center(child: Text("No appointments"))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: data.length,
        itemBuilder: (_, i) {
          final Map<String, dynamic> item = data[i];

          final int id = int.parse(item['id'].toString());
          final String status =
          item['status'].toString().toLowerCase();

          Color color;
          if (status == 'confirmed') {
            color = Colors.green;
          } else if (status == 'cancelled') {
            color = Colors.red;
          } else {
            color = Colors.orange;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(
                "${item['appt_date']} • ${item['appt_time']}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                "Status: ${item['status']}",
                style: TextStyle(color: color),
              ),
              trailing: status == 'pending'
                  ? IconButton(
                icon: const Icon(
                  Icons.cancel,
                  color: Colors.red,
                ),
                onPressed: () async {
                  final messenger =
                  ScaffoldMessenger.of(context);

                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(
                          "Cancel Appointment"),
                      content: const Text(
                          "Are you sure you want to cancel this appointment?"),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(
                                  context, false),
                          child: const Text("No"),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(
                                  context, true),
                          child: const Text("Yes"),
                        ),
                      ],
                    ),
                  );

                  if (ok == true) {
                    try {
                      await cancelAppointment(id);
                      if (!mounted) return;

                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                              "Appointment cancelled"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
