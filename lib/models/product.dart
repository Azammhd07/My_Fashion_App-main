class Product {
  final int id;
  final int price;
  final String title;
  final String image;
  final String description;
  final String gender;

  Product({
    required this.id,
    required this.price,
    required this.title,
    required this.image,
    required this.description,
    required this.gender,
  });

  factory Product.fromMap(Map<String, dynamic> data) {
    int idValue;
    final rawId = data['id'];
    if (rawId is int) {
      idValue = rawId;
    } else if (rawId is String) {
      idValue = int.tryParse(rawId) ?? 0;
    } else {
      idValue = 0;
    }

    return Product(
      id: idValue,
      price: (data['price'] is int)
          ? data['price']
          : int.tryParse(data['price']?.toString() ?? '') ?? 0,
      title: data['title']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      gender: data['gender']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'price': price,
      'title': title,
      'image': image,
      'description': description,
      'gender': gender,
    };
  }
}
