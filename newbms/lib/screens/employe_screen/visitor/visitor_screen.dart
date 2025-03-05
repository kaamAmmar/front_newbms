import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/screens/employe_screen/visitor/Add_visitor_screen.dart';
import '../../../controllers/bloc/global_bloc.dart'; // Assurez-vous que ce chemin est correct

class VisitorScreen extends StatefulWidget {
  const VisitorScreen({super.key});

  @override
  State<VisitorScreen> createState() => _VisitorScreenState();
}

class _VisitorScreenState extends State<VisitorScreen> {
  @override
  void initState() {
    super.initState();
    // Déclenche l'événement pour récupérer les visiteurs
    context.read<GlobalBloc>().add(GlobalfetchvisitorWithBuildingIdEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
        // Ajoutez ici une logique si vous voulez réagir à des changements d'état
      },
      builder: (context, state) {
        return Scaffold(
          body: _buildBody(state),
          floatingActionButton: _buildFloatingActionButton(state),
        );
      },
    );
  }

  Widget _buildBody(GlobalState state) {
    // Chargement en cours
    if (state.buildingId == -1) {
      return const Center(child: CircularProgressIndicator());
    }

    // Pas de buildingId valide
    if (state.buildingId == null) {
      return const Center(child: Text("No valid building ID found."));
    }

    // Vérifie si visitors est une liste et non vide
    if (state.visitors is! List || state.visitors.isEmpty) {
      return const Center(child: Text("No visitors found."));
    }

    // Construit la liste des visiteurs
    return ListView.builder(
      itemCount: state.visitors.length,
      itemBuilder: (context, index) {
        final visitor = state.visitors[index] as Map<String, dynamic>; // Typage explicite
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      visitor['visit_name'] ?? "No Name",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.date_range, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text("Issue Date: ${visitor['visit_issue_date'] ?? "N/A"}"),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.green),
                    const SizedBox(width: 8),
                    Text("Entry Time: ${visitor['visit_inttime'] ?? "N/A"}"),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.exit_to_app, color: Colors.red),
                    const SizedBox(width: 8),
                    Text("Out Time: ${visitor['visit_outtime'] ?? "N/A"}"),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text("Address: ${visitor['visit_adress'] ?? "N/A"}"),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.phone, color: Colors.blueAccent),
                    const SizedBox(width: 8),
                    Text("Mobile: ${visitor['visit_mobile'] ?? "N/A"}"),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget? _buildFloatingActionButton(GlobalState state) {
    // Affiche le bouton uniquement si buildingId est valide
    if (state.buildingId != null && state.buildingId != -1) {
      return FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) {
              return AddVisitorScreen(buildingId: state.buildingId!);
            },
          );
        },
        child: const Icon(Icons.add),
        backgroundColor: Colors.teal,
      );
    }
    return null; // Pas de bouton si buildingId est null ou invalide
  }
}