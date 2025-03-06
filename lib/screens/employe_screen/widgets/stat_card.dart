import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String value;

  const StatCard({super.key, 
    required this.icon,
    required this.label,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(10),
      child:Column(
        children: 
        [
          Icon(icon),
         const SizedBox(height: 5,),
         Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5,),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      )
    );
  }
}