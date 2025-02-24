import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/scheduler.dart';

class DashbordScrenAdmin extends StatefulWidget {
  const DashbordScrenAdmin({super.key});

  @override
  State<DashbordScrenAdmin> createState() => _DashbordScrenAdminState();
}

class _DashbordScrenAdminState extends State<DashbordScrenAdmin> {
  Map<String, dynamic>? buildingData;
  bool isLoading = true;

  // Method to fetch building data
  Future<void> fetchBuildingData(String buildingId) async {
    try {
      final response = await http.get(Uri.parse('http://localhost:8000/api/buildingdata/$buildingId'));
      if (response.statusCode == 200) {
        setState(() {
          buildingData = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load building data');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching data: $e')),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Safely access context here to get buildingId
    final buildingId = ModalRoute.of(context)?.settings.arguments as String? ?? 'defaultId';
    fetchBuildingData(buildingId);
  }

  @override
  void initState() {
    super.initState();
    // Do not access context here to avoid the error
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : buildingData == null
              ? const Center(child: Text('No data available'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Wrap(
                    spacing: 20.0,
                    runSpacing: 20.0,
                    children: [
                      _buildMenuCard(
                        icon: Icons.person,
                        title: 'Users',
                        count: buildingData!['user'].toString(),
                        onTap: () {
                          // Add navigation or action for Users
                        },
                      ),
                      _buildMenuCard(
                        icon: Icons.work,
                        title: 'Employees',
                        count: buildingData!['employee'].toString(),
                        onTap: () {
                          // Add navigation or action for Employees
                        },
                      ),
                      _buildMenuCard(
                        icon: Icons.person_outline,
                        title: 'Owners',
                        count: buildingData!['owner'].toString(),
                        onTap: () {
                          // Add navigation or action for Owners
                        },
                      ),
                      _buildMenuCard(
                        icon: Icons.group,
                        title: 'Tenants',
                        count: buildingData!['tenant'].toString(),
                        onTap: () {
                          // Add navigation or action for Tenants
                        },
                      ),
                      _buildMenuCard(
                        icon: Icons.report_problem,
                        title: 'Complains',
                        count: buildingData!['complain'].toString(),
                        onTap: () {
                          // Add navigation or action for Complains
                        },
                      ),
                      _buildMenuCard(
                        icon: Icons.apartment,
                        title: 'Units',
                        count: buildingData!['unite'].toString(),
                        onTap: () {
                          // Add navigation or action for Units
                        },
                      ),
                      _buildMenuCard(
                        icon: Icons.layers,
                        title: 'Floors',
                        count: buildingData!['floor'].toString(),
                        onTap: () {
                          // Add navigation or action for Floors
                        },
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String count,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [
                    Colors.blue.withOpacity(0.1),
                    Colors.blue.withOpacity(0.3),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 40,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    count,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        onFocusChange: (hasFocus) {
          setState(() {
            // Trigger rebuild for animation
          });
        },
      ),
    );
  }
}