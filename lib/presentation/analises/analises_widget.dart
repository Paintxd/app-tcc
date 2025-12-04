import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../configuration/save_food_results.dart';

class AnalisesWidget extends StatefulWidget {
  const AnalisesWidget({super.key});

  @override
  State<AnalisesWidget> createState() => _AnalisesWidgetState();
}

class _AnalisesWidgetState extends State<AnalisesWidget> {
  List<Map<String, dynamic>> foodResults = [];

  @override
  void initState() {
    getLastData();
    super.initState();
  }

  Future<void> getLastData() async {
    try {
      final data = await SaveFoodResults().getUserFoodResults();
      setState(() {
        foodResults = data;
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Análises de Alimentos'),
      ),
      body: Container(
        padding: EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: foodResults.length,
          itemBuilder: (context, index) {
            final item = foodResults[index];
            final createdAtRaw = item['createdAt'];
            DateTime? createdAt;
            if (createdAtRaw is Timestamp) {
              createdAt = createdAtRaw.toDate();
            } else if (createdAtRaw is DateTime) {
              createdAt = createdAtRaw;
            } else if (createdAtRaw is String && createdAtRaw.isNotEmpty) {
              createdAt = DateTime.tryParse(createdAtRaw);
            }
            return Card(
              child: ListTile(
                leading: item['imageUrl'] != null && item['imageUrl'].toString().isNotEmpty
                    ? Image.network(item['imageUrl'], width: 50, height: 50, fit: BoxFit.cover)
                    : const Icon(Icons.fastfood),
                title: Text(item['food'] ?? ''),
                subtitle: Text(
                  'Calorias: ${item['calories'] ?? 0}\n'
                  'Proteína: ${item['proteina'] ?? 0}\n'
                  'Carboidrato: ${item['carboidrato'] ?? 0}\n'
                  'Gordura: ${item['gordura'] ?? 0}\n'
                  'Enviado em: ${createdAt != null ? "${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}" : "Data desconhecida"}',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
