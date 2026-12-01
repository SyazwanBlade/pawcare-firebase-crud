import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/service_item.dart';

/// Firestore CRUD for services.
/// Data lives at users/{uid}/services/{serviceId}, so each user only sees
/// and edits their own records (enforced by firestore.rules).
class ServiceRepository {
  ServiceRepository._();
  static final instance = ServiceRepository._();

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    return _db.collection('users').doc(uid).collection('services');
  }

  // READ (live stream, newest first)
  Stream<List<ServiceItem>> watchAll() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(ServiceItem.fromDoc).toList());

  // CREATE
  Future<void> add(ServiceItem item) => _col.add({
        ...item.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  // UPDATE
  Future<void> update(ServiceItem item) => _col.doc(item.id).update({
        ...item.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  // DELETE
  Future<void> delete(String id) => _col.doc(id).delete();
}
