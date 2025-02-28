import 'package:flutter/material.dart';
import 'package:newbms/screens/employe_screen/complain/complain_screen.dart';
import 'package:newbms/screens/employe_screen/dashbord_employe_screen.dart';
import 'package:newbms/screens/employe_screen/leave/leave_list_scree.dart';
import 'package:newbms/screens/employe_screen/owner_list_screen.dart';
import 'package:newbms/screens/employe_screen/profil_emplyoe_screen.dart';
import 'package:newbms/screens/employe_screen/report/report_screen.dart';
import 'package:newbms/screens/employe_screen/teant_list_screen.dart';
import 'package:newbms/screens/employe_screen/visitor/visitor_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavigation extends StatefulWidget {
  @override
  _BottomNavigationState createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;
  bool _showTabBar = false;
  int? buildingId;
  String userName = "Employé"; // Valeur par défaut
  int userId = 0; // Valeur par défaut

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
      userId =
          int.tryParse(prefs.getString("user_id") ?? "") ??
          0; // Assure que userId ne soit pas null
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
        _currentIndex = 4; // Forcer l'index sur "Plus"
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      DashbordEmployeScreen(),
      VisitorScreen(),
      ComplainListScreen(),
      ReportVisitor(),
      ProfilEmplyoeScreen(),
    ];

    final List<Widget> _tabPages = [
      userId != 0 ? LeaveRequestTable(userId: userId) : Text("No User ID"),
      Text("Salary Content"),
      buildingId != null
          ? OwnerListScreen(buildingId: buildingId!)
          : Text("No Building ID"),
      buildingId != null
          ? TenantListScreen(buildingId: buildingId!)
          : Text("No Building ID"),
    ];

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
                        icon: Icon(Icons.event_busy, size: 18),
                        text: "Leave",
                      ), // Icône pour congés
                      Tab(
                        icon: Icon(Icons.attach_money, size: 18),
                        text: "Salary",
                      ), // Icône pour salaire
                      Tab(
                        icon: Icon(Icons.person, size: 18),
                        text: "Owner",
                      ), // Icône pour propriétaire
                      Tab(
                        icon: Icon(Icons.people, size: 18),
                        text: "Tenant",
                      ), // Icône pour locataire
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
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Visitor"),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_a_photo),
            label: "Complaint",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Report"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "More"),
        ],
      ),
    );
  }
}
