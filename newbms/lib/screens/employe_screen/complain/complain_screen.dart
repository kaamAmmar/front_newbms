import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:newbms/screens/employe_screen/complain/Add_complain_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ComplainListScreen extends StatefulWidget {
  const ComplainListScreen({super.key});

  @override
  State<ComplainListScreen> createState() => _ComplainListScreenState();
}

class _ComplainListScreenState extends State<ComplainListScreen> {
  List<dynamic> complaints = [];
  bool isLoading = true;
  int? buildingId;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadUserData();
    if (buildingId != null && buildingId! > 0) {
      fetchComplaints();
    } else {
      setState(() {
        isLoading = false;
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

  Future<void> fetchComplaints() async {
    if (buildingId == null || buildingId! <= 0) return;

    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/listComplain/$buildingId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          complaints = data['data']; // Adaptez selon la structure réelle de l'API
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load complaints: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching complaints: $e");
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
              : complaints.isEmpty
                  ? const Center(child: Text("No complaints found."))
                  : ListView.builder(
                      itemCount: complaints.length,
                      itemBuilder: (context, index) {
                        final complaint = complaints[index];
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
                                      complaint['complainer']?['user_name'] ?? "No Name",
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.title, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text("Title: ${complaint['compl_title'] ?? "N/A"}"),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.description, color: Colors.green),
                                    const SizedBox(width: 8),
                                    Text("Description: ${complaint['compl_description'] ?? "N/A"}"),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.date_range, color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Text("Date: ${complaint['compl_date'] ?? "N/A"}"),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, color: Colors.blueAccent),
                                    const SizedBox(width: 8),
                                    Text("Assigned to: ${complaint['employee']?['user_name'] ?? "N/A"}"),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.percent, color: Colors.red),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Status: ${(double.tryParse(complaint['compl_job_status'].toString()) ?? 0) / 100}%",
                                    ),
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
                    return AddComplainEmployeScreen(buildingId: buildingId!);
                  },
                );
              },
              child: const Icon(Icons.add),
              backgroundColor: Colors.teal,
            )
          : null,
    );
  }
}
