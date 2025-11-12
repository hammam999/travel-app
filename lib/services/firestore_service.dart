import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/banner_model.dart';
import '../models/order_model.dart';
import '../core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ProductModel>> getProducts({String? categoryId, bool? isFeatured}) {
    Query query = _firestore
        .collection(FirebaseCollections.products)
        .where('isActive', isEqualTo: true);

    if (categoryId != null) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    if (isFeatured != null) {
      query = query.where('isFeatured', isEqualTo: isFeatured);
    }

    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .toList());
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _firestore
        .collection(FirebaseCollections.products)
        .doc(id)
        .get();

    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc);
  }

  Stream<List<CategoryModel>> getCategories() {
    return _firestore
        .collection(FirebaseCollections.categories)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CategoryModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<BannerModel>> getActiveBanners() {
    return _firestore
        .collection(FirebaseCollections.banners)
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BannerModel.fromFirestore(doc))
            .where((banner) => banner.isValidNow())
            .toList());
  }

  Future<String> createOrder(OrderModel order) async {
    final docRef = await _firestore
        .collection(FirebaseCollections.orders)
        .add(order.toMap());
    return docRef.id;
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection(FirebaseCollections.orders)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<OrderModel>> getAllOrders() {
    return _firestore
        .collection(FirebaseCollections.orders)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
    String? adminNotes,
    String? rejectionReason,
  }) async {
    await _firestore
        .collection(FirebaseCollections.orders)
        .doc(orderId)
        .update({
      'status': status,
      'updatedAt': Timestamp.now(),
      if (adminNotes != null) 'adminNotes': adminNotes,
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
    });
  }

  Future<String> addProduct(ProductModel product) async {
    final docRef = await _firestore
        .collection(FirebaseCollections.products)
        .add(product.toMap());
    return docRef.id;
  }

  Future<void> updateProduct(String id, ProductModel product) async {
    await _firestore
        .collection(FirebaseCollections.products)
        .doc(id)
        .update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _firestore
        .collection(FirebaseCollections.products)
        .doc(id)
        .delete();
  }

  Future<String> addCategory(CategoryModel category) async {
    final docRef = await _firestore
        .collection(FirebaseCollections.categories)
        .add(category.toMap());
    return docRef.id;
  }

  Future<void> updateCategory(String id, CategoryModel category) async {
    await _firestore
        .collection(FirebaseCollections.categories)
        .doc(id)
        .update(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _firestore
        .collection(FirebaseCollections.categories)
        .doc(id)
        .delete();
  }

  Future<String> addBanner(BannerModel banner) async {
    final docRef = await _firestore
        .collection(FirebaseCollections.banners)
        .add(banner.toMap());
    return docRef.id;
  }

  Future<void> updateBanner(String id, BannerModel banner) async {
    await _firestore
        .collection(FirebaseCollections.banners)
        .doc(id)
        .update(banner.toMap());
  }

  Future<void> deleteBanner(String id) async {
    await _firestore
        .collection(FirebaseCollections.banners)
        .doc(id)
        .delete();
  }

  Stream<List<BannerModel>> getAllBanners() {
    return _firestore
        .collection(FirebaseCollections.banners)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BannerModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<ProductModel>> getAllProductsForAdmin() {
    return _firestore
        .collection(FirebaseCollections.products)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromFirestore(doc))
            .toList());
  }

  Stream<List<CategoryModel>> getAllCategoriesForAdmin() {
    return _firestore
        .collection(FirebaseCollections.categories)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CategoryModel.fromFirestore(doc))
            .toList());
  }
}
