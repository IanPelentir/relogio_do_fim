import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/score_controller.dart';
import 'event_list_view.dart';
import 'favorites_view.dart';

class HomeView extends StatefulWidget {
  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  void _fetchData() async {
    final eventCtrl = Provider.of<EventController>(context, listen: false);
    await eventCtrl.fetchEvents();
    if (mounted) {
      final scoreCtrl = Provider.of<ScoreController>(context, listen: false);
      scoreCtrl.calculateScore(eventCtrl.events);
    }
  }

  final List<Widget> _children = [
    DashboardView(),
    EventListView(),
    FavoritesView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apocalypse Clock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthController>(context, listen: false).logout();
            },
          )
        ],
      ),
      body: _children[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}

class DashboardView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scoreCtrl = Provider.of<ScoreController>(context);
    final isL = Provider.of<EventController>(context).isLoading;

    if (isL || scoreCtrl.currentScore == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final score = scoreCtrl.currentScore!;
    Color riskColor;
    switch (score.riskLevel) {
      case 'Critical': riskColor = Colors.purple; break;
      case 'High': riskColor = Colors.red; break;
      case 'Moderate': riskColor = Colors.orange; break;
      case 'Attention': riskColor = Colors.yellow[700]!; break;
      default: riskColor = Colors.green; break;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Text('GLOBAL RISK SCORE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 16),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: CircularProgressIndicator(
                          value: score.totalScore / 100,
                          strokeWidth: 12,
                          backgroundColor: Colors.grey[300],
                          color: riskColor,
                        ),
                      ),
                      Text(
                        '${score.totalScore}',
                        style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: riskColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    score.riskLevel.toUpperCase(),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: riskColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Score Breakdown', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.warning, color: Colors.purple),
            title: const Text('Critical Events'),
            trailing: Text('${score.criticalCount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          ListTile(
            leading: const Icon(Icons.error, color: Colors.red),
            title: const Text('High/Moderate Events'),
            trailing: Text('${score.moderateCount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          ListTile(
            leading: const Icon(Icons.info, color: Colors.green),
            title: const Text('Low Risk Events'),
            trailing: Text('${score.lowCount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          const SizedBox(height: 24),
          Card(
            color: Colors.blueGrey[50],
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('How is this calculated?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text(
                    'The Apocalypse Score is determined by weighting currently tracked global events (disasters, conflicts, etc.) '
                    'fetched from the ReliefWeb API. Critical events hold a weight of 3, High is 2.5, Moderate is 2, and Low is 1. '
                    'The score is capped at 100 for dramatic visualization. This is an educational tool and not a predictive model.',
                    style: TextStyle(height: 1.4),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
