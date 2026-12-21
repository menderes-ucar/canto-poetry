import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/poem.dart';
import '../models/poem_model.dart';

class PoemRemoteDataSource {
  PoemRemoteDataSource(this._db, this._auth, this._storage);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _poems => _db.collection('poems');

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure(FailureCode.permission);
    return uid;
  }

  Future<PoemPage> getPoems(PoemFilter f, {Object? cursor}) async {
    Query<Map<String, dynamic>> q = _poems;
    if (f.language != null) q = q.where('language', isEqualTo: f.language);
    if (f.topic != null) q = q.where('topic', isEqualTo: f.topic);

    final top = f.sort == PoemSort.top;
    q = q.orderBy(top ? 'likesCount' : 'createdAt', descending: true);
    if (!top && cursor is DocumentSnapshot) q = q.startAfterDocument(cursor);
    final limit = top ? AppConfig.topLimit : AppConfig.pageSize;

    final snap = await q.limit(limit).get();
    return PoemPage(
      items: snap.docs.map(PoemModel.fromDoc).toList(),
      cursor: snap.docs.isEmpty ? null : snap.docs.last,
      // "İlk 25" tek sayfadır; sayfalama yok.
      hasMore: !top && snap.docs.length == limit,
    );
  }

  Future<PoemPage> getUserPoems(String uid, {Object? cursor}) async {
    Query<Map<String, dynamic>> q = _poems
        .where('authorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true);
    if (cursor is DocumentSnapshot) q = q.startAfterDocument(cursor);
    final snap = await q.limit(AppConfig.pageSize).get();
    return PoemPage(
      items: snap.docs.map(PoemModel.fromDoc).toList(),
      cursor: snap.docs.isEmpty ? null : snap.docs.last,
      hasMore: snap.docs.length == AppConfig.pageSize,
    );
  }

  Future<PoemModel> getPoem(String id) async {
    final doc = await _poems.doc(id).get();
    if (!doc.exists) throw const Failure(FailureCode.notFound);
    return PoemModel.fromDoc(doc);
  }

  Future<PoemModel> createPoem(NewPoem draft) async {
    final ref = _poems.doc();
    final uploaded = <Reference>[];
    try {
      final urls = <String>[];
      final paths = draft.imagePaths.take(AppConfig.poemImagesMax).toList();
      for (var i = 0; i < paths.length; i++) {
        final png = paths[i].toLowerCase().endsWith('.png');
        final file = _storage
            .ref('poems/$_uid/${ref.id}/$i.${png ? 'png' : 'jpg'}');
        await file.putFile(
          File(paths[i]),
          SettableMetadata(contentType: png ? 'image/png' : 'image/jpeg'),
        );
        uploaded.add(file);
        urls.add(await file.getDownloadURL());
      }
      await ref.set(PoemModel.toCreateMap(draft, images: urls));
    } catch (_) {
      // Yarım kalan yüklemeleri temizle.
      for (final file in uploaded) {
        try {
          await file.delete();
        } catch (_) {}
      }
      rethrow;
    }
    return PoemModel.fromDoc(await ref.get());
  }

  Future<void> deletePoem(String id) => _poems.doc(id).delete();

  Future<int> getMyReaction(String poemId) async {
    final doc = await _poems.doc(poemId).collection('reactions').doc(_uid).get();
    return (doc.data()?['value'] as num?)?.toInt() ?? 0;
  }

  Future<void> setReaction(String poemId, int value) async {
    final ref = _poems.doc(poemId).collection('reactions').doc(_uid);
    if (value == 0) {
      await ref.delete();
    } else {
      await ref.set({
        'value': value,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
