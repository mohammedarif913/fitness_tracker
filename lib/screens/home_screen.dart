import 'package:flutter/material.dart';
import 'dart:async';
import '../models/activity_model.dart';
import '../models/activity_session_model.dart';
import '../services/activity_tracker_service.dart';
import 'places_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ActivityTrackerService _trackerService = ActivityTrackerService();
  bool _isTracking = false;
  bool _isInitialized = false;

  ActivitySession? _currentSession;
  DailyStats? _todayStats;

  StreamSubscription? _sessionSubscription;
  StreamSubscription? _statsSubscription;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    try {
      await _trackerService.init();
      setState(() {
        _isInitialized = true;
        _todayStats = _trackerService.getTodayStats();
      });

      // S'abonner aux streams
      _sessionSubscription = _trackerService.sessionStream.listen((session) {
        setState(() {
          _currentSession = session;
        });
      });

      _statsSubscription = _trackerService.statsStream.listen((stats) {
        setState(() {
          _todayStats = stats;
        });
      });
    } catch (e) {
      print('Erreur initialisation: $e');
    }
  }

  Future<void> _toggleTracking() async {
    if (!_isInitialized) return;

    try {
      if (_isTracking) {
        await _trackerService.stopTracking();
        setState(() {
          _isTracking = false;
        });
      } else {
        await _trackerService.startTracking();
        setState(() {
          _isTracking = true;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  void dispose() {
    _sessionSubscription?.cancel();
    _statsSubscription?.cancel();
    _trackerService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PlacesScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bouton Start/Stop
            _buildTrackingButton(),

            const SizedBox(height: 24),

            // Session actuelle
            if (_isTracking && _currentSession != null)
              _buildCurrentSessionCard(),

            const SizedBox(height: 24),

            // Statistiques du jour
            const Text(
              'Statistiques du jour',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            _buildStatsCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingButton() {
    return ElevatedButton(
      onPressed: _toggleTracking,
      style: ElevatedButton.styleFrom(
        backgroundColor: _isTracking ? Colors.red : Colors.green,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_isTracking ? Icons.stop : Icons.play_arrow, size: 32),
          const SizedBox(width: 8),
          Text(
            _isTracking ? 'Arrêter le suivi' : 'Démarrer le suivi',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSessionCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getActivityIcon(_currentSession!.activityType),
                  color: _getActivityColor(_currentSession!.activityType),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getActivityName(_currentSession!.activityType),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_currentSession!.placeName != null)
                        Text(
                          'Lieu: ${_currentSession!.placeName}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSessionStat(
                  'Durée',
                  _formatDuration(_currentSession!.getDuration()),
                  Icons.timer,
                ),
                _buildSessionStat(
                  'Distance',
                  '${_currentSession!.distance.toStringAsFixed(2)} km',
                  Icons.directions_run,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blue),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    if (_todayStats == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('Aucune donnée pour aujourd\'hui'),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Carte Immobile
        _buildActivityStatCard(
          ActivityType.stationary,
          _todayStats!.totalStationarySeconds,
        ),
        const SizedBox(height: 12),

        // Carte Marche
        _buildActivityStatCard(
          ActivityType.walking,
          _todayStats!.totalWalkingSeconds,
        ),
        const SizedBox(height: 12),

        // Carte Course
        _buildActivityStatCard(
          ActivityType.running,
          _todayStats!.totalRunningSeconds,
        ),
        const SizedBox(height: 12),

        // Carte Distance totale
        Card(
          elevation: 2,
          child: ListTile(
            leading: const Icon(Icons.straighten, size: 32, color: Colors.orange),
            title: const Text(
              'Distance totale',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Text(
              '${_todayStats!.totalDistance.toStringAsFixed(2)} km',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityStatCard(ActivityType type, int seconds) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(
          _getActivityIcon(type),
          size: 32,
          color: _getActivityColor(type),
        ),
        title: Text(
          _getActivityName(type),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          _formatDuration(seconds),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  IconData _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.stationary:
        return Icons.stop_circle;
      case ActivityType.walking:
        return Icons.directions_walk;
      case ActivityType.running:
        return Icons.directions_run;
    }
  }

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.stationary:
        return Colors.grey;
      case ActivityType.walking:
        return Colors.blue;
      case ActivityType.running:
        return Colors.green;
    }
  }

  String _getActivityName(ActivityType type) {
    switch (type) {
      case ActivityType.stationary:
        return 'Immobile';
      case ActivityType.walking:
        return 'Marche';
      case ActivityType.running:
        return 'Course';
    }
  }

  String _formatDuration(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${secs}s';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }
}
