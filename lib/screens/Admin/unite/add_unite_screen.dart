import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class AddUniteScreen extends StatefulWidget {
  final VoidCallback onUnitAdded;

  const AddUniteScreen({super.key, required this.onUnitAdded});

  @override
  State<AddUniteScreen> createState() => _AddUniteScreenState();
}

class _AddUniteScreenState extends State<AddUniteScreen> {
  final Dio dio = Dio();
  int? buildingId;
  List<dynamic> floors = [];
  List<dynamic> owners = [];
  String? selectedFloorId;
  String? selectedOwnerId;
  String? selectedTypeUnit;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController rentController = TextEditingController();
  final TextEditingController roomController = TextEditingController();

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
      await _fetchFloors();
      await _fetchOwners();
    } else {
      setState(() {
        buildingId = 0;
      });
    }
  }

  Future<void> _fetchFloors() async {
    if (buildingId == null || buildingId == 0) return;
    try {
      final response = await dio.get(
        "http://localhost:8000/api/listFloorBuilding/$buildingId",
      );
      setState(() {
        floors = response.data is Map ? response.data['data'] ?? [] : response.data;
      });
    } catch (e) {
      print("Error fetching floors: $e");
    }
  }

  Future<void> _fetchOwners() async {
    if (buildingId == null || buildingId == 0) return;
    try {
      final response = await dio.get(
        "http://127.0.0.1:8000/api/listOwnersByBuilding/$buildingId",
      );
      setState(() {
        owners = response.data is Map ? response.data['data'] ?? [] : response.data;
      });
    } catch (e) {
      print("Error fetching owners: $e");
    }
  }

  Future<void> _addUnit() async {
    if (buildingId == null || buildingId == 0 || selectedFloorId == null || selectedOwnerId == null || selectedTypeUnit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    try {
      final response = await dio.post(
        "http://localhost:8000/api/addUnite",
        data: {
          "unit_name": nameController.text,
          "floor_id": selectedFloorId,
          "unit_roomnumber": int.parse(roomController.text),
          "type_unit": selectedTypeUnit,
          "user_id": selectedOwnerId,
          "unit_rent_per_month": int.parse(rentController.text), // Changé en int
          "building_id": buildingId,
          "unit_area": int.parse(areaController.text),
          "unit_status": 0,
          "unit_added_date": DateTime.now().toIso8601String().split('T')[0],
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unit added successfully")),
        );
        widget.onUnitAdded();
        Navigator.pop(context);
      } else if (response.statusCode == 400) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("A unit with this name already exists on this floor")),
        );
      } else if (response.statusCode == 422) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All fields are required")),
        );
      }
    } catch (e) {
      print("Error adding unit: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding unit: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add a Unit",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Unit Name"),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedFloorId,
              decoration: const InputDecoration(labelText: "Floor"),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text("Choose a floor"),
                ),
                ...floors.map<DropdownMenuItem<String>>((floor) {
                  return DropdownMenuItem<String>(
                    value: floor['floor_id'].toString(),
                    child: Text(floor['floor_name']),
                  );
                }).toList(),
              ],
              onChanged: (value) => setState(() => selectedFloorId = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedTypeUnit,
              decoration: const InputDecoration(labelText: "Unit Type"),
              items: const [
                DropdownMenuItem(value: null, child: Text("Choose a type")),
                DropdownMenuItem(value: "A", child: Text("Apartment")),
                DropdownMenuItem(value: "H", child: Text("House")),
                DropdownMenuItem(value: "O", child: Text("Office")),
                DropdownMenuItem(value: "S", child: Text("Store")),
              ],
              onChanged: (value) => setState(() => selectedTypeUnit = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedOwnerId,
              decoration: const InputDecoration(labelText: "Owner"),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text("Choose an owner"),
                ),
                ...owners.map<DropdownMenuItem<String>>((owner) {
                  return DropdownMenuItem<String>(
                    value: owner['user_id'].toString(),
                    child: Text(owner['user_name'] ?? 'Unknown Owner'), // Utilisation de user_name
                  );
                }).toList(),
              ],
              onChanged: (value) => setState(() => selectedOwnerId = value),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: areaController,
              decoration: const InputDecoration(labelText: "Area (m²)"),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: rentController,
              decoration: const InputDecoration(labelText: "Rent per Month"),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Seulement chiffres
            ),
            const SizedBox(height: 16),
            TextField(
              controller: roomController,
              decoration: const InputDecoration(labelText: "Number of Rooms"),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _addUnit,
              child: const Text("Add Unit"),
            ),
          ],
        ),
      ),
    );
  }
}