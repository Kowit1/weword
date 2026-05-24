import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/word_model.dart';

/// Remote data source for vocabulary CRUD via Firestore.
///
/// Schema: users/{uid}/words/{wordId}
/// Meanings are stored as an embedded array inside each word document.
class VocabRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  VocabRemoteDataSource(this._firestore, this._auth);

  /// Reference to the current user's words collection.
  CollectionReference<Map<String, dynamic>> get _wordsRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const ServerException('User not authenticated');
    return _firestore.collection('users').doc(uid).collection('words');
  }

  /// Save a word document.
  Future<void> saveWord(WordModel wordModel) async {
    try {
      await _wordsRef.doc(wordModel.modelId).set(wordModel.toMap());
    } catch (e) {
      throw ServerException('Failed to save word: $e');
    }
  }

  /// Get all words for the current user.
  Future<List<WordModel>> getWords() async {
    try {
      final snapshot =
          await _wordsRef.orderBy('createdAt', descending: true).get();
      return snapshot.docs
          .map((doc) => WordModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch words: $e');
    }
  }

  /// Delete a word by ID.
  Future<void> deleteWord(String wordId) async {
    try {
      await _wordsRef.doc(wordId).delete();
    } catch (e) {
      throw ServerException('Failed to delete word: $e');
    }
  }
}
