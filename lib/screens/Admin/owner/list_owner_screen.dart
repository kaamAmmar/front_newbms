import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/controllers/bloc/global_bloc.dart';
import 'package:newbms/screens/Admin/owner/add_owner_screen.dart';
class ListOwnerScreen extends StatefulWidget {
  const ListOwnerScreen({super.key});

  @override
  State<ListOwnerScreen> createState() => _ListOwnerScreenState();
}

class _ListOwnerScreenState extends State<ListOwnerScreen> {
  @override
  void initState() {
    super.initState();
    context.read<GlobalBloc>().add(GlobalfetchOwnerWithBuildingIdEvent());
  }

  void _showEditDialog(Map<String, dynamic> owner) {
    // ... (unchanged)
  }

  void _showDetailsDialog(Map<String, dynamic> owner) {
    // ... (unchanged)
  }

  void _confirmDelete(int id) {
    // ... (unchanged)
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
        // Handle side effects if needed, e.g., show a SnackBar on error
        if (state.owners.isEmpty && !state.isLoading) {
          print("No owners found or API call failed");
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Owner List"),
          ),
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.buildingId == -1
                  ? const Center(child: Text("No valid building ID found"))
                  : state.owners.isEmpty
                      ? const Center(child: Text("No owners found"))
                      : ListView.builder(
                          itemCount: state.owners.length,
                          itemBuilder: (context, index) {
                            final owner = state.owners[index];
                            return Card(
                              margin: const EdgeInsets.all(10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  // ... (unchanged)
                                ),
                                title: Text(owner['user_name'] ?? "No Name"),
                                subtitle: Column(
                                  // ... (unchanged)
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
                    onOwnerAdded: () {
                      context
                          .read<GlobalBloc>()
                          .add(GlobalfetchOwnerWithBuildingIdEvent());
                    },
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