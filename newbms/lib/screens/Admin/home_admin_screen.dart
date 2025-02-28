import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/screens/Admin/bottom_navigation_admin_screen.dart';

import 'package:flutter_feather_icons/flutter_feather_icons.dart';

import '../../controllers/bloc/global_bloc.dart';
import '../Tenant/home_tenant_screen.dart';

class HomeAdminScreen extends StatefulWidget {
  const HomeAdminScreen({super.key});

  @override
  State<HomeAdminScreen> createState() => _HomeAdminScreenState();
}

class _HomeAdminScreenState extends State<HomeAdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
        context.read<GlobalBloc>().add(GlobalLoadUserDataEvent());

  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
      },
      builder: (context, state) {
        return Scaffold(
          
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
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
                            value: state.totalTenants.toString(),
                          ),
                          StatCard(
                            icon: FeatherIcons.user,
                            label: "Propriétaires",
                            color: Colors.green,
                            value: state.totalOwners.toString(),
                          ),
                          StatCard(
                            icon: FeatherIcons.home,
                            label: "Units",
                            color: Colors.orange,
                            value: state.totalUnits.toString(),
                          ),
                          StatCard(
                            icon: FeatherIcons.layers,
                            label: "Floor",
                            color: Colors.red,
                            value: state.totalFloor.toString(),
                          ),
                           StatCard(
                            icon: Icons.work,
                            label: "Employee",
                            color: Colors.deepPurpleAccent,
                            value: state.totalEmployees.toString(),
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
                    const Expanded(
                      child:
                          BottomNavigationAdminScreen(), // Ajoutez le BottomNavigation ici
                    ),
                  ],
                ),
        );
      },
    );
  }
}

