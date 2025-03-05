import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/controllers/bloc/global_bloc.dart';
import 'package:newbms/screens/Admin/unite/add_unite_screen.dart';
import 'package:flutter/services.dart'; // Importation ajoutée

class UniteListScreen extends StatefulWidget {
  const UniteListScreen({super.key});

  @override
  State<UniteListScreen> createState() => _UniteListScreenState();
}

class _UniteListScreenState extends State<UniteListScreen> {
  int? buildingId;
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    context.read<GlobalBloc>().add(GlobalfetchUniteWithBuildingIdEvent());
    // _loadBuildingId();
  }

  // Future<void> _loadBuildingId() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? storedBuildingId = prefs.getString("building_id");
  //   print("Value stored in SharedPreferences: $storedBuildingId");

  //   if (storedBuildingId != null && storedBuildingId.isNotEmpty) {
  //     setState(() {
  //       buildingId = int.tryParse(storedBuildingId);
  //     });
  //   } else {
  //     print("No building_id found in preferences");
  //     setState(() {
  //       buildingId = 0;
  //     });
  //   }
  //   print("buildingId after loading: $buildingId");
  // }

  // Future<List<dynamic>> fetchUnits() async {
  //   if (buildingId == null || buildingId == 0) {
  //     print("buildingId is invalid");
  //     return [];
  //   }

  //   print("Sending request with buildingId: $buildingId");
  //   try {
  //     final response = await dio.get(
  //       "http://localhost:8000/api/list/$buildingId",
  //     );

  //     if (response.data is Map) {
  //       return response.data['data'] as List<dynamic>? ?? [];
  //     } else if (response.data is List) {
  //       return response.data as List<dynamic>;
  //     } else {
  //       print("Unexpected response format");
  //       return [];
  //     }
  //   } catch (e) {
  //     print("Error during request: $e");
  //     return [];
  //   }
  // }

  // Future<void> deleteUnit(int unitId) async {
  //   try {
  //     final response = await dio.delete(
  //       "http://localhost:8000/api/deleteUnit/$unitId",
  //     );
  //     if (response.statusCode == 200) {
  //       setState(() {});
  //     } else if (response.statusCode == 409) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //             content:
  //                 Text("Cannot delete: unit is associated with a contract")),
  //       );
  //     }
  //   } catch (e) {
  //     print("Error during deletion: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error during deletion: $e")),
  //     );
  //   }
  // }

  // Future<void> updateUnit(
  //   int unitId,
  //   String name,
  //   String typeUnit,
  //   int roomNumber,
  //   int area,
  //   int rent, // Changé en int pour cohérence avec le contrôle
  //   int status,
  //   int floorId,
  // ) async {
  //   if (buildingId == null || buildingId == 0) {
  //     throw Exception("buildingId is invalid for update");
  //   }

  //   try {
  //     final response = await dio.put(
  //       "http://localhost:8000/api/updateUnit/$unitId",
  //       data: {
  //         "building_id": buildingId,
  //         "floor_id": floorId,
  //         "unit_name": name,
  //         "type_unit": typeUnit,
  //         "unit_roomnumber": roomNumber,
  //         "unit_area": area,
  //         "unit_rent_per_month": rent, // Changé en int
  //         "unit_status": status,
  //       },
  //     );

  //     if (response.statusCode == 200) {
  //       setState(() {});
  //     } else if (response.statusCode == 400) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //             content:
  //                 Text("A unit with this name already exists on this floor")),
  //       );
  //     }
  //   } catch (e) {
  //     print("Error: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error during update: $e")),
  //     );
  //   }
  // }

  // void showEditDialog(Map<String, dynamic> unit) {
  //   TextEditingController nameController =
  //       TextEditingController(text: unit["unit_name"]);
  //   TextEditingController roomController =
  //       TextEditingController(text: unit["unit_roomnumber"].toString());
  //   TextEditingController areaController =
  //       TextEditingController(text: unit["unit_area"].toString());
  //   TextEditingController rentController =
  //       TextEditingController(text: unit["unit_rent_per_month"]);
  //   String typeUnit = unit["type_unit"] ?? "A";
  //   bool status = unit["unit_status"] == 1;
  //   TextEditingController floorController =
  //       TextEditingController(text: unit["floor_id"].toString());

  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return StatefulBuilder(
  //         builder: (context, setState) {
  //           return AlertDialog(
  //             title: const Text("Edit Unit"),
  //             content: SingleChildScrollView(
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   TextField(
  //                     controller: nameController,
  //                     decoration: const InputDecoration(labelText: "Name"),
  //                   ),
  //                   const SizedBox(height: 16), // Espacement ajouté
  //                   DropdownButtonFormField<String>(
  //                     value: typeUnit,
  //                     decoration: const InputDecoration(labelText: "Type"),
  //                     items: const [
  //                       DropdownMenuItem(value: "A", child: Text("Apartment")),
  //                       DropdownMenuItem(value: "H", child: Text("House")),
  //                       DropdownMenuItem(value: "O", child: Text("Office")),
  //                       DropdownMenuItem(value: "S", child: Text("Store")),
  //                     ],
  //                     onChanged: (value) => setState(() => typeUnit = value!),
  //                   ),
  //                   const SizedBox(height: 16), // Espacement ajouté
  //                   TextField(
  //                     controller: roomController,
  //                     decoration:
  //                         const InputDecoration(labelText: "Number of Rooms"),
  //                     keyboardType: TextInputType.number,
  //                     inputFormatters: [
  //                       FilteringTextInputFormatter.digitsOnly
  //                     ], // Contrôle int
  //                   ),
  //                   const SizedBox(height: 16), // Espacement ajouté
  //                   TextField(
  //                     controller: areaController,
  //                     decoration: const InputDecoration(labelText: "Area"),
  //                     keyboardType: TextInputType.number,
  //                     inputFormatters: [
  //                       FilteringTextInputFormatter.digitsOnly
  //                     ], // Contrôle int
  //                   ),
  //                   const SizedBox(height: 16), // Espacement ajouté
  //                   TextField(
  //                     controller: rentController,
  //                     decoration: const InputDecoration(labelText: "Rent"),
  //                     keyboardType: TextInputType.number,
  //                     inputFormatters: [
  //                       FilteringTextInputFormatter.digitsOnly
  //                     ], // Contrôle int
  //                   ),
  //                   const SizedBox(height: 16), // Espacement ajouté
  //                   TextField(
  //                     controller: floorController,
  //                     decoration: const InputDecoration(labelText: "Floor ID"),
  //                     keyboardType: TextInputType.number,
  //                     inputFormatters: [
  //                       FilteringTextInputFormatter.digitsOnly
  //                     ], // Contrôle int
  //                   ),
  //                   const SizedBox(height: 16), // Espacement ajouté
  //                   Row(
  //                     children: [
  //                       const Text("Occupied:"),
  //                       Switch(
  //                         value: status,
  //                         onChanged: (value) => setState(() => status = value),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             actions: [
  //               TextButton(
  //                 onPressed: () => Navigator.pop(context),
  //                 child: const Text("Cancel"),
  //               ),
  //               ElevatedButton(
  //                 onPressed: () async {
  //                   // await updateUnit(
  //                   //   unit["unit_id"],
  //                   //   nameController.text,
  //                   //   typeUnit,
  //                   //   int.parse(roomController.text),
  //                   //   int.parse(areaController.text),
  //                   //   int.parse(rentController.text), // Changé en int
  //                   //   status ? 1 : 0,
  //                   //   int.parse(floorController.text),
  //                   // );
  //                   // Navigator.pop(context);
  //                   // setState(() {});
  //                 },
  //                 child: const Text("Update"),
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  // void showDetailsDialog(Map<String, dynamic> unit) {
  //   String typeText = unit["type_unit"] == "A"
  //       ? "Apartment"
  //       : unit["type_unit"] == "H"
  //           ? "House"
  //           : unit["type_unit"] == "O"
  //               ? "Office"
  //               : "Store";

  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: Text("Details of ${unit['unit_name']}"),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text("Type: $typeText"),
  //           Text("Rooms: ${unit['unit_roomnumber']}"),
  //           Text("Area: ${unit['unit_area']} m²"),
  //           Text("Rent: ${unit['unit_rent_per_month']}"),
  //           Text("Floor ID: ${unit['floor_id']}"),
  //           Text(
  //               "Status: ${unit['unit_status'] == 1 ? "Occupied" : "Available"}"),
  //           Text("Added on: ${unit['unit_added_date']}"),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("Close"),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // void confirmDelete(int unitId) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text("Delete Unit?"),
  //       content: const Text(
  //         "This action is irreversible.",
  //         style: TextStyle(color: Colors.red),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("Cancel", style: TextStyle(color: Colors.red)),
  //         ),
  //         ElevatedButton(
  //           onPressed: () {
  //             // deleteUnit(unitId);
  //             // Navigator.pop(context);
  //           },
  //           child: const Text("Delete"),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Updated getUnitIcon to handle null values
  Widget getUnitIcon(String? type) {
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
        return const Icon(Icons.help_outline, color: Colors.grey); // Fallback for null or unknown
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
        // TODO: implement listener if needed (e.g., show snackbar on error)
      },
      builder: (context, state) {
        return Scaffold(
          body: state.units.isEmpty // Assuming 'units' is a list in GlobalState
              ? const Center(child: Text("No units found"))
              : ListView.builder(
                  itemCount: state.units.length,
                  itemBuilder: (context, index) {
                    final unit = state.units[index];
                    final typeUnit = unit["type_unit"] as String? ?? "Unknown"; // Handle null
                    String typeText = typeUnit == "A"
                        ? "Apartment"
                        : typeUnit == "H"
                            ? "House"
                            : typeUnit == "O"
                                ? "Office"
                                : typeUnit == "S"
                                    ? "Store"
                                    : "Unknown";

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: getUnitIcon(typeUnit), // Use null-safe typeUnit
                        title: Text(
                          unit["unit_name"] ?? "Unnamed Unit", // Handle null
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Type: $typeText"),
                            Text("Rooms: ${unit["unit_roomnumber"] ?? "N/A"}"), // Handle null
                            Text("Area: ${unit["unit_area"] ?? "N/A"} m²"), // Handle null
                            Text("Rent: ${unit["unit_rent_per_month"] ?? "N/A"}"), // Handle null
                            Text(
                                "Status: ${unit["unit_status"] == 1 ? "✅ Occupied" : "❌ Available"}"),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility,
                                  color: Colors.black),
                              onPressed: () {},
                              // => showDetailsDialog(unit),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.green),
                              onPressed: () {},
                              // => showEditDialog(unit),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {},
                              // => confirmDelete(unit["unit_id"]),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) {
                  return AddUniteScreen(
                    onUnitAdded: () => setState(() {}),
                  );
                },
              );
            },
            child: const Icon(Icons.add),
            backgroundColor: Colors.teal,
          ),
        );
      },
    );
  }
}