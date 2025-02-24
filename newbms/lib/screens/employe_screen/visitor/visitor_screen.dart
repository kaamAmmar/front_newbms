import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:newbms/screens/employe_screen/visitor/Add_visitor_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VisitorScreen extends StatefulWidget {
  const VisitorScreen({super.key});

  @override
  State<VisitorScreen> createState() => _VisitorScreenState();
}

class _VisitorScreenState extends State<VisitorScreen> {
  List<dynamic> visitors = [];
  bool isLoading = true;
  int? buildingId; // Changer en nullable pour éviter l'erreur initiale

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadUserData();
    if (buildingId != null && buildingId! > 0) {
      fetchVisitors();
    } else {
      setState(() {
        isLoading = false; // Éviter de bloquer l'UI si buildingId est invalide
      });
    }
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? storedBuildingId =
        int.tryParse(prefs.getString("building_id") ?? "") ?? 0;

    setState(() {
      buildingId = storedBuildingId > 0 ? storedBuildingId : null;
    });
  }

  Future<void> fetchVisitors() async {
    if (buildingId == null || buildingId! <= 0) return;

    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/listVisitors/$buildingId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          visitors = data;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load visitors: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching visitors: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : buildingId == null
            ? const Center(child: Text("No valid building ID found."))
            : visitors.isEmpty
                ? const Center(child: Text("No visitors found."))
                : ListView.builder(
                    itemCount: visitors.length,
                    itemBuilder: (context, index) {
                      final visitor = visitors[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.person, color: Colors.blue),
                                  const SizedBox(width: 8),
                                  Text(
                                    visitor['visit_name'] ?? "No Name",
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(Icons.date_range, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Text("Issue Date: ${visitor['visit_issue_date'] ?? "N/A"}"),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Text("Entry Time: ${visitor['visit_inttime'] ?? "N/A"}"),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(Icons.exit_to_app, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Text("Out Time: ${visitor['visit_outtime'] ?? "N/A"}"),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, color: Colors.orange),
                                  const SizedBox(width: 8),
                                  Text("Address: ${visitor['visit_adress'] ?? "N/A"}"),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(Icons.phone, color: Colors.blueAccent),
                                  const SizedBox(width: 8),
                                  Text("Mobile: ${visitor['visit_mobile'] ?? "N/A"}"),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
    floatingActionButton: buildingId != null
        ? FloatingActionButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) {
                  return AddVisitorScreen(buildingId: buildingId!);
                },
              );
            },
            child: const Icon(Icons.add),
            backgroundColor: Colors.teal,
          )
        : null, // Ne pas afficher le bouton si buildingId est null
  );
}

}
