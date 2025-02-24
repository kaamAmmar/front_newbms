import 'package:flutter/material.dart';
import 'package:newbms/screens/Admin/bottom_navigation_admin_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';

class HomeAdminScreen extends StatefulWidget {
  const HomeAdminScreen({super.key});

  @override
  State<HomeAdminScreen> createState() => _HomeAdminScreenState();
}

class _HomeAdminScreenState extends State<HomeAdminScreen>  with SingleTickerProviderStateMixin {
    late TabController _tabController;
  int totalTenants = 0;
  int totalOwners = 0;
  int totalUnits = 0;
  int totalFloor = 0;
  bool isLoading = true;

  String userName = "";
  String userId = "";
  String userImage = "";
  int buildingId = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadUserData();
  }
   @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString("user_name") ?? "";
      userId = prefs.getString("user_id") ?? "";
      userImage = prefs.getString("user_image") ?? "";
      buildingId = int.tryParse(prefs.getString("building_id") ?? "") ?? 0;
    });
    await fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    if (buildingId == 0) return; // Si buildingId est invalide, ne pas appeler l'API

    String apiUrl = "http://localhost:8000/api/buildingdata/$buildingId";
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          totalTenants = data['tenant'] ?? 0;
          totalOwners = data['owner'] ?? 0;
          totalUnits = data['unite'] ?? 0;
          totalFloor = data['foolr'] ?? 0;
          isLoading = false;
        });
      } else {
        print("Erreur: Impossible de récupérer les données du tableau de bord");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Erreur lors du chargement des données: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, $userName"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
              });
              fetchDashboardData();
            },
          ),
          IconButton(
            icon: Icon(Icons.star, color: Colors.orange),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Statistiques au-dessus du TabBar
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      StatCard(
                        icon: FeatherIcons.users,
                        label: "Locataires",
                        color: Colors.blue,
                        value: totalTenants.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.user,
                        label: "Propriétaires",
                        color: Colors.green,
                        value: totalOwners.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.home,
                        label: "Units",
                        color: Colors.orange,
                        value: totalUnits.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.layers,
                        label: "Floor",
                        color: Colors.red,
                        value: totalUnits.toString(),
                      ),
                    ],
                  ),
                ),

                // TabBar sous les statistiques
                // TabBar(
                //   controller: _tabController,
                //   labelColor: Colors.teal,
                //   unselectedLabelColor: Colors.grey.shade600,
                //   indicatorColor: Colors.teal,
                //   tabs: [
                //     Tab(text: "Leave"),
                //     Tab(text: "Salary"),
                //     Tab(text: "Owner"),
                //     Tab(text: "Tenant"),
                //   ],
                // ),

                // Espace vide pour permettre aux pages d'occuper tout l'écran
                Expanded(
                    child: BottomNavigationAdminScreen (), // Ajoutez le BottomNavigation ici
                  ),
              ],
            ),
    );
  }
}

// Composant StatCard pour afficher les statistiques
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String value;

  StatCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color,
          radius: 25,
          child: Icon(icon, color: Colors.white),
        ),
        SizedBox(height: 5),
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ],
    );
  }
}