import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sensor_data.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  void _checkAuth() {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('Utilisateur non authentifié');
    }
  }

  // ═══════════════════════════════════════════════════════
  // Référence à la base de données Realtime Database
  // Projet : homesense-ai
  // URL : https://homesense-ai-default-rtdb.firebaseio.com
  // ═══════════════════════════════════════════════════════
  final DatabaseReference _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://homesense-ai-default-rtdb.firebaseio.com',
  ).ref('smart_house');

  // ═══ ÉCRITURE des données capteurs vers Firebase ═══
  Future<void> updateSensorData(SensorData data) async {
    try {
      _checkAuth();
      await _db.child('sensors_data').update({
        'temperature': data.temperature,
        'humidity': data.humidity,
        'lux': data.lux,
        'isNight': data.isNight,
        'motion': data.motion,
        'soundLevel': data.soundLevel,
        'soundDetected': data.soundDetected,
        'gasLevel': data.gasLevel,
        'gasDetected': data.gasDetected,
        'flameLevel': data.flameLevel,
        'flameDetected': data.flameDetected,
        'lastUpdate': ServerValue.timestamp,
      });
    } catch (e) {
      debugPrint('[Firebase] Erreur updateSensorData: $e');
    }
  }

  // ═══ ÉCRITURE de l'état des appareils ═══
  Future<void> updateDeviceStates(SensorData data) async {
    try {
      _checkAuth();
      await _db.child('devices').update({
        'door/status': data.servoOuvert,
        'buzzer/status': data.buzzerOn,
        'led_rouge/status': data.ledRougeOn,
        'led_verte/status': data.ledVerteOn,
      });
    } catch (e) {
      debugPrint('[Firebase] Erreur updateDeviceStates: $e');
    }
  }

  // ═══ ÉCRITURE d'une alerte dans l'historique ═══
  Future<void> logAlert(String message, int priority) async {
    try {
      _checkAuth();
      // Mettre à jour l'alerte active
      await _db.child('alerts').update({
        'active': true,
        'priority': priority,
        'message': message,
      });
      // Ajouter dans l'historique
      await _db.child('alerts/history').push().set({
        'message': message,
        'priority': priority,
        'timestamp': ServerValue.timestamp,
      });
      debugPrint('[Firebase] Alerte enregistrée: $message');
    } catch (e) {
      debugPrint('[Firebase] Erreur logAlert: $e');
    }
  }

  // ═══ Réinitialiser l'alerte active ═══
  Future<void> clearActiveAlert() async {
    try {
      _checkAuth();
      await _db.child('alerts').update({
        'active': false,
        'priority': 0,
        'message': '',
      });
    } catch (e) {
      debugPrint('[Firebase] Erreur clearActiveAlert: $e');
    }
  }

  // ═══ ÉCRITURE de la prédiction de température ═══
  Future<void> updatePrediction(double predictedTemp) async {
    try {
      _checkAuth();
      await _db.child('predictions').update({
        'predicted_temp': predictedTemp,
        'lastUpdate': ServerValue.timestamp,
      });
    } catch (e) {
      debugPrint('[Firebase] Erreur updatePrediction: $e');
    }
  }

  // ═══════════════════════════════════════════════════════
  // ÉCOUTE EN TEMPS RÉEL (Streams)
  // Utile pour recevoir les données depuis Firebase
  // quand on n'est PAS connecté à l'ESP32 directement
  // ═══════════════════════════════════════════════════════

  /// Écouter les données capteurs en temps réel
  Stream<DatabaseEvent> listenToSensors() {
    _checkAuth();
    return _db.child('sensors_data').onValue;
  }

  /// Écouter l'état des appareils en temps réel
  Stream<DatabaseEvent> listenToDevices() {
    _checkAuth();
    return _db.child('devices').onValue;
  }

  /// Écouter les alertes en temps réel
  Stream<DatabaseEvent> listenToAlerts() {
    _checkAuth();
    return _db.child('alerts').onValue;
  }

  /// Écouter les prédictions en temps réel
  Stream<DatabaseEvent> listenToPredictions() {
    _checkAuth();
    return _db.child('predictions').onValue;
  }

  // ═══ LECTURE unique des données ═══
  Future<SensorData?> fetchSensorData() async {
    try {
      _checkAuth();
      final snapshot = await _db.child('sensors_data').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return SensorData.fromJson(data);
      }
    } catch (e) {
      debugPrint('[Firebase] Erreur fetchSensorData: $e');
    }
    return null;
  }

  /// Récupérer l'historique des alertes
  Future<List<Map<String, dynamic>>> fetchAlertHistory() async {
    try {
      _checkAuth();
      final snapshot = await _db
          .child('alerts/history')
          .orderByChild('timestamp')
          .limitToLast(50)
          .get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.entries.map((e) {
          final val = Map<String, dynamic>.from(e.value as Map);
          return val;
        }).toList()
          ..sort((a, b) =>
              (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
      }
    } catch (e) {
      debugPrint('[Firebase] Erreur fetchAlertHistory: $e');
    }
    return [];
  }
}
