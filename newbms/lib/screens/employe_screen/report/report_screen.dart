import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data';

class ReportVisitor extends StatefulWidget {
  @override
  _ReportVisitorState createState() => _ReportVisitorState();
}

class _ReportVisitorState extends State<ReportVisitor> {
  List visitors = [];
  Map<String, dynamic>? buildingInfo;
  Uint8List? buildingImage;
  bool isLoading = true;
  final String apiUrl = "http://127.0.0.1:8000/api/getVisitorsReports";
  final String buildingApiUrl = "http://127.0.0.1:8000/api/getBuilding/";

  // Define default dates
  DateTime startDate = DateTime(2024, 1, 1);
  DateTime endDate = DateTime.now();

  // Date formatter for display
  final DateFormat displayFormat = DateFormat('dd/MM/yyyy');
  // Date formatter for API
  final DateFormat apiFormat = DateFormat('yyyy-MM-dd');

  Future<void> fetchBuildingInfo() async {
    // Assuming all visitors belong to the same building
    // or use a building_id parameter from the visitor data
    if (visitors.isEmpty) return;

    // Use the building ID from the first visitor
    final buildingId = visitors[0]['building_id'] ?? 1;

    try {
      final response = await http.get(Uri.parse('$buildingApiUrl$buildingId'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          buildingInfo = data;
        });

        // Fetch the building image if it exists
        if (buildingInfo != null && buildingInfo!['building_image'] != null) {
          await fetchBuildingImage(buildingInfo!['building_image']);
        }
      }
    } catch (e) {
      print('Error fetching building information: ${e.toString()}');
    }
  }

  Future<void> fetchBuildingImage(String imageName) async {
    try {
      final imageUrl = "http://127.0.0.1:8000/storage/buildings/$imageName";
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode == 200) {
        setState(() {
          buildingImage = response.bodyBytes;
        });
      }
    } catch (e) {
      print('Error loading image: ${e.toString()}');
    }
  }

  Future<void> fetchVisitors() async {
    setState(() {
      isLoading = true;
    });

    final String formattedStartDate = apiFormat.format(startDate);
    final String formattedEndDate = apiFormat.format(endDate);

    try {
      final response = await http.get(
          Uri.parse('$apiUrl?start=$formattedStartDate&end=$formattedEndDate'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          visitors = data['data'];
          isLoading = false;
        });

        // Once visitors are fetched, fetch building information
        await fetchBuildingInfo();
      } else {
        setState(() {
          visitors = [];
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Failed to load data: ${response.statusCode}')));
      }
    } catch (e) {
      setState(() {
        visitors = [];
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != startDate) {
      setState(() {
        startDate = picked;
        // If the end date is before the start date, adjust the end date
        if (endDate.isBefore(startDate)) {
          endDate = startDate;
        }
      });
      fetchVisitors();
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: startDate,
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != endDate) {
      setState(() {
        endDate = picked;
      });
      fetchVisitors();
    }
  }

  @override
  void initState() {
    super.initState();
    fetchVisitors();
  }

  // Function to generate and print the PDF
  Future<void> _printReport() async {
    final pdf = pw.Document();

    // Prepare the building image for the PDF if available
    pw.MemoryImage? buildingPdfImage;
    if (buildingImage != null) {
      buildingPdfImage = pw.MemoryImage(buildingImage!);
    }

    // Create the PDF
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        header: (pw.Context context) {
          return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Visitor Report',
                            style: pw.TextStyle(
                                fontSize: 24, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 8),
                        pw.Text(
                            'Period: ${displayFormat.format(startDate)} - ${displayFormat.format(endDate)}',
                            style: pw.TextStyle(fontSize: 14)),
                        if (buildingInfo != null)
                          pw.Text(
                            'Building: ${buildingInfo!['building_name'] ?? 'N/A'}',
                            style: pw.TextStyle(
                                fontSize: 14, fontWeight: pw.FontWeight.bold),
                          ),
                      ],
                    ),
                    // Building image
                    if (buildingPdfImage != null)
                      pw.Container(
                        width: 100,
                        height: 100,
                        decoration: pw.BoxDecoration(
                          borderRadius: pw.BorderRadius.circular(5),
                        ),
                        child: pw.Image(buildingPdfImage, fit: pw.BoxFit.cover),
                      ),
                  ],
                ),
                pw.SizedBox(height: 10),
                // Additional building information
                if (buildingInfo != null)
                  pw.Container(
                    padding: pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey100,
                      borderRadius: pw.BorderRadius.circular(5),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                                'Address: ${buildingInfo!['building_address'] ?? 'N/A'}',
                                style: pw.TextStyle(fontSize: 10)),
                            pw.Text(
                                'Email: ${buildingInfo!['building_email'] ?? 'N/A'}',
                                style: pw.TextStyle(fontSize: 10)),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                                'Phone: ${buildingInfo!['building_contact_number'] ?? 'N/A'}',
                                style: pw.TextStyle(fontSize: 10)),
                            pw.Text(
                                'Security: ${buildingInfo!['building_security_guard_mobile'] ?? 'N/A'}',
                                style: pw.TextStyle(fontSize: 10)),
                          ],
                        ),
                      ],
                    ),
                  ),
                pw.SizedBox(height: 10),
                pw.Divider(),
              ]);
        },
        footer: (pw.Context context) {
          return pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Generated on ${displayFormat.format(DateTime.now())}',
                    style: pw.TextStyle(fontSize: 8)),
                pw.Text('Page ${context.pageNumber} of ${context.pagesCount}'),
              ]);
        },
        build: (pw.Context context) {
          return [
            pw.SizedBox(height: 12),
            pw.Text('Total Visitors: ${visitors.length}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            ...visitors.map((visitor) {
              return pw.Container(
                margin: pw.EdgeInsets.only(bottom: 10),
                padding: pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(visitor['visit_name'] ?? 'No Name',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                                "Phone: ${visitor['visit_mobile'] ?? 'N/A'}"),
                            pw.Text(
                                "Date: ${visitor['visit_issue_date']?.substring(0, 10) ?? 'N/A'}"),
                            pw.Text(
                                "Floor: ${visitor['unites']['floors']['floor_num'] ?? 'N/A'}"),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                                "Unit: ${visitor['unites']['unit_name'] ?? 'N/A'}"),
                            pw.Text(
                                "Entry: ${visitor['visit_inttime'] ?? 'N/A'}"),
                            pw.Text(
                                "Exit: ${visitor['visit_outtime'] ?? 'N/A'}"),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ];
        },
      ),
    );

    // Show the print preview dialog
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name:
          'Visitor_Report_${apiFormat.format(startDate)}_${apiFormat.format(endDate)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor Report'), // Added a title for clarity
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchVisitors,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: Icon(Icons.print),
            onPressed: visitors.isEmpty ? null : _printReport,
            tooltip: 'Print Report',
          ),
        ],
      ),
      body: Column(
        children: [
          // Display building information at the top
          if (buildingInfo != null)
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.grey.shade50,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Building image
                  if (buildingImage != null)
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 3,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          buildingImage!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.business,
                          size: 40, color: Colors.grey.shade600),
                    ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          buildingInfo!['building_name'] ?? 'Unnamed Building',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          buildingInfo!['building_address'] ??
                              'Address not specified',
                          style: TextStyle(fontSize: 14),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.phone,
                                size: 14, color: Colors.grey.shade600),
                            SizedBox(width: 4),
                            Text(
                              buildingInfo!['building_contact_number'] ?? 'N/A',
                              style: TextStyle(fontSize: 12),
                            ),
                            SizedBox(width: 12),
                            Icon(Icons.email,
                                size: 14, color: Colors.grey.shade600),
                            SizedBox(width: 4),
                            Text(
                              buildingInfo!['building_email'] ?? 'N/A',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Period selector
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Period:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectStartDate(context),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Start Date',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          child: Text(displayFormat.format(startDate)),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectEndDate(context),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'End Date',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          child: Text(displayFormat.format(endDate)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: visitors.isEmpty ? null : _printReport,
                      icon: Icon(Icons.print),
                      label: Text('Print Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Display total number of visitors
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Total Visitors: ${visitors.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // List of visitors in cards
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : visitors.isEmpty
                    ? Center(child: Text("No visitors found for this period"))
                    : GridView.builder(
                        padding: EdgeInsets.all(10),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              MediaQuery.of(context).size.width > 900
                                  ? 3
                                  : MediaQuery.of(context).size.width > 600
                                      ? 2
                                      : 1,
                          childAspectRatio: 1.8,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: visitors.length,
                        itemBuilder: (context, index) {
                          final visitor = visitors[index];
                          return Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          visitor['visit_name'] ?? 'No Name',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color:
                                              visitor['visit_outtime'] != null
                                                  ? Colors.green.shade100
                                                  : Colors.orange.shade100,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          visitor['visit_outtime'] != null
                                              ? 'Completed'
                                              : 'In Progress',
                                          style: TextStyle(
                                            color:
                                                visitor['visit_outtime'] != null
                                                    ? Colors.green.shade800
                                                    : Colors.orange.shade800,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _buildInfoRow(Icons.phone,
                                                  "Phone: ${visitor['visit_mobile'] ?? 'N/A'}"),
                                              _buildInfoRow(
                                                  Icons.calendar_today,
                                                  "Date: ${visitor['visit_issue_date']?.substring(0, 10) ?? 'N/A'}"),
                                              _buildInfoRow(Icons.apartment,
                                                  "Floor: ${visitor['unites']['floors']['floor_num'] ?? 'N/A'}"),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _buildInfoRow(Icons.home_work,
                                                  "Unit: ${visitor['unites']['unit_name'] ?? 'N/A'}"),
                                              _buildInfoRow(Icons.login,
                                                  "Entry: ${visitor['visit_inttime'] ?? 'N/A'}"),
                                              _buildInfoRow(Icons.logout,
                                                  "Exit: ${visitor['visit_outtime'] ?? 'N/A'}"),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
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
    );
  }

  // Helper widget to display an information row with an icon
  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
     ),
);
}
}
