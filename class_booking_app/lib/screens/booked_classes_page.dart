import 'package:material_ui/material_ui.dart';

import '../models/class_offering.dart';

class BookedClassesPage extends StatelessWidget {
  const BookedClassesPage({super.key, required this.bookedClasses});

  final List<ClassOffering> bookedClasses;

  @override
  Widget build(BuildContext context) {
    if (bookedClasses.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No classes booked yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Book a class from the calendar to see it here.'),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookedClasses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final bookedClass = bookedClasses[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green),
            title: Text(bookedClass.name),
            subtitle: Text('${bookedClass.dateLabel} - ${bookedClass.time}'),
          ),
        );
      },
    );
  }
}
