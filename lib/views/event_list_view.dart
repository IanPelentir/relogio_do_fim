import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/event_controller.dart';
import '../models/event_model.dart';
import 'event_detail_view.dart';

class EventListView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final eventCtrl = Provider.of<EventController>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search events...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (val) {
                    eventCtrl.setKeywordFilter(val);
                  },
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: 'All', // We need to sync this with EventController or use stateful widget if we want to show selected
                items: eventCtrl.availableCountries.map((c) {
                  return DropdownMenuItem(value: c, child: Container(constraints: BoxConstraints(maxWidth: 100), child: Text(c, overflow: TextOverflow.ellipsis)));
                }).toList(),
                onChanged: (val) {
                  if (val != null) eventCtrl.setCountryFilter(val);
                },
              )
            ],
          ),
        ),
        Expanded(
          child: eventCtrl.isLoading
              ? const Center(child: CircularProgressIndicator())
              : (eventCtrl.errorMessage != null)
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          eventCtrl.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      ),
                    )
                  : eventCtrl.events.isEmpty
                      ? const Center(child: Text('No events found.'))
                      : ListView.builder(
                      itemCount: eventCtrl.events.length,
                      itemBuilder: (context, index) {
                        final event = eventCtrl.events[index];
                        return EventTile(event: event);
                      },
                    ),
        ),
      ],
    );
  }
}

class EventTile extends StatelessWidget {
  final EventModel event;

  const EventTile({Key? key, required this.event}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color severityColor;
    switch (event.severity) {
      case 'critical': severityColor = Colors.purple; break;
      case 'high': severityColor = Colors.red; break;
      case 'moderate': severityColor = Colors.orange; break;
      default: severityColor = Colors.green; break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: severityColor.withOpacity(0.2),
          child: Icon(Icons.warning, color: severityColor),
        ),
        title: Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('${event.country} • ${DateFormat.yMMMd().format(event.date)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EventDetailView(event: event)),
          );
        },
      ),
    );
  }
}
