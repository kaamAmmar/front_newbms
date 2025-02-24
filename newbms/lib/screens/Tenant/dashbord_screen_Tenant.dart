import 'package:flutter/material.dart';

class DashbordScreenTenant extends StatefulWidget {
  const DashbordScreenTenant({super.key});

  @override
  State<DashbordScreenTenant> createState() => _DashbordScreenTenantState();
}

class _DashbordScreenTenantState extends State<DashbordScreenTenant> {
  Widget _buildEmptyRentalView(String viewType) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: 0.2,
            child: Column(
              children: [
                Icon(Icons.home, size: 80),
                Text(
                  'START NOW',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'BMS',
                  style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildEmptyRentalView("dashboard"), // Utilisation de la méthode définie
    );
  }
}
