import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart'; // Importation ajoutée pour FilteringTextInputFormatter

class AddFloorBottomSheet extends StatefulWidget {
  const AddFloorBottomSheet({super.key});

  @override
  _AddFloorBottomSheetState createState() => _AddFloorBottomSheetState();
}

class _AddFloorBottomSheetState extends State<AddFloorBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController floorNameController = TextEditingController();
  final TextEditingController floorNumController = TextEditingController();
  final TextEditingController floorAreaController = TextEditingController();
  int buildingId = 0;
  bool elevatorAvailable = false;
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    _loadBuildingId();
  }

  Future<void> _loadBuildingId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      buildingId = int.tryParse(prefs.getString("building_id") ?? "0") ?? 0;
    });
  }

  Future<void> _addFloor() async {
    if (_formKey.currentState!.validate()) {
      try {
        await dio.post(
          "http://localhost:8000/api/addFloor",
          data: {
            "floor_name": floorNameController.text,
            "floor_num": int.tryParse(floorNumController.text) ?? 0,
            "floor_area": int.tryParse(floorAreaController.text) ?? 0,
            "floor_elevator": elevatorAvailable ? 1 : 0,
            "building_id": buildingId,
          },
        );
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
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
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              TextFormField(
                controller: floorNameController,
                decoration: const InputDecoration(labelText: "Floor Name"),
                validator: (value) => value!.isEmpty ? "This field is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: floorNumController,
                decoration: const InputDecoration(labelText: "Floor Number"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Contrôle int
                validator: (value) => value!.isEmpty ? "This field is required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: floorAreaController,
                decoration: const InputDecoration(labelText: "Area (m²)"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Contrôle int
                validator: (value) => value!.isEmpty ? "This field is required" : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text("Elevator:"),
                  Switch(
                    value: elevatorAvailable,
                    onChanged: (value) {
                      setState(() {
                        elevatorAvailable = value;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _addFloor,
                  child: const Text("Add"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}