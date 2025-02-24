import 'package:flutter/material.dart';
import 'package:newbms/screens/Tenant/BottomNavigationBarTenant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';

class HomeTenantScreen extends StatefulWidget {
  const HomeTenantScreen({super.key});

  @override
  State<HomeTenantScreen> createState() => _HomeTenantScreenState();
}

class _HomeTenantScreenState extends State<HomeTenantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int pendingPayments = 0;
  int openComplaints = 0;
  int maintenanceRequests = 0;
  int totalNotices = 0;
  bool isLoading = true;

  String userName = "";
  String userId = "";
  String userImage = "";
  int unitId = 0;
  int buildingId = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
    if (buildingId == 0)
      return; // Si buildingId est invalide, ne pas appeler l'API

    String apiUrl = "http://localhost:8000/api/buildingdata/$buildingId";
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          pendingPayments = data['Payments'] ?? 0;
          openComplaints = data['Complaints'] ?? 0;
          maintenanceRequests = data['Maintenance'] ?? 0;
          totalNotices = data['Notices'] ?? 0;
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
        title: Text("Bonjour, $userName"),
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
            icon: Icon(Icons.notifications, color: Colors.amber),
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
                        icon: FeatherIcons.dollarSign,
                        label: "Paiements en attente",
                        color: Colors.blue,
                        value: pendingPayments.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.alertCircle,
                        label: "Plaintes ouvertes",
                        color: Colors.orange,
                        value: openComplaints.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.settings,
                        label: "Maintenance",
                        color: Colors.purple,
                        value: maintenanceRequests.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.clipboard,
                        label: "Annonces",
                        color: Colors.green,
                        value: totalNotices.toString(),
                      ),
                    ],
                  ),
                ),

                // Espace pour le contenu principal
                Expanded(
                  child: BottomNavigationTenantScreen(),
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

  const StatCard({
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
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          textAlign: TextAlign.center,
        ),
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ],
    );
  }
}
