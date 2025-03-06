import 'package:flutter/material.dart';
import 'package:newbms/screens/Admin/Floor/add_floor_screen.dart';
import 'package:flutter/services.dart'; // Importation ajoutée
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/controllers/bloc/global_bloc.dart';

class FloorListScreen extends StatefulWidget {
  const FloorListScreen({super.key});

  @override
  State<FloorListScreen> createState() => _FloorListScreenState();
}

class _FloorListScreenState extends State<FloorListScreen> {
 

  @override
  void initState() {
    super.initState();
    // _loadBuildingId();
    context.read<GlobalBloc>().add(GlobalfetchfloorWithBuildingIdEvent ());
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

  // Future<List<dynamic>> fetchFloors() async {
  //   if (buildingId == null || buildingId == 0) {
  //     print("buildingId is invalid");
  //     return [];
  //   }

  //   print("Sending request with buildingId: $buildingId");
  //   try {
  //     final response = await dio.get(
  //       "http://localhost:8000/api/listFloorBuilding/$buildingId",
  //     );
  //     // print("API Response: ${response.data}");
  //     return response.data is Map ? response.data['data'] ?? [] : response.data;
  //   } catch (e) {
  //     print("Error during request: $e");
  //     return [];
  //   }
  // }

  // Future<void> deleteFloor(int floorId) async {
  //   await dio.delete("http://localhost:8000/api/deleteFloor/$floorId");
  //   setState(() {});
  // }

  // Future<void> updateFloor(
  //   int floorId,
  //   String name,
  //   int num,
  //   int elevator,
  //   int area,
  // ) async {
  //   if (buildingId == null || buildingId == 0) {
  //     throw Exception("buildingId is invalid for update");
  //   }

  //   try {
  //     final response = await dio.put(
  //       "http://localhost:8000/api/updateFloor/$floorId",
  //       data: {
  //         "building_id": buildingId,
  //         "floor_name": name,
  //         "floor_num": num,
  //         "floor_elevator": elevator,
  //         "floor_area": area,
  //       },
  //     );

  //     print(
  //         "Sending update request for floorId: $floorId with buildingId: $buildingId");
  //     if (response.statusCode == 200) {
  //       setState(() {});
  //     } else {
  //       throw Exception("Error updating floor: ${response.data}");
  //     }
  //   } catch (e) {
  //     print("Error: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error during update: $e")),
  //     );
  //   }
  // }

  void showEditDialog(Map<String, dynamic> floor) {
    TextEditingController nameController = TextEditingController(
      text: floor["floor_name"],
    );
    TextEditingController numController = TextEditingController(
      text: floor["floor_num"].toString(),
    );
    TextEditingController areaController = TextEditingController(
      text: floor["floor_area"].toString(),
    );
    bool elevatorAvailable = floor["floor_elevator"] == 1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Edit Floor"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration:
                          const InputDecoration(labelText: "Floor Name"),
                    ),
                    const SizedBox(height: 16), // Espacement ajouté
                    TextField(
                      controller: numController,
                      decoration:
                          const InputDecoration(labelText: "Floor Number"),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ], // Contrôle int
                    ),
                    const SizedBox(height: 16), // Espacement ajouté
                    TextField(
                      controller: areaController,
                      decoration: const InputDecoration(labelText: "Area"),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ], // Contrôle int
                    ),
                    const SizedBox(height: 16), // Espacement ajouté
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
                    // await updateFloor(
                    //   floor["floor_id"],
                    //   nameController.text,
                    //   int.parse(numController.text),
                    //   elevatorAvailable ? 1 : 0,
                    //   int.parse(areaController.text),
                    // );
                    Navigator.pop(context);
                    setState(() {});
                  },
                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showDetailsDialog(Map<String, dynamic> floor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Details of ${floor['floor_name']}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Floor Number: ${floor['floor_num']}"),
            Text("Area: ${floor['floor_area']} m²"),
            Text(
              "Elevator: ${floor['floor_elevator'] == 1 ? "Available" : "Not Available"}",
            ),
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

  void confirmDelete(int floorId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Floor?"),
        content: const Text(
          "This action is irreversible. Warning: All units will be deleted with this action.",
          style: TextStyle(color: Colors.red),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.red),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // deleteFloor(floorId);
              // Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

@override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(  // Correction ici: GlobalState au lieu de GlobalBlocState
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          body: state.floors.isEmpty
              ? const Center(child: Text("No floors found"))
              : ListView.builder(
                  itemCount: state.floors.length,
                  itemBuilder: (context, index) {
                    final floor = state.floors[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: const Icon(Icons.apartment, color: Colors.teal),
                        title: Text(
                          floor["floor_name"],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Number: ${floor["floor_num"]}"),
                            Text("Area: ${floor["floor_area"]} m²"),
                            Text(
                              "Elevator: ${floor["floor_elevator"] == 1 ? "✅ Available" : "❌ Not Available"}",
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility, color: Colors.black),
                              onPressed: () => showDetailsDialog(floor),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.green),
                              onPressed: () => showEditDialog(floor),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => confirmDelete(floor["floor_id"]),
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
                  return const FractionallySizedBox(
                    heightFactor: 0.5, // Limite à 50% de la hauteur de l'écran
                    child: AddFloorBottomSheet(),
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
