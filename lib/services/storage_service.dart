import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage? _storage;
  StorageService({FirebaseStorage? storage}) : _storage = storage;

  bool get isConfigured => Firebase.apps.isNotEmpty;

  Future<String> uploadWasteImage(
    Uint8List bytes,
    String fileName, {
    required String contentType,
  }) async {
    if (!isConfigured) throw StateError('Firebase Storage is not configured.');
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in before uploading an image.');
    if (!const {
      'image/jpeg',
      'image/png',
      'image/webp',
    }.contains(contentType)) {
      throw ArgumentError('Only JPEG, PNG and WebP images are accepted.');
    }
    if (bytes.lengthInBytes > 10 * 1024 * 1024) {
      throw ArgumentError('Image must be smaller than 10 MB.');
    }
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ref = (_storage ?? FirebaseStorage.instance).ref(
      'waste_images/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_$safeName',
    );
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }
}
