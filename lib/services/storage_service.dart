import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  Future<String> uploadImage(File file, String folder) async {
    try {
      final fileName = '${_uuid.v4()}.${file.path.split('.').last}';
      final ref = _storage.ref().child('$folder/$fileName');
      
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'فشل رفع الصورة: $e';
    }
  }

  Future<List<String>> uploadMultipleImages(
    List<File> files,
    String folder,
  ) async {
    final urls = <String>[];
    
    for (final file in files) {
      final url = await uploadImage(file, folder);
      urls.add(url);
    }
    
    return urls;
  }

  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw 'فشل حذف الصورة: $e';
    }
  }

  Future<void> deleteMultipleImages(List<String> imageUrls) async {
    for (final url in imageUrls) {
      await deleteImage(url);
    }
  }

  Future<String> uploadPaymentProof(File file, String orderId) async {
    return uploadImage(file, 'payment_proofs/$orderId');
  }
}
