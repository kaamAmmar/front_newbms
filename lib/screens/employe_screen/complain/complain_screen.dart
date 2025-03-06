import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:newbms/screens/employe_screen/complain/Add_complain_screen.dart';


import '../../../controllers/bloc/global_bloc.dart';

class ComplainListScreen extends StatefulWidget {
  const ComplainListScreen({super.key});

  @override
  State<ComplainListScreen> createState() => _ComplainListScreenState();
}

class _ComplainListScreenState extends State<ComplainListScreen> {



  @override
  void initState() {
    super.initState();
        context.read<GlobalBloc>().add(GlobalfetchComplainWithBuildingIdEvent());

    
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
      },
      builder: (context, state) {
        return Scaffold(
          body:  state.buildingId==-1
                  ? const Center(child: Text("No valid building ID found."))
                  : state.complaints.isEmpty
                      ? const Center(child: Text("No complaints found."))
                      : ListView.builder(
                          itemCount: state.complaints.length,
                          itemBuilder: (context, index) {
                            final complaint = state.complaints[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.person,
                                            color: Colors.blue),
                                        const SizedBox(width: 8),
                                        Text(
                                          complaint['complainer']
                                                  ?['user_name'] ??
                                              "No Name",
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.title,
                                            color: Colors.grey),
                                        const SizedBox(width: 8),
                                        Text(
                                            "Title: ${complaint['compl_title'] ?? "N/A"}"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.description,
                                            color: Colors.green),
                                        const SizedBox(width: 8),
                                        Text(
                                            "Description: ${complaint['compl_description'] ?? "N/A"}"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.date_range,
                                            color: Colors.orange),
                                        const SizedBox(width: 8),
                                        Text(
                                            "Date: ${complaint['compl_date'] ?? "N/A"}"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.person_outline,
                                            color: Colors.blueAccent),
                                        const SizedBox(width: 8),
                                        Text(
                                            "Assigned to: ${complaint['employee']?['user_name'] ?? "N/A"}"),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(Icons.percent,
                                            color: Colors.red),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Status: ${(double.tryParse(complaint['compl_job_status'].toString()) ?? 0) / 100}%",
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
          floatingActionButton: state.buildingId != -1
              ? FloatingActionButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) {
                        return AddComplainEmployeScreen(
                            buildingId: state.buildingId);
                      },
                    );
                  },
                  backgroundColor: Colors.teal,
                  child: const  Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }
}
