// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/components/dashboard_card.dart';
import 'package:newbms/screens/employe_screen/dashbord_employe_screen.dart';
import 'package:newbms/screens/employe_screen/leave/leave_list_scree.dart';
import '../../controllers/bloc/global_bloc.dart';
import 'complain/complain_screen.dart';
import 'visitor/visitor_screen.dart';


class HomeEmployeeScreen extends StatefulWidget {
  const HomeEmployeeScreen({super.key});

  @override
  _HomeEmployeeScreenState createState() => _HomeEmployeeScreenState();
}

class _HomeEmployeeScreenState extends State<HomeEmployeeScreen>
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
              : 
                Container(
                  alignment: Alignment.topCenter,
                  margin: const EdgeInsets.symmetric(vertical: 20.0),
                  child: Wrap(
                    alignment: WrapAlignment.start,
                    runAlignment: WrapAlignment.start,
                    spacing: 35.0,
                    runSpacing: 35.0,
                    children: [
                      DashboardCard(
                        icon: Icons.dashboard,
                        title: 'Dashboard',
                        color: Colors.teal,
                        onTap: () {
                          // Add your navigation or action here
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>const DashbordEmployeScreen()));
                        },
                      ),
                      DashboardCard(
                        icon: Icons.report_problem,
                        title: 'Complain',
                        color: Colors.teal,
                        onTap: () {
                          // Add your navigation or action here
                           Navigator.push(context, MaterialPageRoute(builder: (context)=>const ComplainListScreen()));

                        },
                      ),
                      DashboardCard(
                        icon: Icons.person,
                        title: 'Visitor',
                        color: Colors.teal,
                        onTap: () {
                          // Add your navigation or action here
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>const VisitorScreen()));
                        },
                      ),
                      DashboardCard(
                        icon: Icons.report,
                        title: 'Report',
                        color: Colors.teal,
                        onTap: () {
                          // Add your navigation or action here
                        },
                      ),
                      DashboardCard(
                        icon: Icons.attach_money,
                        title: 'Salary',
                        color: Colors.teal,
                        onTap: () {
                          // Add your navigation or action here
                        },
                      ),
                      DashboardCard(
                        icon: Icons.weekend,
                        title: 'Leave',
                        color: Colors.teal,
                        onTap: () {
                          // Add your navigation or action here
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>const LeaveRequestTable()));
                        },
                      ),
                    ],
                  ),
                ),
    
        );
      },
    );
  }
}
