import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

class ListEmployer extends StatefulWidget {
  const ListEmployer({super.key});

  @override
  State<ListEmployer> createState() => _ListEmployerState();
}

class _ListEmployerState extends State<ListEmployer> {
  final Dio dio = Dio();
  List<dynamic> employees = [];
  List<dynamic> filteredEmployees = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchEmployees();
    searchController.addListener(_filterEmployees);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchEmployees() async {
    try {
      final response = await dio.get("http://localhost:8000/api/listEmployees");

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        setState(() {
          employees = response.data['employees'] as List<dynamic>? ?? [];
          filteredEmployees = List.from(employees);
          isLoading = false;
        });
      } else {
        _showError(response.data['message'] ?? "Loading error");
      }
    } catch (e) {
      _showError("Request error: $e");
    }
  }

  void _filterEmployees() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredEmployees = employees.where((employee) {
        return (employee['user_name']?.toLowerCase().contains(query) ??
                false) ||
            (employee['email']?.toLowerCase().contains(query) ?? false) ||
            (employee['national_id']?.toString().contains(query) ?? false) ||
            (employee['phone_number']?.toString().contains(query) ?? false);
      }).toList();
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    setState(() => isLoading = false);
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      _showError("Unable to open email application.");
    }
  }

  Future<void> _launchPhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      _showError("Invalid phone number.");
      return;
    }

    String cleanedNumber = phoneNumber.replaceAll(RegExp(r'[\s-]+'), '');
    final Uri phoneUri = Uri(scheme: 'tel', path: cleanedNumber);

    print("Attempting to call: $cleanedNumber");

    try {
      bool launched = await launchUrl(
        phoneUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        print("Phone call launched successfully");
      } else {
        _showError("Unable to launch call for $cleanedNumber.");
        print("Dialer failed to launch");
      }
    } catch (e) {
      _showError("Error launching call: $e");
      print("Error launching call: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Search for an employee...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredEmployees.isEmpty
                    ? Center(child: Text("No employees found"))
                    : ListView.builder(
                        itemCount: filteredEmployees.length,
                        itemBuilder: (context, index) {
                          final employee = filteredEmployees[index];
                          return Card(
                            margin: const EdgeInsets.all(8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundImage:
                                    employee['user_image'] != null &&
                                            employee['user_image'].isNotEmpty
                                        ? NetworkImage(employee['user_image'])
                                        : null,
                                onBackgroundImageError: (_, __) => null,
                                child: employee['user_image'] == null ||
                                        employee['user_image'].isEmpty
                                    ? Icon(Icons.person)
                                    : null,
                              ),
                              title: Text(
                                employee['user_name'] ?? 'Unknown name',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      "Email: ${employee['email'] ?? 'Not provided'}"),
                                  Text(
                                      "National ID: ${employee['national_id'] ?? 'Not available'}"),
                                  Text(
                                      "Phone: ${employee['phone_number'] ?? 'Not available'}"),
                                  Text(
                                      "Status: ${employee['status'] == 1 ? "✅ Active" : "❌ Inactive"}"),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.email, color: Colors.blue),
                                    onPressed: employee['email'] != null
                                        ? () => _launchEmail(employee['email'])
                                        : null,
                                  ),
                                  IconButton(
                                    icon:
                                        Icon(Icons.phone, color: Colors.green),
                                    onPressed: employee['phone_number'] != null
                                        ? () => _launchPhoneCall(
                                            employee['phone_number'])
                                        : null,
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
