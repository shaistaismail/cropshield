import 'package:flutter/material.dart';

import '../constant/app_color.dart';

class SymptomList extends StatelessWidget {
  final String title;
  final List<String> items;
  const SymptomList({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...items.map((s) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Icon(Icons.circle, size: 8, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(s)),
            ],
          ),
        )),
      ],
    );
  }
}