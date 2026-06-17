import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/intervention.dart';

class InterventionCard extends StatelessWidget {
  final Intervention intervention;

  const InterventionCard({super.key, required this.intervention});

  Color _urgencyColor() {
    switch (intervention.urgencyLevel) {
      case 'Élevé':
        return Colors.red;
      case 'Moyen':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final hasDescription = (intervention.description ?? '').isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _urgencyColor().withOpacity(0.15),
          child: Icon(Icons.pets, color: _urgencyColor()),
        ),
        title: Text('${intervention.animalType} — ${intervention.commune}'),
        subtitle: Text(
          'Le ${dateFormat.format(intervention.interventionDate)}'
          '${hasDescription ? '\n${intervention.description}' : ''}',
        ),
        isThreeLine: hasDescription,
        trailing: Chip(
          label: Text(intervention.urgencyLevel),
          backgroundColor: _urgencyColor().withOpacity(0.15),
          labelStyle: TextStyle(
            color: _urgencyColor(),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
