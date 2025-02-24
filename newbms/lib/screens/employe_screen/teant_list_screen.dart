import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TenantListScreen extends StatefulWidget {
  final int buildingId;

  const TenantListScreen({super.key, required this.buildingId});

  @override
  _TenantListScreenState createState() => _TenantListScreenState();
}

class _TenantListScreenState extends State<TenantListScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> tenants = [];
  String userName = "";
  String userId = "";
  String userImage = "";
  int buildingId = 0;

  Future<void> fetchTenants() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/getTenant/${widget.buildingId}");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          tenants = List<Map<String, dynamic>>.from(data);
          isLoading = false;
        });
      } else {
        print("Erreur: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Erreur de connexion: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString("user_name") ?? "Employé";
      userId = prefs.getString("user_id") ?? "";
      userImage = prefs.getString("userImage") ?? "";
      buildingId = int.tryParse(prefs.getString("building_id") ?? "") ?? 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
    fetchTenants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
  body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: tenants.length,
              itemBuilder: (context, index) {
                var tenant = tenants[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[300],
                      child: ClipOval(
                          child: Image.network(
                        "http://127.0.0.1:8000/storage/users/1739804047.jpg",
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset("assets/images/avatar.png",
                              width: 50, height: 50);
                        },
                      )),
                    ),
                    title: Text(tenant['user_name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.email, color: Colors.blue),
                            const SizedBox(width: 10),
                            Text(tenant['email']),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.phone, color: Colors.green),
                            const SizedBox(width: 10),
                            Text(tenant['user_tel']),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.account_circle, color: Colors.orange),
                            const SizedBox(width: 10),
                            Text(tenant['user_nid']),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.visibility,
                          color: Colors.black), // Noir pour l'icône de voir
                      onPressed: () {
                        _showTenantDetails(context, tenant);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }


      

  void _showTenantDetails(BuildContext context, Map<String, dynamic> tenant) {
     showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(tenant['user_name']),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    backgroundColor: Colors.grey[300],
                    child: ClipOval(
                      child: Image.network(
                        tenant[
                            'user_image'], // Utilisation directe de l'URL fournie par l'API
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset("assets/images/avatar.png",
                              width: 50, height: 50);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.email, color: Colors.blue),
                    const SizedBox(width: 10),
                    Text(tenant['email']),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.phone, color: Colors.green),
                    const SizedBox(width: 10),
                    Text(tenant['user_tel']),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.account_circle, color: Colors.orange),
                    const SizedBox(width: 10),
                    Text(tenant['user_nid']),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.date_range, color: Colors.purple),
                    const SizedBox(width: 10),
                    Text("Création: ${tenant['user_date_creation']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.date_range, color: Colors.red),
                    const SizedBox(width: 10),
                    Text("Expiration: ${tenant['user_ending_date']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.teal),
                    const SizedBox(width: 10),
                    Text("Adresse: ${tenant['user_pre_address']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.language, color: Colors.indigo),
                    const SizedBox(width: 10),
                    Text("Langue: ${tenant['user_currlang']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Colors.brown),
                    const SizedBox(width: 10),
                    Text("Salaire: ${tenant['user_salary']}"),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Fermer'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
