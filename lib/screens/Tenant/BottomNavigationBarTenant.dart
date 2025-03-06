import 'package:flutter/material.dart';
import 'package:newbms/screens/Tenant/dashbord_screen_Tenant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavigationTenantScreen extends StatefulWidget {
  const BottomNavigationTenantScreen({super.key});

  @override
  State<BottomNavigationTenantScreen> createState() =>
      _BottomNavigationTenantScreenState();
}

class _BottomNavigationTenantScreenState
    extends State<BottomNavigationTenantScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;
  bool _showTabBar = false;
  int? buildingId;
  String userName = "Locataire";
  int userId = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? storedBuildingId =
        int.tryParse(prefs.getString("building_id") ?? "") ?? 0;

    setState(() {
      buildingId = storedBuildingId > 0 ? storedBuildingId : null;
      userName = prefs.getString("user_name") ?? "Locataire";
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
        _currentIndex = 3;
      }
    });
  }

  final List<Widget> _pages = [
    DashbordScreenTenant(),
    const Center(child: Text("Complaints")),
    const Center(child: Text("Payments")),
  ];

  final List<Widget> _tabPages = [
    const Center(child: Text("Rent")),
    const Center(child: Text("Report")),
    const Center(child: Text("Tenant Details")),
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
                    Tab(icon: Icon(Icons.payments, size: 18), text: "Rent"),
                    Tab(
                        icon: Icon(Icons.description, size: 18),
                        text: "Report"),
                    Tab(
                        icon: Icon(Icons.person_outline, size: 18),
                        text: "Details"),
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
          if (index == 3) {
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
          BottomNavigationBarItem(
              icon: Icon(Icons.warning), label: "Complaints"),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: "Payments"),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: "Plus"),
        ],
      ),
    );
  }
}
