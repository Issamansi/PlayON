import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
const emulated = project == '';
const emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '127.0.0.1',
);

Future<void> connectFirebase() async {
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  if (!emulated && [appId, apiKey, sender].any((s) => s.trim().isEmpty)) {
    throw StateError('Incomplete Firebase configuration');
  }
  final platform = kIsWeb
      ? 'web'
      : defaultTargetPlatform == TargetPlatform.iOS
      ? 'ios'
      : 'android';
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: emulated ? 'local-demo-playon-key' : apiKey,
        appId: emulated
            ? '1:123456789012:$platform:0123456789abcdef012345'
            : appId,
        messagingSenderId: emulated ? '123456789012' : sender,
        projectId: emulated ? 'demo-playon' : project,
        iosBundleId: 'jo.playon.playon',
      ),
    );
  }
  if (emulated) {
    await FirebaseAuth.instance.useAuthEmulator(
      emulatorHost,
      9099,
      automaticHostMapping: !const bool.hasEnvironment("EMULATOR_HOST"),
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      emulatorHost,
      8088,
      automaticHostMapping: !const bool.hasEnvironment("EMULATOR_HOST"),
    );
  }
}

class Training {
  final String? id;
  final String title, notes;
  final int sport, minutes;
  final DateTime date;
  final bool done;
  const Training({
    this.id,
    required this.title,
    required this.sport,
    required this.minutes,
    required this.date,
    this.notes = '',
    this.done = false,
  });
  factory Training.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final day = (data['date'] as Timestamp).toDate().toUtc();
    return Training(
      id: doc.id,
      title: data['title'],
      sport: data['sport'],
      minutes: data['minutes'],
      date: DateTime(day.year, day.month, day.day),
      notes: data['notes'],
      done: data['done'],
    );
  }
  Map<String, dynamic> toMap() => {
    'title': title.trim(),
    'sport': sport,
    'minutes': minutes,
    'date': Timestamp.fromDate(DateTime.utc(date.year, date.month, date.day)),
    'notes': notes.trim(),
    'done': done,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

abstract interface class Diary {
  Stream<List<Training>> watch();
  Future<void> save(Training item);
  Future<void> remove(String id);
}

class FirestoreDiary implements Diary {
  FirestoreDiary(User user)
    : _items = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('sessions');
  final CollectionReference<Map<String, dynamic>> _items;
  @override
  Stream<List<Training>> watch() => _items
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Training.fromDoc).toList());
  @override
  Future<void> save(Training item) async {
    if (item.id == null) {
      await _items.add(item.toMap());
    } else {
      await _items.doc(item.id).update(item.toMap());
    }
  }

  @override
  Future<void> remove(String id) => _items.doc(id).delete();
}
