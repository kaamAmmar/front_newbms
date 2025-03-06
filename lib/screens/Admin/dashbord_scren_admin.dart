import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';

import '../../controllers/bloc/global_bloc.dart';
import '../employe_screen/widgets/stat_card.dart';

class DashbordScrenAdmin extends StatefulWidget {
  const DashbordScrenAdmin({super.key});

  @override
  State<DashbordScrenAdmin> createState() => _DashbordScreenState();
}

class _DashbordScreenState extends State<DashbordScrenAdmin> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Dashboard"),
            backgroundColor: Colors.teal,
            primary: true,
           
          ),
          body: Container(
                  alignment: Alignment.topCenter,
                  margin: const EdgeInsets.symmetric(vertical: 20.0),
            child: Wrap(
              alignment: WrapAlignment.start,
                    runAlignment: WrapAlignment.start,
              spacing: 35.0,
              runSpacing: 35.0,
              children: [
                 StatCard(
                  icon: FeatherIcons.layers,
                  label: "Floor",
                  color:const Color.fromARGB(255, 169, 152, 211),
                  value: state.totalFloor.toString(),
                ),
                 StatCard(
                  icon: Icons.meeting_room,
                  label: "Unite",
                  color: const Color.fromARGB(255, 169, 152, 211),
                  value: state.totalUnits.toString(),
                ),
                StatCard(
                  icon: FeatherIcons.user,
                  label: "Owner",
                  color: const Color.fromARGB(255, 169, 152, 211),
                  value: state.totalOwners.toString(),
                ),
                StatCard(
                  icon: FeatherIcons.users,
                  label: "Tenant",
                  color: const Color.fromARGB(255, 169, 152, 211),
                  value: state.totalTenants.toString(),
                ),
                StatCard(
                  icon: Icons.work,
                  label: "Employee",
                  color: const Color.fromARGB(255, 169, 152, 211),
                  value: state.totalEmployees.toString(),
                ),
                StatCard(
                  icon: FeatherIcons.home,
                  label: "Complaints",
                  color: const Color.fromARGB(255, 169, 152, 211),
                  value: state.openComplaints.toString(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
