import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/services.dart'; // Ajout pour FilteringTextInputFormatter

class AddVisitorScreen extends StatefulWidget {
  final int buildingId;

  const AddVisitorScreen({super.key, required this.buildingId});

  @override
  State<AddVisitorScreen> createState() => _AddVisitorScreenState();
}

class _AddVisitorScreenState extends State<AddVisitorScreen> {
  final TextEditingController _visitNameController = TextEditingController();
  final TextEditingController _visitMobileController = TextEditingController();
  final TextEditingController _visitAdressController = TextEditingController();
  final TextEditingController _visitIssueDateController = TextEditingController();
  TimeOfDay? _entryTime;
  TimeOfDay? _outTime;
  String? unitId;
  String? floorId;
  Map<String, List<Map<String, dynamic>>> floorUnits = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _visitIssueDateController.text = DateTime.now().toString().split(' ')[0];
    _getFloorsAndUnits(widget.buildingId);
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _visitIssueDateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _selectTime(BuildContext context, bool isEntry) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isEntry) {
          _entryTime = picked;
        } else {
          _outTime = picked;
        }
      });
    }
  }

  Future<void> _getFloorsAndUnits(int buildingId) async {
    try {
      final response = await http.get(Uri.parse('http://127.0.0.1:8000/api/list/$buildingId'));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data['data'] != null && data['data'].isNotEmpty) {
          setState(() {
            floorUnits = {};
            for (var unit in data['data']) {
              String floorName = unit['floors']['floor_name'];
              if (!floorUnits.containsKey(floorName)) {
                floorUnits[floorName] = [];
              }
              floorUnits[floorName]!.add(unit);
            }
          });
        } else {
          Fluttertoast.showToast(msg: "No floors or units found for this building.");
        }
      } else {
        Fluttertoast.showToast(msg: "Failed to load floors and units.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error fetching floors and units: $e");
    }
  }

  Future<void> _addVisitor() async {
    if (_visitNameController.text.isEmpty ||
        unitId == null ||
        floorId == null ||
        _entryTime == null ||
        _outTime == null) {
      Fluttertoast.showToast(msg: "All fields are required!");
      return;
    }

    setState(() {
      isLoading = true;
    });

    var formData = {
      'visit_name': _visitNameController.text,
      'unit_id': unitId,
      'visit_mobile': _visitMobileController.text,
      'visit_adress': _visitAdressController.text,
      'visit_inttime': "${_entryTime!.hour}:${_entryTime!.minute}",
      'visit_outtime': "${_outTime!.hour}:${_outTime!.minute}",
      'visit_issue_date': _visitIssueDateController.text,
    };

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/addVisitor'),
        body: formData,
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        Fluttertoast.showToast(msg: data['msg']);
        if (data['status'] == 200) {
          Navigator.pop(context);
        }
      } else {
        Fluttertoast.showToast(msg: "Error adding visitor");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Network error: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      height: MediaQuery.of(context).size.height * 0.75,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                "Add New Visitor",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _visitNameController,
              decoration: const InputDecoration(labelText: "Visitor Name"),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: floorId,
              hint: const Text("Select Floor"),
              onChanged: (value) {
                setState(() {
                  floorId = value;
                });
              },
              items: floorUnits.keys.map((floor) {
                return DropdownMenuItem<String>(
                  value: floor,
                  child: Text(floor),
                );
              }).toList(),
              decoration: const InputDecoration(labelText: "Floor"),
            ),
            const SizedBox(height: 20),
            if (floorId != null)
              DropdownButtonFormField<String>(
                value: unitId,
                hint: const Text("Select Unit"),
                onChanged: (value) {
                  setState(() {
                    unitId = value;
                  });
                },
                items: floorUnits[floorId]!.map((unit) {
                  return DropdownMenuItem<String>(
                    value: unit['unit_id'].toString(),
                    child: Text(unit['unit_name']),
                  );
                }).toList(),
                decoration: const InputDecoration(labelText: "Unit"),
              ),
            const SizedBox(height: 20),
            TextField(
              controller: _visitMobileController,
              decoration: const InputDecoration(labelText: "Phone Number"),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Contrôle pour chiffres uniquement
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _visitAdressController, // Ajout du champ Address qui manquait dans l'UI
              decoration: const InputDecoration(labelText: "Address"),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _visitIssueDateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: "Visit Date",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _selectTime(context, true),
                    child: Text(_entryTime == null
                        ? "Select Entry Time"
                        : "Entry Time: ${_entryTime!.format(context)}"),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _selectTime(context, false),
                    child: Text(_outTime == null
                        ? "Select Exit Time"
                        : "Exit Time: ${_outTime!.format(context)}"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _addVisitor,
                    child: const Text("Add Visitor"),
                  ),
          ],
        ),
      ),
    );
  }
}