import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:baiktra_app/data/services/firestore_service.dart';
import 'package:baiktra_app/firebase/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const _SeedApp());
}

class _SeedApp extends StatefulWidget {
  const _SeedApp();

  @override
  State<_SeedApp> createState() => _SeedAppState();
}

class _SeedAppState extends State<_SeedApp> {
  String _status = 'Đang seed dữ liệu...';

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    try {
      final now = DateTime.now();

      final products = <String, Map<String, dynamic>>{
        'seed_electronics_1': {
          'name': 'Tai nghe Bluetooth',
          'description': 'Tai nghe không dây, pin 20h, chống ồn cơ bản.',
          'price': 399000,
          'category': 'Electronics',
          'brand': 'SoundMax',
          'stock': 50,
          'imageUrl': 'https://picsum.photos/seed/headphone/600/400',
          'rating': 4.4,
          'isAvailable': true,
        },
        'seed_electronics_2': {
          'name': 'Sạc nhanh 20W',
          'description': 'Củ sạc nhanh 20W, cổng USB-C.',
          'price': 199000,
          'category': 'Electronics',
          'brand': 'FastCharge',
          'stock': 80,
          'imageUrl': 'https://picsum.photos/seed/charger/600/400',
          'rating': 4.2,
          'isAvailable': true,
        },
        'seed_clothing_1': {
          'name': 'Áo thun basic',
          'description': 'Cotton 100%, form rộng, dễ phối đồ.',
          'price': 149000,
          'category': 'Clothing',
          'brand': 'StreetWear',
          'stock': 120,
          'imageUrl': 'https://picsum.photos/seed/tshirt/600/400',
          'rating': 4.1,
          'isAvailable': true,
        },
        'seed_clothing_2': {
          'name': 'Quần jeans slimfit',
          'description': 'Jeans co giãn, màu xanh đậm.',
          'price': 399000,
          'category': 'Clothing',
          'brand': 'DenimPro',
          'stock': 60,
          'imageUrl': 'https://picsum.photos/seed/jeans/600/400',
          'rating': 4.3,
          'isAvailable': true,
        },
        'seed_food_1': {
          'name': 'Cà phê rang xay 250g',
          'description': 'Hương vị đậm, phù hợp pha phin/máy.',
          'price': 99000,
          'category': 'Food',
          'brand': 'CoffeeHouse',
          'stock': 200,
          'imageUrl': 'https://picsum.photos/seed/coffee/600/400',
          'rating': 4.5,
          'isAvailable': true,
        },
        'seed_food_2': {
          'name': 'Bánh quy bơ',
          'description': 'Bánh quy bơ thơm, hộp 300g.',
          'price': 79000,
          'category': 'Food',
          'brand': 'ButterBite',
          'stock': 150,
          'imageUrl': 'https://picsum.photos/seed/cookie/600/400',
          'rating': 4.0,
          'isAvailable': true,
        },
        'seed_books_1': {
          'name': 'Sách lập trình Dart',
          'description': 'Nhập môn Dart/Flutter từ cơ bản đến nâng cao.',
          'price': 189000,
          'category': 'Books',
          'brand': 'TechBooks',
          'stock': 40,
          'imageUrl': 'https://picsum.photos/seed/bookdart/600/400',
          'rating': 4.6,
          'isAvailable': true,
        },
        'seed_books_2': {
          'name': 'Sách kỹ năng mềm',
          'description': 'Kỹ năng giao tiếp và làm việc nhóm hiệu quả.',
          'price': 129000,
          'category': 'Books',
          'brand': 'LifeSkill',
          'stock': 70,
          'imageUrl': 'https://picsum.photos/seed/bookskill/600/400',
          'rating': 4.2,
          'isAvailable': true,
        },
        'seed_toys_1': {
          'name': 'Lego mini set',
          'description': 'Bộ lắp ráp mini, 300 chi tiết.',
          'price': 259000,
          'category': 'Toys',
          'brand': 'BuildFun',
          'stock': 35,
          'imageUrl': 'https://picsum.photos/seed/lego/600/400',
          'rating': 4.7,
          'isAvailable': true,
        },
        'seed_toys_2': {
          'name': 'Gấu bông 40cm',
          'description': 'Gấu bông mềm, quà tặng phù hợp mọi lứa tuổi.',
          'price': 179000,
          'category': 'Toys',
          'brand': 'CuteBear',
          'stock': 90,
          'imageUrl': 'https://picsum.photos/seed/teddy/600/400',
          'rating': 4.4,
          'isAvailable': true,
        },
      };

      final batch = FirestoreService.db.batch();
      for (final entry in products.entries) {
        final docId = entry.key;
        final data = entry.value;
        final ref = FirestoreService.products().doc(docId);
        batch.set(
          ref,
          {
            ...data,
            'createdAt': Timestamp.fromDate(now),
          },
          SetOptions(merge: true),
        );
      }
      await batch.commit();

      setState(() {
        _status = 'Seed xong: ${products.length} sản phẩm. Bạn có thể đóng tab này và quay lại app chính.';
      });
    } catch (e) {
      setState(() {
        _status = 'Seed lỗi: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Seed Products')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _status,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
