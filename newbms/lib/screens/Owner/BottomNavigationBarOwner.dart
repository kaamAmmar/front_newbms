import 'package:flutter/material.dart';

import 'package:newbms/screens/Owner/dashbord_screen_Owner.dart'; // Corrected typo in 'dashboard'
import 'package:newbms/screens/Owner/list_employer.dart';
import 'package:newbms/screens/Owner/list_tenant.dart';
import 'package:newbms/screens/Owner/list_unit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavigationOwnerScreen extends StatefulWidget {
  const BottomNavigationOwnerScreen({super.key});

  @override
  State<BottomNavigationOwnerScreen> createState() =>
      _BottomNavigationOwnerScreenState();
}

class _BottomNavigationOwnerScreenState
    extends State<BottomNavigationOwnerScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;
  bool _showTabBar = false;
  int? buildingId;
  String userName = "Propriétaire";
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
      userName = prefs.getString("user_name") ?? "Propriétaire";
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
        _currentIndex = 5;
      }
    });
  }

  final List<Widget> _pages = [
    const DashbordScreenOwner(),
    UnitListScreen(),
    ListEmployer(),
    TenantList(),
    const Center(child: Text("Renters")),
  ];

  final List<Widget> _tabPages = [
    const Center(child: Text("Complaints")),
    const Center(child: Text("Maintenance")),
    const Center(child: Text("Rental Reports")),
    const Center(child: Text("Owner Tools")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _showTabBar
          ? Column(
              children: [
                TabBar(
                  controller: _tabController,
                  labelColor: Colors.teal,
                  unselectedLabelColor: Colors.grey.shade600,
                  indicatorColor: Colors.teal,
                  tabs: const [
                    Tab(
                        icon: Icon(Icons.warning, size: 18),
                        text: "Complaints"),
                    Tab(icon: Icon(Icons.build, size: 18), text: "Maintenance"),
                    Tab(
                        icon: Icon(Icons.document_scanner, size: 18),
                        text: "Reports"),
                    Tab(
                        icon: Icon(Icons.handyman, size: 18),
                        text: "Owner Tools"),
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
          if (index == 5) {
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
              icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.apartment), label: "Units"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Employees"),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet), label: "Fund"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Renters"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "Plus"),
        ],
      ),
    );
  }
}
