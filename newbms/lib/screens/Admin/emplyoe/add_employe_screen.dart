import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AddEmployeScreen extends StatefulWidget {
  const AddEmployeScreen({super.key});

  @override
  State<AddEmployeScreen> createState() => _AddEmployeScreenState();
}

class _AddEmployeScreenState extends State<AddEmployeScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nidController = TextEditingController();
  final TextEditingController _presentAddressController = TextEditingController();
  final TextEditingController _permanentAddressController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();

  DateTime? _joinDate;
  DateTime? _endDate;
  bool _isLoading = false;

  // Function to clear dates
  void _clearDates() {
    setState(() {
      _joinDate = null;
      _endDate = null;
    });
  }

  // Function to load the default image from assets
  Future<File> _getDefaultImage() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/avatar.png';
    final image = await rootBundle.load('assets/images/avatar.png');
    final file = File(path);
    await file.writeAsBytes(image.buffer.asUint8List());
    return file;
  }

  // Function to submit the form
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Get the default image file
        final defaultImage = await _getDefaultImage();

        var request = http.MultipartRequest(
          'POST',
          Uri.parse('http://localhost:8000/api/addEmployee'),
        );

        // Add text fields
        request.fields['name'] = _nameController.text;
        request.fields['email'] = _emailController.text;
        request.fields['password'] = _passwordController.text;
        request.fields['nid'] = _nidController.text;
        request.fields['contact'] = _phoneController.text;
        request.fields['presentAddress'] = _presentAddressController.text;
        request.fields['permanentAddress'] = _permanentAddressController.text;
        request.fields['salary_per_month'] = _salaryController.text;
        request.fields['join_date'] = _joinDate!.toIso8601String();
        request.fields['end_date'] = _endDate!.toIso8601String();
        request.fields['designation'] = _designationController.text;
        request.fields['status'] = 'active';

        // Add the default image
        request.files.add(await http.MultipartFile.fromPath(
          'file',
          defaultImage.path,
        ));

        final response = await request.send();
        final responseData = await response.stream.bytesToString();
        print('Response status: ${response.statusCode}');
        print('Response body: $responseData');

        var jsonResponse = json.decode(responseData);

        if (response.statusCode == 200 && jsonResponse['status'] == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Employé ajouté avec succès')),
          );
          Navigator.pop(context);
        } else {
          // Afficher les erreurs spécifiques si elles existent
          String errorMessage = jsonResponse['message'] ?? 
                               jsonResponse['errors']?.toString() ?? 
                               'Erreur lors de l\'ajout de l\'employé';
          
          // Si 'errors' est un objet, essayons d'extraire les messages spécifiques
          if (jsonResponse['errors'] != null && jsonResponse['errors'] is Map) {
            String detailedErrors = '';
            jsonResponse['errors'].forEach((key, value) {
              if (value is List && value.isNotEmpty) {
                detailedErrors += '$key: ${value[0]}\n';
              }
            });
            errorMessage = detailedErrors.isNotEmpty 
                          ? detailedErrors 
                          : errorMessage;
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        }
      } catch (e) {
        print('Error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur de connexion')),
        );
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Employee Name *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Employee Name is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value!.isEmpty) return 'Email is required';
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(value)) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'Employee Password *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                    suffixIcon: const Icon(Icons.visibility_off),
                  ),
                  obscureText: true,
                  validator: (value) =>
                      value!.isEmpty ? 'Password is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nidController,
                  decoration: InputDecoration(
                    labelText: 'National ID *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value!.isEmpty) return 'National ID is required';
                    if (int.tryParse(value) == null)
                      return 'National ID must be a number';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _presentAddressController,
                  decoration: InputDecoration(
                    labelText: 'Present Address *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Present Address is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _permanentAddressController,
                  decoration: InputDecoration(
                    labelText: 'Permanent Address',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        title: Text(_joinDate == null
                            ? 'Starting Date *'
                            : 'Starting Date: ${_joinDate!.toString().split(' ')[0]}'),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _joinDate = picked);
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.blue),
                      onPressed: _clearDates,
                      tooltip: 'Clear Date',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        title: Text(_endDate == null
                            ? 'Ending Date'
                            : 'Ending Date: ${_endDate!.toString().split(' ')[0]}'),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _endDate = picked);
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.blue),
                      onPressed: _clearDates,
                      tooltip: 'Clear Date',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone (With Country Code) *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value!.isEmpty) return 'Phone is required';
                    if (int.tryParse(value) == null)
                      return 'Phone must be a number';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _salaryController,
                  decoration: InputDecoration(
                    labelText: 'Employee Salary *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value!.isEmpty) return 'Salary is required';
                    if (int.tryParse(value) == null)
                      return 'Salary must be a number';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _designationController,
                  decoration: InputDecoration(
                    labelText: 'Designation',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding:
                              const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                        ),
                        child: const Text(
                          'Add Employee',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}