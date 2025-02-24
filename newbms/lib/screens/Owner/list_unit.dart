import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UnitListScreen extends StatefulWidget {
  const UnitListScreen({super.key});

  @override
  State<UnitListScreen> createState() => _UnitListScreenState();
}

class _UnitListScreenState extends State<UnitListScreen> {
  int? buildingId;
  final Dio dio = Dio();
  List<dynamic> units = [];
  List<dynamic> filteredUnits = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBuildingIdAndFetchUnits();
    searchController.addListener(_filterUnits);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBuildingIdAndFetchUnits() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedBuildingId = prefs.getString("building_id");
    print("Value stored in SharedPreferences: $storedBuildingId");

    if (storedBuildingId != null && storedBuildingId.isNotEmpty) {
      setState(() {
        buildingId = int.tryParse(storedBuildingId);
      });
    } else {
      print("No building_id found in preferences");
      setState(() {
        buildingId = 0;
      });
    }
    print("buildingId after loading: $buildingId");
    await fetchUnits();
  }

  Future<void> fetchUnits() async {
    if (buildingId == null || buildingId == 0) {
      print("buildingId is invalid");
      setState(() {
        isLoading = false;
        units = [];
        filteredUnits = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: No building_id found.")),
      );
      return;
    }

    print("Sending request with buildingId: $buildingId");
    try {
      final response = await dio.get(
        "http://localhost:8000/api/list/$buildingId", // Adjust the URL if necessary
      );

      if (response.statusCode == 200) {
        var data = response.data;
        setState(() {
          units = data['data'] as List<dynamic>? ?? [];
          filteredUnits = List.from(units);
          isLoading = false;
        });
      } else {
        print("Loading error: ${response.statusCode}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Loading error: ${response.statusCode}")),
        );
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Request error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
      setState(() => isLoading = false);
    }
  }

  void _filterUnits() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredUnits = units.where((unit) {
        return unit['unit_name'].toLowerCase().contains(query) ||
            (unit['type_unit']?.toLowerCase().contains(query) ?? false) ||
            unit['unit_roomnumber'].toString().contains(query);
      }).toList();
    });
  }

  void showDetailsDialog(Map<String, dynamic> unit) {
    String typeText = unit["type_unit"] == "A"
        ? "Apartment"
        : unit["type_unit"] == "H"
            ? "House"
            : unit["type_unit"] == "O"
                ? "Office"
                : unit["type_unit"] == "S"
                    ? "Store"
                    : "Unknown";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Details of ${unit['unit_name']}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Type: $typeText"),
            Text("Rooms: ${unit['unit_roomnumber']}"),
            Text("Area: ${unit['unit_area'] ?? 'Not defined'} m²"),
            Text("Rent: ${unit['unit_rent_per_month']}"),
            Text(
                "Floor ID: ${unit['floor_id']}"), // Replace with floor_name if available
            Text(
                "Status: ${unit['unit_status'] == 1 ? "Occupied" : "Available"}"),
            Text("Added on: ${unit['unit_added_date'] ?? 'Not defined'}"),
          ],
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

  Icon getUnitIcon(String? type) {
    switch (type) {
      case "A":
        return const Icon(Icons.apartment, color: Colors.teal);
      case "H":
        return const Icon(Icons.home, color: Colors.teal);
      case "O":
        return const Icon(Icons.business, color: Colors.teal);
      case "S":
        return const Icon(Icons.store, color: Colors.teal);
      default:
        return const Icon(Icons.apartment, color: Colors.teal);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Unit Search",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          // Units list
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredUnits.isEmpty
                    ? Center(child: Text("No units found"))
                    : ListView.builder(
                        itemCount: filteredUnits.length,
                        itemBuilder: (context, index) {
                          final unit = filteredUnits[index];
                          String typeText = unit["type_unit"] == "A"
                              ? "Apartment"
                              : unit["type_unit"] == "H"
                                  ? "House"
                                  : unit["type_unit"] == "O"
                                      ? "Office"
                                      : unit["type_unit"] == "S"
                                          ? "Store"
                                          : "Unknown";

                          return Card(
                            margin: const EdgeInsets.all(8),
                            child: ListTile(
                              leading: getUnitIcon(unit["type_unit"]),
                              title: Text(
                                unit["unit_name"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Type: $typeText"),
                                  Text("Rooms: ${unit['unit_roomnumber']}"),
                                  Text(
                                      "Area: ${unit['unit_area'] ?? 'Not defined'} m²"),
                                  Text("Rent: ${unit['unit_rent_per_month']}"),
                                  Text(
                                      "Status: ${unit['unit_status'] == 1 ? "✅ Occupied" : "❌ Available"}"),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.visibility,
                                    color: Colors.black),
                                onPressed: () => showDetailsDialog(unit),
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