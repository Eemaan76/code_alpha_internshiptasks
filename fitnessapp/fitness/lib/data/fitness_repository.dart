import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fitness_entry.dart';

abstract class FitnessRepository {
  Future<List<FitnessEntry>> loadEntries();
  Future<void> saveEntries(List<FitnessEntry> entries);
}

class LocalFitnessRepository implements FitnessRepository {
  static const String _storageKey = 'fitness_entries';

  @override
  Future<List<FitnessEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <FitnessEntry>[];
    }
    return FitnessEntry.decodeList(raw);
  }

  @override
  Future<void> saveEntries(List<FitnessEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, FitnessEntry.encodeList(entries));
  }
}

class FirestoreFitnessRepository implements FitnessRepository {
  FirestoreFitnessRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final String _collectionName = 'fitness_entries';

  @override
  Future<List<FitnessEntry>> loadEntries() async {
    final snapshot = await _firestore
        .collection(_collectionName)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => FitnessEntry.fromMap(doc.data()))
        .toList();
  }

  @override
  Future<void> saveEntries(List<FitnessEntry> entries) async {
    final batch = _firestore.batch();
    final collection = _firestore.collection(_collectionName);

    final existing = await collection.get();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }

    for (final entry in entries) {
      batch.set(collection.doc(entry.id), entry.toMap());
    }

    await batch.commit();
  }
}

class HybridFitnessRepository implements FitnessRepository {
  HybridFitnessRepository({
    required this.localRepository,
    this.firestoreRepository,
    required this.firebaseReady,
  });

  final LocalFitnessRepository localRepository;
  final FirestoreFitnessRepository? firestoreRepository;
  final bool firebaseReady;

  @override
  Future<List<FitnessEntry>> loadEntries() async {
    if (firebaseReady && firestoreRepository != null) {
      try {
        final cloudEntries = await firestoreRepository!.loadEntries();
        if (cloudEntries.isNotEmpty) {
          await localRepository.saveEntries(cloudEntries);
          return cloudEntries;
        }
      } catch (_) {
        // Use the local cache when cloud sync is unavailable.
      }
    }

    return localRepository.loadEntries();
  }

  @override
  Future<void> saveEntries(List<FitnessEntry> entries) async {
    await localRepository.saveEntries(entries);

    if (firebaseReady && firestoreRepository != null) {
      try {
        await firestoreRepository!.saveEntries(entries);
      } catch (_) {
        // Local persistence keeps the app usable when cloud sync is offline.
      }
    }
  }
}

Future<FitnessRepository> buildFitnessRepository() async {
  var firebaseReady = false;
  FirestoreFitnessRepository? firestoreRepository;

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    firestoreRepository = FirestoreFitnessRepository(FirebaseFirestore.instance);
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }

  return HybridFitnessRepository(
    localRepository: LocalFitnessRepository(),
    firestoreRepository: firestoreRepository,
    firebaseReady: firebaseReady,
  );
}