import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/event_controller.dart';
import 'event_list_view.dart'; // To reuse EventTile

class FavoritesView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authCtrl = Provider.of<AuthController>(context);
    final eventCtrl = Provider.of<EventController>(context);

    if (authCtrl.currentUser == null) {
      return const Center(child: Text('Not logged in'));
    }

    final favoriteIds = authCtrl.currentUser!.favoriteEventIds;
    final favEvents = eventCtrl.events.where((e) => favoriteIds.contains(e.id)).toList();

    if (favEvents.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('No favorite events yet.', style: TextStyle(color: Colors.grey, fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: favEvents.length,
      itemBuilder: (context, index) {
        return EventTile(event: favEvents[index]);
      },
    );
  }
}
