import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TenantList extends StatefulWidget {
  const TenantList({super.key});

  @override
  _TenantListState createState() => _TenantListState();
}

class _TenantListState extends State<TenantList> {
  bool isLoading = true;
  List<Map<String, dynamic>> tenants = [];
  List<Map<String, dynamic>> filteredTenants = [];
  TextEditingController searchController = TextEditingController();
  String userName = "";
  String userId = "";
  String userImage = "";
  int buildingId = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    searchController.addListener(_filterTenants);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString("user_name") ?? "Employee";
      userId = prefs.getString("user_id") ?? "";
      userImage = prefs.getString("userImage") ?? "";
      buildingId = int.tryParse(prefs.getString("building_id") ?? "0") ?? 0;
    });
    await fetchTenants();
  }

  Future<void> fetchTenants() async {
    if (buildingId == 0) {
      _showError("No valid building ID found.");
      setState(() => isLoading = false);
      return;
    }

    final url = Uri.parse("http://localhost:8000/api/getTenant/$buildingId");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          tenants = List<Map<String, dynamic>>.from(data);
          filteredTenants = List.from(tenants);
          isLoading = false;
        });
      } else {
        _showError("Loading error: ${response.statusCode}");
      }
    } catch (e) {
      _showError("Connection error: $e");
    }
  }

  void _filterTenants() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredTenants = tenants.where((tenant) {
        return (tenant['user_name']?.toLowerCase().contains(query) ?? false) ||
            (tenant['email']?.toLowerCase().contains(query) ?? false) ||
            (tenant['user_nid']?.toString().contains(query) ?? false) ||
            (tenant['user_tel']?.toString().contains(query) ?? false);
      }).toList();
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    setState(() => isLoading = false);
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      _showError("Invalid phone number.");
      return;
    }
    final Uri launchUri =
        Uri(scheme: 'tel', path: phoneNumber.replaceAll(RegExp(r'[\s-]+'), ''));
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      _showError("Could not launch phone dialer.");
    }
  }

  Future<void> _sendEmail(String emailAddress) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: emailAddress,
      query: encodeQueryParameters({
        'subject': 'Building Management Communication',
        'body': 'Dear Tenant,\n\n',
      }),
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      _showError("Could not launch email client.");
    }
  }

  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Search for a tenant...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredTenants.isEmpty
                    ? const Center(child: Text("No tenants found"))
                    : ListView.builder(
                        itemCount: filteredTenants.length,
                        itemBuilder: (context, index) {
                          var tenant = filteredTenants[index];
                          return Card(
                            margin: const EdgeInsets.all(10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.grey[300],
                                child: ClipOval(
                                  child: Image.network(
                                    tenant['user_image'] ??
                                        "http://127.0.0.1:8000/storage/users/1739804047.jpg",
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                          "assets/images/avatar.png",
                                          width: 50,
                                          height: 50);
                                    },
                                  ),
                                ),
                              ),
                              title: Text(tenant['user_name'] ?? 'Unknown name',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      "Email: ${tenant['email'] ?? 'Not provided'}"),
                                  Text(
                                      "National ID: ${tenant['user_nid'] ?? 'Not available'}"),
                                  Text(
                                      "Phone: ${tenant['user_tel'] ?? 'Not available'}"),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.email,
                                        color: Colors.blue),
                                    onPressed: tenant['email'] != null
                                        ? () => _sendEmail(tenant['email'])
                                        : null,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.phone,
                                        color: Colors.green),
                                    onPressed: tenant['user_tel'] != null
                                        ? () =>
                                            _makePhoneCall(tenant['user_tel'])
                                        : null,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.visibility,
                                        color: Colors.black),
                                    onPressed: () =>
                                        _showTenantDetails(context, tenant),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _refreshData(),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Future<void> _refreshData() async {
    setState(() {
      isLoading = true;
    });
    await _loadUserData();
  }

  void _showTenantDetails(BuildContext context, Map<String, dynamic> tenant) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(tenant['user_name'] ?? 'Unknown name'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[300],
                    child: ClipOval(
                      child: Image.network(
                        tenant['user_image'] ??
                            "http://127.0.0.1:8000/storage/users/1739804047.jpg",
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset("assets/images/avatar.png",
                              width: 100, height: 100);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.email, color: Colors.blue),
                      onPressed: tenant['email'] != null
                          ? () => _sendEmail(tenant['email'])
                          : null,
                    ),
                    Expanded(
                        child: Text(tenant['email'] ?? 'Not provided',
                            style: const TextStyle(fontSize: 16))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.phone, color: Colors.green),
                      onPressed: tenant['user_tel'] != null
                          ? () => _makePhoneCall(tenant['user_tel'])
                          : null,
                    ),
                    Expanded(
                        child: Text(tenant['user_tel'] ?? 'Not available',
                            style: const TextStyle(fontSize: 16))),
                  ],
                ),
                const SizedBox(height: 10),
                _detailRow(Icons.account_circle, Colors.orange, "National ID",
                    tenant['user_nid'] ?? 'Not available'),
                _detailRow(Icons.date_range, Colors.purple, "Creation Date",
                    tenant['user_date_creation'] ?? 'N/A'),
                _detailRow(Icons.date_range, Colors.red, "Expiration Date",
                    tenant['user_ending_date'] ?? 'N/A'),
                _detailRow(Icons.location_on, Colors.teal, "Address",
                    tenant['user_pre_address'] ?? 'N/A'),
                _detailRow(Icons.language, Colors.indigo, "Language",
                    tenant['user_currlang'] ?? 'N/A'),
                _detailRow(Icons.account_balance_wallet, Colors.brown, "Salary",
                    tenant['user_salary'] ?? 'N/A'),
                if (tenant['unit_number'] != null)
                  _detailRow(Icons.apartment, Colors.deepOrange, "Unit",
                      tenant['unit_number'] ?? 'N/A'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(IconData icon, Color color, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
