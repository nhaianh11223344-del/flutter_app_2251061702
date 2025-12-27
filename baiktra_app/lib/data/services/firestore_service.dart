import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();

  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> customers() => db.collection('customers');
  static CollectionReference<Map<String, dynamic>> products() => db.collection('products');
  static CollectionReference<Map<String, dynamic>> orders() => db.collection('orders');
}
