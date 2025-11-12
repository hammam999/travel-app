import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> getCurrentUserData() async {
    final user = currentUser;
    if (user == null) return null;

    final doc = await _firestore
        .collection(FirebaseCollections.users)
        .doc(user.uid)
        .get();

    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;
      final userData = UserModel(
        id: user.uid,
        email: email,
        name: name,
        phone: phone,
        role: AppConstants.userRole,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .set(userData.toMap());

      return userData;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;
      final doc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .get();

      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> updateUserData(Map<String, dynamic> data) async {
    final user = currentUser;
    if (user == null) throw 'المستخدم غير مسجل الدخول';

    await _firestore
        .collection(FirebaseCollections.users)
        .doc(user.uid)
        .update(data);
  }

  Future<void> updateFcmToken(String token) async {
    final user = currentUser;
    if (user == null) return;

    await _firestore
        .collection(FirebaseCollections.users)
        .doc(user.uid)
        .update({'fcmToken': token});
  }

  String _handleAuthException(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'البريد الإلكتروني غير مسجل';
        case 'wrong-password':
          return 'كلمة المرور غير صحيحة';
        case 'email-already-in-use':
          return 'البريد الإلكتروني مستخدم بالفعل';
        case 'weak-password':
          return 'كلمة المرور ضعيفة';
        case 'invalid-email':
          return 'البريد الإلكتروني غير صالح';
        case 'user-disabled':
          return 'الحساب معطل';
        case 'too-many-requests':
          return 'محاولات كثيرة، حاول لاحقاً';
        default:
          return 'حدث خطأ: ${e.message}';
      }
    }
    return 'حدث خطأ غير متوقع';
  }
}
