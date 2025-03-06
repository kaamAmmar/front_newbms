import 'package:flutter/material.dart';
import 'package:newbms/screens/Admin/Floor/floor_list_screen.dart';
import 'package:newbms/screens/Admin/dashbord_scren_admin.dart';
import 'package:newbms/screens/Admin/emplyoe/list_emplyoe_screen.dart';
import 'package:newbms/screens/Admin/owner/list_owner_screen.dart';
import 'package:newbms/screens/Admin/unite/unite_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavigationAdminScreen extends StatefulWidget {
  const BottomNavigationAdminScreen({super.key});

  @override
  State<BottomNavigationAdminScreen> createState() =>
      _BottomNavigationAdminScreenState();
}

class _BottomNavigationAdminScreenState
    extends State<BottomNavigationAdminScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;
  bool _showTabBar = false;
  int? buildingId;
  String userName = "Employé";
  int userId = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadBuildingId();
  }

  Future<void> _loadBuildingId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? storedBuildingId =
        int.tryParse(prefs.getString("building_id") ?? "") ?? 0;

    setState(() {
      buildingId = storedBuildingId > 0 ? storedBuildingId : null;
      userName = prefs.getString("user_name") ?? "Employé";
      userId = int.tryParse(prefs.getString("user_id") ?? "") ?? 0;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleTabBar(bool show) {
    setState(() {
      _showTabBar = show;
      if (show) {
        _currentIndex = 4;
      }
    });
  }

  final List<Widget> _pages = [
    DashbordScrenAdmin(),
    FloorListScreen(),
    UniteListScreen(),
    ListOwnerScreen(),
    Placeholder(),

  ];

  final List<Widget> _tabPages = [
    Placeholder(),
    ListEmployeeScreen(),
    Placeholder(),
    Placeholder(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          _showTabBar
              ? Column(
                children: [
                  TabBar(
                    controller: _tabController,
                    labelColor: Colors.teal,
                    unselectedLabelColor: Colors.grey.shade600,
                    indicatorColor: Colors.teal,
                    tabs: const [
                      Tab(
                        icon: Icon(Icons.people, size: 18),
                        text: "Tenant",
                      ), // Icone de locataire
                      Tab(
                        icon: Icon(Icons.work, size: 18),
                        text: "Employee",
                      ), // Icone d'employé
                      Tab(
                        icon: Icon(Icons.apartment, size: 18),
                        text: "Building",
                      ), // Icone de bâtiment
                      Tab(
                        icon: Icon(Icons.article, size: 18),
                        text: "Contracts",
                      ), // Icone de contrats
                    ],
                  ),

                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: _tabPages,
                    ),
                  ),
                ],
              )
              : _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 4) {
            _toggleTabBar(true);
          } else {
            setState(() {
              _currentIndex = index;
              _showTabBar = false;
            });
          }
        },
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.layers), label: "Floor"),
          BottomNavigationBarItem(icon: Icon(Icons.apartment), label: "Unit"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Owner"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "More"),
        ],
      ),
    );
  }
}
