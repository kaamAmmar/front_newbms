import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/screens/Admin/Floor/floor_list_screen.dart';
import 'package:newbms/screens/Admin/owner/list_owner_screen.dart';
import 'package:newbms/screens/Admin/unite/unite_list_screen.dart';


import '../../controllers/bloc/global_bloc.dart';

import 'package:newbms/components/dashboard_card.dart';

import 'dashbord_scren_admin.dart';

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

Widget build(BuildContext context) {
  return BlocConsumer<GlobalBloc, GlobalState>(
    listener: (context, state) {},
    builder: (context, state) {
      return Scaffold(
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Container(
                alignment: Alignment.topCenter,
                margin: const EdgeInsets.symmetric(vertical: 20.0),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  runAlignment: WrapAlignment.start,
                  spacing: 35.0,
                  runSpacing: 35.0,
                  children: [
                    DashboardCard(
                      icon: Icons.dashboard, // Already appropriate
                      title: 'Dashboard',
                      color: Colors.teal,
                      onTap: () {
                         Navigator.push(context, MaterialPageRoute(builder: (context)=>const DashbordScrenAdmin()));
                      },
                    ),
                    DashboardCard(
                      icon: Icons.layers, // Better represents floors/levels
                      title: 'Floor',
                      color: Colors.teal,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>const FloorListScreen()));
                      },
                    ),
                    DashboardCard(
                      icon: Icons.meeting_room, // Represents a unit/space
                      title: 'Unit',
                      color: Colors.teal,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>const UniteListScreen()));
                      },
                    ),
                    DashboardCard(
                      icon: Icons.apartment, // Better for buildings
                      title: 'Building',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                    DashboardCard(
                      icon: Icons.report, // Already appropriate
                      title: 'Complain',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                    DashboardCard(
                      icon: Icons.person_pin, // Represents ownership
                      title: 'Owner',
                      color: Colors.teal,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>const ListOwnerScreen()));
                      },
                    ),
                    DashboardCard(
                      icon: Icons.people_alt, // Better for tenants
                      title: 'Tenant',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                    DashboardCard(
                      icon: Icons.work, // Better for employees
                      title: 'Employee',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                    DashboardCard(
                      icon: Icons.description, // Represents contracts/documents
                      title: 'Contracts',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
      );
    },
  );
}}

