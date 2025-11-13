import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import '../models/activity_model.dart' as models;
import '../models/activity_session_model.dart';
import '../models/place_model.dart';
import 'location_service.dart';
import 'place_service.dart';

class ActivityTrackerService {
  final LocationService _locationService = LocationService();
  final PlaceService _placeService = PlaceService();

  // Boxes Hive
  Box<ActivitySession>? _sessionsBox;
  Box<DailyStats>? _statsBox;

  // État actuel
  ActivitySession? _currentSession;
  models.ActivityType _currentActivityType = models.ActivityType.stationary;
  Place? _currentPlace;

  // Liste des points GPS accumulés
  final List<models.LocationPoint> _currentRoutePoints = [];

  // Timer pour vérifier périodiquement l'état
  Timer? _checkTimer;

  // Stream controller pour notifier les changements
  final StreamController<ActivitySession?> _sessionController =
      StreamController<ActivitySession?>.broadcast();

  final StreamController<DailyStats> _statsController =
      StreamController<DailyStats>.broadcast();

  // Getters pour les streams
  Stream<ActivitySession?> get sessionStream => _sessionController.stream;
  Stream<DailyStats> get statsStream => _statsController.stream;

  // ========== INITIALISER LE SERVICE ==========
  Future<void> init() async {
    await _placeService.init();
    _sessionsBox = await Hive.openBox<ActivitySession>('activity_sessions');
    _statsBox = await Hive.openBox<DailyStats>('daily_stats');
  }

  // ========== DÉMARRER LE TRACKING ==========
  Future<void> startTracking() async {
    // Vérifier les permissions
    final hasPermission = await _locationService.requestPermission();
    if (!hasPermission) {
      throw Exception('Permission GPS refusée');
    }

    // Obtenir la position initiale
    final initialPosition = await _locationService.getCurrentPosition();
    final initialPoint = _locationService.positionToLocationPoint(initialPosition);

    // Détecter le lieu initial
    _currentPlace = await _placeService.detectCurrentPlace(initialPoint);

    // Démarrer une nouvelle session
    _createNewSession(models.ActivityType.stationary, initialPoint);

    // Démarrer le suivi GPS en temps réel
    _locationService.startPositionStream(
      (position) => _onNewPosition(position),
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Mise à jour tous les 5 mètres
    );

    // Démarrer le timer de vérification (toutes les 10 secondes)
    _checkTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _checkAndUpdateActivity(),
    );
  }

  // ========== ARRÊTER LE TRACKING ==========
  Future<void> stopTracking() async {
    _locationService.stopPositionStream();
    _checkTimer?.cancel();

    // Terminer la session actuelle
    if (_currentSession != null && _currentSession!.isActive()) {
      await _endCurrentSession();
    }
  }

  // ========== CALLBACK NOUVELLE POSITION GPS ==========
  void _onNewPosition(Position position) {
    final locationPoint = _locationService.positionToLocationPoint(position);
    _currentRoutePoints.add(locationPoint);

    // Mettre à jour la session actuelle
    if (_currentSession != null) {
      final updatedSession = ActivitySession(
        id: _currentSession!.id,
        activityType: _currentSession!.activityType,
        startTime: _currentSession!.startTime,
        endTime: null,
        distance: _locationService.calculateTotalDistance(_currentRoutePoints),
        routePoints: List.from(_currentRoutePoints),
        placeId: _currentSession!.placeId,
        placeName: _currentSession!.placeName,
      );

      _currentSession = updatedSession;
      _sessionController.add(_currentSession);
    }
  }

  // ========== VÉRIFIER ET METTRE À JOUR L'ACTIVITÉ ==========
  Future<void> _checkAndUpdateActivity() async {
    if (_currentRoutePoints.length < 2) return;

    // Calculer la vitesse moyenne sur les derniers points (30 derniers max)
    final recentPoints = _currentRoutePoints.length > 30
        ? _currentRoutePoints.sublist(_currentRoutePoints.length - 30)
        : _currentRoutePoints;

    if (recentPoints.length < 2) return;

    final distance = _locationService.calculateTotalDistance(recentPoints);
    final duration = recentPoints.last.timestamp
        .difference(recentPoints.first.timestamp)
        .inSeconds;

    if (duration == 0) return;

    final avgSpeed = _locationService.calculateAverageSpeed(distance, duration);
    final detectedType = _locationService.detectActivityType(avgSpeed);

    // Si le type d'activité a changé
    if (detectedType != _currentActivityType) {
      print('Changement d\'activité: $_currentActivityType -> $detectedType');
      await _endCurrentSession();
      _createNewSession(detectedType, recentPoints.last);
      _currentActivityType = detectedType;
    }

    // Vérifier si le lieu a changé
    final detectedPlace = await _placeService.detectCurrentPlace(recentPoints.last);
    if (detectedPlace?.id != _currentPlace?.id) {
      print('Changement de lieu: ${_currentPlace?.name} -> ${detectedPlace?.name}');
      _currentPlace = detectedPlace;

      // Mettre à jour la session avec le nouveau lieu
      if (_currentSession != null) {
        final updatedSession = ActivitySession(
          id: _currentSession!.id,
          activityType: _currentSession!.activityType,
          startTime: _currentSession!.startTime,
          endTime: null,
          distance: _currentSession!.distance,
          routePoints: _currentSession!.routePoints,
          placeId: detectedPlace?.id,
          placeName: detectedPlace?.name,
        );

        _currentSession = updatedSession;
        _sessionController.add(_currentSession);
      }
    }
  }

  // ========== CRÉER UNE NOUVELLE SESSION ==========
  void _createNewSession(models.ActivityType type, models.LocationPoint startPoint) {
    _currentRoutePoints.clear();
    _currentRoutePoints.add(startPoint);

    _currentSession = ActivitySession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      activityType: type,
      startTime: DateTime.now(),
      endTime: null,
      distance: 0.0,
      routePoints: [startPoint],
      placeId: _currentPlace?.id,
      placeName: _currentPlace?.name,
    );

    _sessionController.add(_currentSession);
  }

  // ========== TERMINER LA SESSION ACTUELLE ==========
  Future<void> _endCurrentSession() async {
    if (_currentSession == null || !_currentSession!.isActive()) return;

    final endedSession = ActivitySession(
      id: _currentSession!.id,
      activityType: _currentSession!.activityType,
      startTime: _currentSession!.startTime,
      endTime: DateTime.now(),
      distance: _currentSession!.distance,
      routePoints: _currentSession!.routePoints,
      placeId: _currentSession!.placeId,
      placeName: _currentSession!.placeName,
    );

    // Sauvegarder dans Hive
    if (_sessionsBox != null) {
      await _sessionsBox!.put(endedSession.id, endedSession);
    }

    // Mettre à jour les statistiques journalières
    await _updateDailyStats(endedSession);

    _sessionController.add(endedSession);
  }

  // ========== METTRE À JOUR LES STATISTIQUES JOURNALIÈRES ==========
  Future<void> _updateDailyStats(ActivitySession session) async {
    if (_statsBox == null) return;

    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    // Récupérer les stats du jour ou créer nouvelles
    DailyStats? stats = _statsBox!.get(dateKey);

    if (stats == null) {
      stats = DailyStats(
        date: today,
        sessionIds: [],
        placesDuration: {},
      );
    }

    final duration = session.getDuration();

    // Mettre à jour selon le type d'activité
    int newStationary = stats.totalStationarySeconds;
    int newWalking = stats.totalWalkingSeconds;
    int newRunning = stats.totalRunningSeconds;

    switch (session.activityType) {
      case models.ActivityType.stationary:
        newStationary += duration;
        break;
      case models.ActivityType.walking:
        newWalking += duration;
        break;
      case models.ActivityType.running:
        newRunning += duration;
        break;
    }

    // Mettre à jour la durée par lieu
    Map<String, int> newPlacesDuration = Map.from(stats.placesDuration);
    if (session.placeId != null) {
      newPlacesDuration[session.placeId!] =
          (newPlacesDuration[session.placeId!] ?? 0) + duration;
    }

    // Créer les nouvelles stats
    final updatedStats = DailyStats(
      date: stats.date,
      totalStationarySeconds: newStationary,
      totalWalkingSeconds: newWalking,
      totalRunningSeconds: newRunning,
      totalDistance: stats.totalDistance + session.distance,
      sessionIds: [...stats.sessionIds, session.id],
      placesDuration: newPlacesDuration,
    );

    // Sauvegarder
    await _statsBox!.put(dateKey, updatedStats);
    _statsController.add(updatedStats);
  }

  // ========== OBTENIR LES STATS DU JOUR ==========
  DailyStats? getTodayStats() {
    if (_statsBox == null) return null;

    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    return _statsBox!.get(dateKey);
  }

  // ========== OBTENIR LA SESSION ACTUELLE ==========
  ActivitySession? getCurrentSession() {
    return _currentSession;
  }

  // ========== NETTOYER LES RESSOURCES ==========
  void dispose() {
    _locationService.stopPositionStream();
    _checkTimer?.cancel();
    _sessionController.close();
    _statsController.close();
  }
}
