import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddLeave extends StatefulWidget {
  final int userId;
  const AddLeave({Key? key, required this.userId}) : super(key: key);

  @override
  _AddLeaveState createState() => _AddLeaveState();
}

class _AddLeaveState extends State<AddLeave> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _leaveFromController = TextEditingController();
  TextEditingController _leaveToController = TextEditingController();
  TextEditingController _leaveTextController = TextEditingController();
  String _leaveStatus = "pending";
  String _requestedDate = DateFormat("yyyy-MM-dd").format(DateTime.now());
  final String apiEndpoint = 'http://127.0.0.1:8000/api/addLeave';

  Future<void> _handleSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      DateTime leaveFrom = DateFormat("yyyy-MM-dd").parse(_leaveFromController.text);
      DateTime leaveTo = DateFormat("yyyy-MM-dd").parse(_leaveToController.text);

      if (leaveTo.isBefore(leaveFrom)) {
        Fluttertoast.showToast(msg: 'End date cannot be earlier than start date.');
        return;
      }

      String userId = widget.userId.toString();
      var formData = {
        'user_id': userId,
        'leave_status': _leaveStatus,
        'leave_from': _leaveFromController.text,
        'leave_to': _leaveToController.text,
        'requested_date': _requestedDate,
        'leave_text': _leaveTextController.text,
      };

      try {
        var response = await http.post(
          Uri.parse(apiEndpoint),
          body: json.encode(formData),
          headers: {'Content-Type': 'application/json'},
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);
          Fluttertoast.showToast(msg: data['msg']);
          setState(() {
            _leaveFromController.clear();
            _leaveToController.clear();
            _leaveTextController.clear();
          });
          Navigator.pop(context);
        } else {
          var data = json.decode(response.body);
          Fluttertoast.showToast(msg: data['msg'] ?? 'Unknown error');
        }
      } catch (e) {
        Fluttertoast.showToast(msg: 'Connection error: $e');
      }
    }
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      setState(() {
        controller.text = DateFormat("yyyy-MM-dd").format(pickedDate);
      });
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
              Text('Request a Leave', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _leaveFromController,
                decoration: const InputDecoration(
                  labelText: 'Select Start Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () => _selectDate(context, _leaveFromController),
                validator: (value) => value?.isEmpty ?? true ? 'Start date is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _leaveToController,
                decoration: const InputDecoration(
                  labelText: 'Select End Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () => _selectDate(context, _leaveToController),
                validator: (value) => value?.isEmpty ?? true ? 'End date is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _leaveTextController,
                decoration: const InputDecoration(labelText: 'Reason for Leave'),
                maxLines: 4,
                validator: (value) => value?.isEmpty ?? true ? 'Reason is required' : null,
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  child: const Text('Submit Request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}