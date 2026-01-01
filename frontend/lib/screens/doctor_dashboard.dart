import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api.dart';
import '../core/session.dart';
import 'login.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  List<dynamic> data = [];
  List<dynamic> filteredData = [];
  bool loading = true;
  String searchName = "";
  DateTime? selectedDate;


  Future<void> load() async {
    try {
      final r = await http.get(Api.url("doctor_appointments.php"));
      final decoded = jsonDecode(r.body);

      if (mounted) {
        setState(() {
          data = decoded;
          filteredData = decoded;
          loading = false;
        });
      }
    } catch (e) {
      debugPrint("Load error: $e");
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> update(int id, String status) async {
    await http.post(
      Api.url("update_appointment_status.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id, "status": status}),
    );
    load();
  }


  Future<void> logout() async {
    await Session.logout();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
          (route) => false,
    );
  }

  void applyFilters() {
    setState(() {
      filteredData = data.where((item) {
        final nameMatch = item['name']
            .toString()
            .toLowerCase()
            .contains(searchName.toLowerCase());

        final dateMatch = selectedDate == null
            ? true
            : item['appt_date'] ==
            selectedDate!.toIso8601String().split("T")[0];

        return nameMatch && dateMatch;
      }).toList();
    });
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
      applyFilters();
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
      appBar: AppBar(
        title: const Text("Doctor Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Logout"),
                  content:
                  const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(context, true),
                      child: const Text("Logout"),
                    ),
                  ],
                ),
              );

              if (ok == true) {
                logout();
              }
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by patient name",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                searchName = value;
                applyFilters();
              },
            ),
          ),

          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedDate == null
                        ? "Select date"
                        : "Date: ${selectedDate!.toIso8601String().split("T")[0]}",
                  ),
                ),
                IconButton(
                  icon:
                  const Icon(Icons.calendar_today),
                  onPressed: pickDate,
                ),
                if (selectedDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        selectedDate = null;
                        applyFilters();
                      });
                    },
                  ),
              ],
            ),
          ),

          const Divider(),

          Expanded(
            child: filteredData.isEmpty
                ? const Center(
              child:
              Text("No appointments found"),
            )
                : ListView.builder(
              itemCount: filteredData.length,
              itemBuilder: (_, i) {
                final a = filteredData[i];
                return Card(
                  margin:
                  const EdgeInsets.all(8),
                  child: ListTile(
                    title:
                    Text(a['name'] ?? "Unknown"),
                    subtitle: Text(
                      "${a['appt_date']}  ${a['appt_time']}\nStatus: ${a['status']}",
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize:
                      MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.check,
                            color:
                            Colors.green,
                          ),
                          onPressed: () => update(
                            int.parse(
                                a['id']
                                    .toString()),
                            "confirmed",
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color:
                            Colors.red,
                          ),
                          onPressed: () => update(
                            int.parse(
                                a['id']
                                    .toString()),
                            "cancelled",
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
