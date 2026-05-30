import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_fashion_app/models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Product>> getProducts() async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .orderBy('id')
          .withConverter<Product>(
            fromFirestore: (snapshot, _) =>
                Product.fromMap(snapshot.data() as Map<String, dynamic>),
            toFirestore: (product, _) => product.toMap(),
          )
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => doc.data()).toList();
      }
    } catch (_) {
      // ignore Firestore errors and fall back to local products
    }

    // fallback local data if Firestore is unavailable
    await Future.delayed(Duration(seconds: 1));

    return [
      Product(
          id: 1,
          price: 2499,
          title: 'Hawaiian Beige Set',
          image: 'assets/hh.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 2,
          price: 3399,
          title: 'Printed T-Shirt Short',
          image: 'assets/ddd.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 3,
          price: 2699,
          title: 'Pinkish Floral ',
          image: 'assets/bb.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 4,
          price: 2999,
          title: 'NYC Aero T-Shirt',
          image: 'assets/ccc.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 5,
          price: 2599,
          title: 'Elastic long sleeve Blue',
          image: 'assets/dd.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 6,
          price: 3199,
          title: 'Oversized Fit T-Shirts',
          image: 'assets/aaa.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 7,
          price: 2799,
          title: 'Zoo Keeper Printed',
          image: 'assets/ff.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 8,
          price: 2899,
          title: 'Polo Shirt In Pineapple',
          image: 'assets/eee.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 9,
          price: 3499,
          title: 'Blooming Floral Pink Dress',
          image: 'assets/aa.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 10,
          price: 2299,
          title: 'Polo Shirt In Black',
          image: 'assets/fff.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 11,
          price: 2399,
          title: 'Ribbed Round Neck Tank',
          image: 'assets/cc.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 12,
          price: 2499,
          title: 'Loose Fit Classic T-Shirt',
          image: 'assets/ggg.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 13,
          price: 3099,
          title: 'Love & Peace Beach Coverup',
          image: 'assets/ee.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
      Product(
          id: 14,
          price: 2599,
          title: 'Polo Shirt In Black',
          image: 'assets/hhh.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'male'),
      Product(
          id: 15,
          price: 2799,
          title: 'Oversized Olive Long Sleeved',
          image: 'assets/gg.png',
          description:
              'Graphic Printed Short Sleeve T-Shirt, Modeled in size S, The model measurements are Height: 178cm, Bust: 80cm, Waist:65cm, Hips: 95cm.',
          gender: 'female'),
    ];
  }
}
