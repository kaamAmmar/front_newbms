import 'package:flutter/material.dart';
import 'package:newbms/screens/Owner/BottomNavigationBarOwner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';

class HomeOwnerScreen extends StatefulWidget {
  const HomeOwnerScreen({super.key});

  @override
  State<HomeOwnerScreen> createState() => _HomeOwnerScreenState();
}

class _HomeOwnerScreenState extends State<HomeOwnerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int totalUnits = 0;
  int totalRenters = 0;
  int totalEmployees = 0;
  int totalFunds = 0;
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
    if (buildingId == 0)
      return; // Ne pas appeler l'API si buildingId est invalide

    String apiUrl = "http://localhost:8000/api/buildingdata/$buildingId";
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          totalUnits = data['unite'] ?? 0;
          totalRenters = data['complain'] ?? 0;
          totalEmployees = data['employee'] ?? 0;
          totalFunds = data['floor'] ?? 0;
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
        title: Text("Bienvenue, $userName"),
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
                        icon: FeatherIcons.home,
                        label: "Unités",
                        color: Colors.purple,
                        value: totalUnits.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.users,
                        label: "Locataires",
                        color: Colors.blue,
                        value: totalRenters.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.briefcase,
                        label: "Employés",
                        color: Colors.green,
                        value: totalEmployees.toString(),
                      ),
                      StatCard(
                        icon: FeatherIcons.dollarSign,
                        label: "Finances",
                        color: Colors.orange,
                        value: totalFunds.toString(),
                      ),
                    ],
                  ),
                ),

                // Espace pour le contenu principal
                Expanded(
                  child: BottomNavigationOwnerScreen(),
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
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ],
    );
  }
}
