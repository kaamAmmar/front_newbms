import 'package:flutter/material.dart';

class DashbordScreen extends StatefulWidget {
  const DashbordScreen({super.key});

  @override
  State<DashbordScreen> createState() => _DashbordScreenState();
}

class _DashbordScreenState extends State<DashbordScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            spacing: 20.0,
            runSpacing: 20.0,
            children: [
              _buildMenuCard(
                icon: Icons.report_problem,
                title: 'Complain',
                color: Colors.teal,
                onTap: () {
                  // Add your navigation or action here
                },
              ),
              _buildMenuCard(
                icon: Icons.person,
                title: 'Visitor',
                color: Colors.teal,
                onTap: () {
                  // Add your navigation or action here
                },
              ),
              _buildMenuCard(
                icon: Icons.report,
                title: 'Report',
                color: Colors.greenAccent,
                onTap: () {
                  // Add your navigation or action here
                },
              ),
              _buildMenuCard(
                icon: Icons.attach_money,
                title: 'Salary',
                color: Colors.orangeAccent,
                onTap: () {
                  // Add your navigation or action here
                },
              ),
              _buildMenuCard(
                icon: Icons.beach_access,
                title: 'Leave',
                color: Colors.purpleAccent,
                onTap: () {
                  // Add your navigation or action here
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.1), color.withOpacity(0.3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    duration: const Duration(milliseconds: 200),
                    scale: 1.0,
                    child: Icon(
                      icon,
                      size: 40,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        onFocusChange: (hasFocus) {
          setState(() {
            // Trigger rebuild for animation
          });
        },
      ),
    );
  }
}