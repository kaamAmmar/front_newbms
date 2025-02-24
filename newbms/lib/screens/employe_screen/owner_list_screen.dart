import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class OwnerListScreen extends StatefulWidget {
  final int buildingId;

  const OwnerListScreen({super.key, required this.buildingId});

  @override
  _OwnerListScreenState createState() => _OwnerListScreenState();
}

class _OwnerListScreenState extends State<OwnerListScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> owners = [];

  Future<void> fetchOwners() async {
    final url = Uri.parse(
        "http://127.0.0.1:8000/api/listOwnersByBuilding/${widget.buildingId}");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          owners = List<Map<String, dynamic>>.from(data['data']);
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

  @override
  void initState() {
    super.initState();
    fetchOwners();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
   
 body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: owners.length,
              itemBuilder: (context, index) {
                var owner = owners[index];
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
                    title: Text(owner['user_name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.email, color: Colors.blue),
                            const SizedBox(width: 10),
                            Text(owner['email']),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.phone, color: Colors.green),
                            const SizedBox(width: 10),
                            Text(owner['user_tel']),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.account_circle, color: Colors.orange),
                            const SizedBox(width: 10),
                            Text(owner['user_nid']),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.visibility,
                          color: Colors.black), // Noir pour l'icône de voir
                      onPressed: () {
                        _showOwnerDetails(context, owner);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showOwnerDetails(BuildContext context, Map<String, dynamic> owner) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(owner['user_name']),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    backgroundColor: Colors.grey[300],
                    child: ClipOval(
                      child: Image.network(
                        owner[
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
                    Text(owner['email']),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.phone, color: Colors.green),
                    const SizedBox(width: 10),
                    Text(owner['user_tel']),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.account_circle, color: Colors.orange),
                    const SizedBox(width: 10),
                    Text(owner['user_nid']),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.date_range, color: Colors.purple),
                    const SizedBox(width: 10),
                    Text("Création: ${owner['user_date_creation']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.date_range, color: Colors.red),
                    const SizedBox(width: 10),
                    Text("Expiration: ${owner['user_ending_date']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.teal),
                    const SizedBox(width: 10),
                    Text("Adresse: ${owner['user_pre_address']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.language, color: Colors.indigo),
                    const SizedBox(width: 10),
                    Text("Langue: ${owner['user_currlang']}"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Colors.brown),
                    const SizedBox(width: 10),
                    Text("Salaire: ${owner['user_salary']}"),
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
