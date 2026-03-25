import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/event_model.dart';
import '../controllers/auth_controller.dart';

class EventDetailView extends StatelessWidget {
  final EventModel event;

  const EventDetailView({Key? key, required this.event}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color severityColor;
    switch (event.severity) {
      case 'critical': severityColor = Colors.purple; break;
      case 'high': severityColor = Colors.red; break;
      case 'moderate': severityColor = Colors.orange; break;
      default: severityColor = Colors.green; break;
    }

    final authCtrl = Provider.of<AuthController>(context);
    final isFav = authCtrl.isFavorite(event.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        backgroundColor: severityColor,
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            onPressed: () async {
              await authCtrl.toggleFavorite(event.id);
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: severityColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: severityColor)
              ),
              child: Text(
                event.severity.toUpperCase(),
                style: TextStyle(color: severityColor, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Text(event.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16),
                const SizedBox(width: 4),
                Text(event.country, style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(width: 16),
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 4),
                Text(DateFormat.yMMMd().format(event.date)),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Text(event.description, style: const TextStyle(height: 1.5, fontSize: 16)),
            const SizedBox(height: 24),
            if (event.url.isNotEmpty)
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // url_launcher can be used here
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('External url launch omitted')));
                  },
                  icon: const Icon(Icons.open_in_browser),
                  label: const Text('View Original Source'),
                ),
              )
          ],
        ),
      ),
    );
  }
}
