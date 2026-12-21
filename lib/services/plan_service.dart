import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/study_models.dart';

class PlanService {
  bool firebaseReady = false;
  Future<void> initialize() async {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
    const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
    if ([apiKey, appId, sender, project].any((v) => v.isEmpty)) return;
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: sender,
        projectId: project,
      ),
    );
    firebaseReady = true;
  }

  User? get user => firebaseReady ? FirebaseAuth.instance.currentUser : null;
  Stream<User?> get authChanges => firebaseReady
      ? FirebaseAuth.instance.authStateChanges()
      : Stream<User?>.value(null);
  Future<void> signIn(
    String email,
    String password, {
    required bool create,
  }) async {
    if (!firebaseReady) throw StateError('Firebase is not configured');
    if (create) {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } else {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    }
  }

  Future<void> signOut() async {
    if (firebaseReady) await FirebaseAuth.instance.signOut();
  }

  Future<List<StudyPlan>> loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('study_plans_v1');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => StudyPlan.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<void> saveLocal(List<StudyPlan> plans) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'study_plans_v1',
      jsonEncode(plans.map((p) => p.toJson()).toList()),
    );
  }

  CollectionReference<Map<String, dynamic>> get _collection {
    final uid = user?.uid;
    if (uid == null) throw StateError('Sign in required');
    return FirebaseFirestore.instance
        .collection('students')
        .doc(uid)
        .collection('plans');
  }

  Stream<List<StudyPlan>> watchCloud() => _collection.snapshots().map(
    (snapshot) =>
        snapshot.docs.map((d) => StudyPlan.fromJson(d.data())).toList(),
  );
  Future<void> putCloud(StudyPlan plan) =>
      _collection.doc(plan.id).set(plan.toJson());
  Future<void> deleteCloud(String id) => _collection.doc(id).delete();
}
