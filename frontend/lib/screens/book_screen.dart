import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../core/session.dart';
import '../theme/colors.dart';

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  DateTime selectedDay = DateTime.now();
  List<dynamic> slots = [];
  String? selectedTime;
  bool loading = false;

  Future<void> loadSlots() async {
    try {
      setState(() {
        loading = true;
        selectedTime = null;
      });

      final response = await http.get(
        Api.url(
          "available_slots.php",
          {"date": DateFormat("yyyy-MM-dd").format(selectedDay)},
        ),
      );

      if (response.statusCode == 200) {
        slots = jsonDecode(response.body);
      } else {
        showMsg("Failed to load available slots");
      }
    } catch (_) {
      showMsg("Server connection error");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMsg(String msg, {bool ok = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? AppColors.success : AppColors.danger,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadSlots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Appointment"),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 30)),
              focusedDay: selectedDay,
              selectedDayPredicate: (day) =>
                  isSameDay(day, selectedDay),
              onDaySelected: (day, _) {
                if (day.isBefore(
                    DateTime.now().subtract(const Duration(days: 1)))) {
                  return;
                }
                setState(() => selectedDay = day);
                loadSlots();
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Available Time Slots",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : slots.isEmpty
                ? const Center(
              child: Text(
                "No available slots for this day",
                style: TextStyle(fontSize: 16),
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.3,
              ),
              itemCount: slots.length,
              itemBuilder: (_, index) {
                final slot = slots[index];
                final bool available =
                    slot['available'] == true;
                final String time = slot['time'];
                final bool isSelected =
                    selectedTime == time;

                Color bgColor;
                if (!available) {
                  bgColor =
                      AppColors.danger.withOpacity(0.8);
                } else if (isSelected) {
                  bgColor = AppColors.primary;
                } else {
                  bgColor = AppColors.success;
                }

                return GestureDetector(
                  onTap: !available
                      ? null
                      : () {
                    setState(() {
                      selectedTime = time;
                    });
                  },
                  child: AnimatedContainer(
                    duration:
                    const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    child: Text(
                      time,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedTime == null
                    ? null
                    : () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Confirm Appointment"),
                      content: Text(
                        "Date: ${DateFormat("yyyy-MM-dd").format(selectedDay)}\nTime: $selectedTime",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text("Confirm"),
                        ),
                      ],
                    ),
                  );

                  if (ok != true) return;

                  final user = await Session.get();

                  final r = await http.post(
                    Api.url("book_appointment.php"),
                    body: {
                      "patient_id": user!['id'].toString(),
                      "date": DateFormat("yyyy-MM-dd")
                          .format(selectedDay),
                      "time": selectedTime!,
                    },
                  );

                  final res = jsonDecode(r.body);

                  if (res['success'] == true) {
                    loadSlots();
                    if (!mounted) return;
                    showMsg(
                      "Appointment booked successfully",
                      ok: true,
                    );
                  } else {
                    if (!mounted) return;
                    showMsg(
                      res['message'] ?? "Booking failed",
                    );
                  }
                },
                child: const Text("Confirm Appointment"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
