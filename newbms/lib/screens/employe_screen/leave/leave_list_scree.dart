import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:intl/intl.dart';
import 'package:newbms/controllers/bloc/global_bloc.dart';
import 'package:newbms/screens/employe_screen/leave/add_leave_screen.dart';

class LeaveRequestTable extends StatefulWidget {
  const LeaveRequestTable({
    Key? key,
  }) : super(key: key);

  @override
  _LeaveRequestTableState createState() => _LeaveRequestTableState();
}

class _LeaveRequestTableState extends State<LeaveRequestTable> {
  List<dynamic> filteredRequests = [];
  TextEditingController searchController = TextEditingController();
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  int idUser = 0;

  @override
  void initState() {
    super.initState();
    context.read<GlobalBloc>().add(GlobalfetchleaveWithUserIdEvent());
  }

  /*void filterRequests(String query) {
    setState(() {
      filteredRequests = leaveRequests.where((request) {
        return request['leave_text'].toLowerCase().contains(
              query.toLowerCase(),
            );
      }).toList();
    });
  }

  Future<void> _updateLeaveText(
    int leaveId,
    String newText,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final response = await http.put(
      Uri.parse('$apiEndpoint/updateLeave/$leaveId'),
      body: jsonEncode({
        'leave_text': newText,
        'leave_from': startDate.toIso8601String(),
        'leave_to': endDate.toIso8601String(),
      }),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      fetchLeaveRequests();
    }
  }

  Future<void> _deleteLeave(int leaveId) async {
    final response = await http.delete(
      Uri.parse('$apiEndpoint/deleteLeave/$leaveId'),
    );
    if (response.statusCode == 200) {
      fetchLeaveRequests();
    }
  }*/

  void _showEditDialog(
    int leaveId,
    String currentText,
    DateTime currentStartDate,
    DateTime currentEndDate,
  ) {
    TextEditingController textController = TextEditingController(
      text: currentText,
    );
    DateTime startDate = currentStartDate;
    DateTime endDate = currentEndDate;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textController,
                decoration: const InputDecoration(labelText: 'Leave Reason'),
              ),
              const SizedBox(height: 10),
              ListTile(
                title: Text('Start Date: ${_dateFormat.format(startDate)}'),
                leading: const Icon(Icons.date_range, color: Colors.orange),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: startDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      startDate = pickedDate;
                    });
                  }
                },
              ),
              ListTile(
                title: Text('End Date: ${_dateFormat.format(endDate)}'),
                leading: const Icon(Icons.date_range, color: Colors.orange),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: endDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      endDate = pickedDate;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // _updateLeaveText(
                //   leaveId,
                //   textController.text,
                //   startDate,
                //   endDate,
                // );
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {},
      builder: (context, state) {
        return SafeArea(
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (data) {}, //filterRequests,
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.leaveRequests.length,
                      itemBuilder: (context, index) {
                        var request = state.leaveRequests[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.description,
                                        color: Colors.blue),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        request['leave_text'],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color:
                                          request['leave_status'] == 'Accepted'
                                              ? Colors.green
                                              : Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Text('Status: ${request['leave_status']}'),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.date_range,
                                        color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Start: ${_dateFormat.format(DateTime.parse(request['leave_from']))}',
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.date_range,
                                        color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Text(
                                      'End: ${_dateFormat.format(DateTime.parse(request['leave_to']))}',
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      onPressed: () => _showEditDialog(
                                        request['leave_id'],
                                        request['leave_text'],
                                        DateTime.parse(request['leave_from']),
                                        DateTime.parse(request['leave_to']),
                                      ),
                                      icon: const Icon(Icons.edit,
                                          color: Colors.black),
                                    ),
                                    IconButton(
                                      onPressed:
                                          () {}, // _deleteLeave(request['leave_id']),
                                      icon: const Icon(Icons.delete,
                                          color: Colors.black),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            floatingActionButton: idUser != 0
                ? FloatingActionButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (context) {
                          return AddLeave(userId: idUser);
                        },
                      );
                    },
                    child: const Icon(Icons.add),
                    backgroundColor: Colors.teal,
                  )
                : null,
          ),
        );
      },
    );
  }
}
