import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:newbms/screens/Admin/emplyoe/add_employe_screen.dart'; // Adjust path as needed

class ListEmployeeScreen extends StatefulWidget {
  const ListEmployeeScreen({super.key});

  @override
  State<ListEmployeeScreen> createState() => _ListEmployeeScreenState();
}

class _ListEmployeeScreenState extends State<ListEmployeeScreen> {
  bool isLoading = true;
  List<dynamic> employees = [];
  bool _isFabExpanded = false;

  @override
  void initState() {
    super.initState();
    fetchEmployees();
  }

  Future<void> fetchEmployees() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/api/listEmployees'),
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          employees = data['employees'] ?? [];
          isLoading = false;
        });
      } else {
        print("Error fetching employees: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Connection error: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateEmployee(
      int userId, Map<String, dynamic> updatedData) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:8000/api/updateUser/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updatedData),
      );

      var jsonResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonResponse['message'])),
        );
        await fetchEmployees();
        setState(() {});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(jsonResponse['msg'] ?? "Failed to update employee")),
        );
      }
    } catch (e) {
      print("Error updating employee: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _deleteEmployee(int userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Employee?"),
        content: const Text(
          "This action is irreversible.",
          style: TextStyle(color: Colors.red),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text("Delete functionality coming soon")),
              );
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _toggleFab() {
    setState(() {
      _isFabExpanded = !_isFabExpanded;
    });
  }

  void _addEmployee() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to take more space
      builder: (context) => FractionallySizedBox(
        heightFactor:
            0.7, // Opens the sheet at about 70% of the screen height (middle of the page)
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16.0,
            right: 16.0,
            top: 16.0,
          ),
          child: const AddEmployeScreen(),
        ),
      ),
    );
  }

  void _addSalary() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Add Salary functionality coming soon")),
    );
    setState(() => _isFabExpanded = false);
  }

  void _showEditDialog(Map<String, dynamic> employee) {
    TextEditingController nameController =
        TextEditingController(text: employee['user_name']);
    TextEditingController emailController =
        TextEditingController(text: employee['email']);
    TextEditingController phoneController =
        TextEditingController(text: employee['user_tel']);
    TextEditingController presentAddressController =
        TextEditingController(text: employee['user_pre_address']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Employee"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: "Phone Number"),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: presentAddressController,
                  decoration:
                      const InputDecoration(labelText: "Present Address"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _updateEmployee(employee['user_id'], {
                  'user_name': nameController.text,
                  'email': emailController.text,
                  'user_tel': phoneController.text,
                  'user_pre_address': presentAddressController.text,
                });
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showDetailsDialog(Map<String, dynamic> employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Details of ${employee['user_name']}"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Email: ${employee['email'] ?? "N/A"}"),
              Text("Phone: ${employee['user_tel'] ?? "N/A"}"),
              Text("Present Address: ${employee['user_pre_address'] ?? "N/A"}"),
              Text(
                  "Permanent Address: ${employee['user_per_address'] ?? "N/A"}"),
              Text("NID: ${employee['user_nid'] ?? "N/A"}"),
              Text("Designation: ${employee['user_designation'] ?? "N/A"}"),
              Text("Salary: ${employee['user_salary'] ?? "N/A"}"),
              Text("Creation Date: ${employee['user_date_creation'] ?? "N/A"}"),
              Text("Ending Date: ${employee['user_ending_date'] ?? "N/A"}"),
              Text(
                  "Status: ${employee['user_status'] == 1 ? "Active" : "Inactive"}"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : employees.isEmpty
              ? const Center(child: Text("No employees found"))
              : ListView.builder(
                  itemCount: employees.length,
                  itemBuilder: (context, index) {
                    final employee = employees[index];
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey[300],
                          child: ClipOval(
                            child: employee['user_image'] != null &&
                                    employee['user_image'].isNotEmpty
                                ? Image.network(
                                    "http://localhost:8000/storage/users/${employee['user_image']}",
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        "assets/images/avatar.png",
                                        width: 50,
                                        height: 50,
                                      );
                                    },
                                  )
                                : Image.asset(
                                    "assets/images/avatar.png",
                                    width: 50,
                                    height: 50,
                                  ),
                          ),
                        ),
                        title: Text(employee['user_name'] ?? "No Name"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(Icons.email, color: Colors.blue),
                                const SizedBox(width: 10),
                                Text(employee['email'] ?? "N/A"),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(Icons.phone, color: Colors.green),
                                const SizedBox(width: 10),
                                Text(employee['user_tel'] ?? "N/A"),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    color: Colors.orange),
                                const SizedBox(width: 10),
                                Text(employee['user_pre_address'] ?? "N/A"),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(Icons.work, color: Colors.purple),
                                const SizedBox(width: 10),
                                Text(employee['user_designation'] ?? "N/A"),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(Icons.attach_money,
                                    color: Colors.teal),
                                const SizedBox(width: 10),
                                Text(employee['user_salary'] ?? "N/A"),
                              ],
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility,
                                  color: Colors.black),
                              onPressed: () => _showDetailsDialog(employee),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.green),
                              onPressed: () => _showEditDialog(employee),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteEmployee(employee['user_id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_isFabExpanded) ...[
            FloatingActionButton(
              onPressed: _addEmployee,
              backgroundColor: Colors.green,
              mini: true,
              child: const Icon(Icons.person_add),
            ),
            const SizedBox(height: 10),
            FloatingActionButton(
              onPressed: _addSalary,
              backgroundColor: Colors.blue,
              mini: true,
              child: const Icon(Icons.attach_money),
            ),
            const SizedBox(height: 10),
          ],
          FloatingActionButton(
            onPressed: _toggleFab,
            backgroundColor: Colors.teal,
            child: Icon(_isFabExpanded ? Icons.close : Icons.add),
          ),
        ],
      ),
    );
  }
}
