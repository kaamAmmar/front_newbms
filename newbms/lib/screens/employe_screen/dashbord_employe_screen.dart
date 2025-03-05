import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';

import '../../controllers/bloc/global_bloc.dart';
import 'widgets/stat_card.dart';

class DashbordEmployeScreen extends StatefulWidget {
  const DashbordEmployeScreen({super.key});

  @override
  State<DashbordEmployeScreen> createState() => _DashbordScreenState();
}

class _DashbordScreenState extends State<DashbordEmployeScreen> {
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
                  icon: FeatherIcons.home,
                  label: "Complaints",
                  color: Colors.red,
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
