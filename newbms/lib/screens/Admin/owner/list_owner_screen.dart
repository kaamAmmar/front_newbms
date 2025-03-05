import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:newbms/controllers/bloc/global_bloc.dart';
import 'package:newbms/screens/Admin/owner/add_owner_screen.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart'; // Ajouté pour FilteringTextInputFormatter

class ListOwnerScreen extends StatefulWidget {
  const ListOwnerScreen({super.key});

  @override
  State<ListOwnerScreen> createState() => _ListOwnerScreenState();
}

class _ListOwnerScreenState extends State<ListOwnerScreen> {
  bool isLoading = true;
  List<dynamic> owners = [];
  int? buildingId;

  @override
  void initState() {
    super.initState();
    context.read<GlobalBloc>().add(GlobalfetchOwnerWithBuildingIdEvent ());
    // _loadBuildingId();
  }

  // Future<void> _loadBuildingId() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? storedBuildingId = prefs.getString("building_id");

  //   if (storedBuildingId != null && storedBuildingId.isNotEmpty) {
  //     setState(() {
  //       buildingId = int.tryParse(storedBuildingId);
  //     });
  //   } else {
  //     print("No building_id found in preferences");
  //     setState(() {
  //       buildingId = null;
  //     });
  //   }

  //   if (buildingId != null) {
  //     await fetchOwners();
  //   } else {
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }

  // Future<void> fetchOwners() async {
  //   if (buildingId == null) return;

  //   setState(() => isLoading = true);
  //   try {
  //     final response = await http.get(
  //       Uri.parse('http://127.0.0.1:8000/api/listOwnersByBuilding/$buildingId'),
  //     );

  //     if (response.statusCode == 200) {
  //       var data = json.decode(response.body);
  //       setState(() {
  //         owners = data['data'] ?? [];
  //         isLoading = false;
  //       });
  //     } else {
  //       print("Error fetching owners: ${response.statusCode}");
  //       setState(() => isLoading = false);
  //     }
  //   } catch (e) {
  //     print("Connection error: $e");
  //     setState(() => isLoading = false);
  //   }
  // }

  // Future<void> _deleteOwner(int id) async {
  //   try {
  //     final response = await http.delete(
  //       Uri.parse('http://127.0.0.1:8000/api/delete/$id'),
  //     );

  //     var jsonResponse = json.decode(response.body);

  //     if (response.statusCode == 200) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             content: Text(jsonResponse['msg'])), // "user deleted successfuly"
  //       );
  //       await fetchOwners();
  //       setState(() {});
  //     } else if (response.statusCode == 409) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             content:
  //                 Text(jsonResponse['msg'])), // Specific constraint message
  //       );
  //     } else if (response.statusCode == 400) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(jsonResponse['msg'])), // "Operation failed"
  //       );
  //     } else {
  //       throw Exception("Failed with status: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     print("Error deleting owner: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error: $e")),
  //     );
  //   }
  // }

  // Future<void> _updateOwner(int id, Map<String, dynamic> updatedData) async {
  //   try {
  //     final response = await http.put(
  //       Uri.parse('http://127.0.0.1:8000/api/updateUser/$id'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: json.encode(updatedData),
  //     );
  //     var jsonResponse = json.decode(response.body);

  //     if (response.statusCode == 200) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(jsonResponse['message'])),
  //       );
  //       await fetchOwners();
  //       setState(() {});
  //     } else {
  //       throw Exception(jsonResponse['msg'] ??
  //           "Failed with status: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     print("Error updating owner: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error: $e")),
  //     );
  //   }
  // }

  void _showEditDialog(Map<String, dynamic> owner) {
    TextEditingController nameController =
        TextEditingController(text: owner['user_name']);
    TextEditingController emailController =
        TextEditingController(text: owner['email']);
    TextEditingController phoneController =
        TextEditingController(text: owner['user_tel']);
    TextEditingController addressController =
        TextEditingController(text: owner['user_pre_address']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Owner"),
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
                  controller: addressController,
                  decoration: const InputDecoration(labelText: "Address"),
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
                // await _updateOwner(owner['user_id'], {
                //   'user_name': nameController.text,
                //   'email': emailController.text,
                //   'user_tel': phoneController.text,
                //   'user_pre_address': addressController.text,
                // });
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showDetailsDialog(Map<String, dynamic> owner) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Details of ${owner['user_name']}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Email: ${owner['email'] ?? "N/A"}"),
            Text("Phone: ${owner['user_tel'] ?? "N/A"}"),
            Text("Address: ${owner['user_pre_address'] ?? "N/A"}"),
            Text("Creation Date: ${owner['user_date_creation'] ?? "N/A"}"),
            Text("Expiration Date: ${owner['user_ending_date'] ?? "N/A"}"),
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

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Owner?"),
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
            onPressed: () async {
              // await _deleteOwner(id);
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
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Owner List"),
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : buildingId == null
                  ? const Center(child: Text("No valid building ID found"))
                  : state.owners.isEmpty
                      ? const Center(child: Text("No owners found"))
                      : ListView.builder(
                          itemCount:state. owners.length,
                          itemBuilder: (context, index) {
                            final owner = state.owners[index];
                            return Card(
                              margin: const EdgeInsets.all(10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.grey[300],
                                  child: ClipOval(
                                    child: owner['user_image'] != null &&
                                            owner['user_image'].isNotEmpty
                                        ? Image.network(
                                            "http://127.0.0.1:8000/storage/users/${owner['user_image']}",
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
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
                                title: Text(owner['user_name'] ?? "No Name"),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.email,
                                            color: Colors.blue),
                                        const SizedBox(width: 10),
                                        Text(owner['email'] ?? "N/A"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.phone,
                                            color: Colors.green),
                                        const SizedBox(width: 10),
                                        Text(owner['user_tel'] ?? "N/A"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on,
                                            color: Colors.orange),
                                        const SizedBox(width: 10),
                                        Text(
                                            owner['user_pre_address'] ?? "N/A"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.date_range,
                                            color: Colors.purple),
                                        const SizedBox(width: 10),
                                        Text(
                                            "Creation: ${owner['user_date_creation'] ?? "N/A"}"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.date_range,
                                            color: Colors.red),
                                        const SizedBox(width: 10),
                                        Text(
                                            "Expiration: ${owner['user_ending_date'] ?? "N/A"}"),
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
                                      onPressed: () =>
                                          _showDetailsDialog(owner),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.green),
                                      onPressed: () => _showEditDialog(owner),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () =>
                                          _confirmDelete(owner['user_id']),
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
                  return AddOwnerScreen(
                    onOwnerAdded: (){}
                    // => setState(() => fetchOwners()),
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
