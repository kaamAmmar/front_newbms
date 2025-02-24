import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddOwnerScreen extends StatefulWidget {
  final Function onOwnerAdded; // Callback to refresh the owner list

  const AddOwnerScreen({super.key, required this.onOwnerAdded});

  @override
  State<AddOwnerScreen> createState() => _AddOwnerScreenState();
}

class _AddOwnerScreenState extends State<AddOwnerScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _presentAddressController = TextEditingController();
  final TextEditingController _permanentAddressController = TextEditingController();
  final TextEditingController _unitIdController = TextEditingController();
  bool _isLoading = false;
  int? buildingId;

  @override
  void initState() {
    super.initState();
    _loadBuildingId();
  }

  Future<void> _loadBuildingId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedBuildingId = prefs.getString("building_id");
    if (storedBuildingId != null && storedBuildingId.isNotEmpty) {
      setState(() {
        buildingId = int.tryParse(storedBuildingId);
      });
    }
  }

  Future<void> _addOwner() async {
    if (!_formKey.currentState!.validate() || buildingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/addOwner'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _nameController.text,
          'email': _emailController.text,
          'telephone': _telephoneController.text,
          'cin': _cinController.text,
          'present_address': _presentAddressController.text,
          'permanent_address': _permanentAddressController.text,
          'unit_id': _unitIdController.text,
          'building_id': buildingId.toString(),
        }),
      );

      var jsonResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonResponse['message'])),
        );
        widget.onOwnerAdded(); // Refresh the owner list
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonResponse['errors'] ?? "Failed to add owner")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Add New Owner",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (value) => value!.isEmpty ? "Name is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email"),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value!.isEmpty || !value.contains('@') ? "Valid email is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telephoneController,
                decoration: const InputDecoration(labelText: "Telephone"),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) => value!.isEmpty ? "Telephone is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cinController,
                decoration: const InputDecoration(labelText: "CIN"),
                validator: (value) => value!.isEmpty ? "CIN is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _presentAddressController,
                decoration: const InputDecoration(labelText: "Present Address"),
                validator: (value) => value!.isEmpty ? "Present Address is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _permanentAddressController,
                decoration: const InputDecoration(labelText: "Permanent Address"),
                validator: (value) => value!.isEmpty ? "Permanent Address is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitIdController,
                decoration: const InputDecoration(labelText: "Unit ID"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) => value!.isEmpty ? "Unit ID is required" : null,
              ),
              const SizedBox(height: 16),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _addOwner,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                      child: const Text("Add Owner"),
                    ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}