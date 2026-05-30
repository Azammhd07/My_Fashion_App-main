import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_fashion_app/models/product.dart';
import 'package:my_fashion_app/services/cart_provider.dart';
import 'package:my_fashion_app/models/cartt.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product product;
  String selectedSize = 'M';

  @override
  void initState() {
    super.initState();
    product = widget.product;
  }

  void _addToCart() {
    final cart = context.read<Cart>();
    cart.addItem(CartItem(
      productId: product.id.toString(),
      name: product.title,
      price: product.price.toDouble(),
      image: product.image,
    ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} added to cart'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 87, 7, 7),
        title: Text(
          product.title,
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height / 2,
            child: product.image.toLowerCase().startsWith('http')
                ? Image.network(
                    product.image,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    product.image,
                    fit: BoxFit.cover,
                  ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 2 - 70,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 87, 7, 7),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              product.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 255, 251, 0),
                                fontFamily: 'times new roman',
                              ),
                            ),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Rs ${product.price}',
                                  style: TextStyle(fontSize: 26, color: Colors.white),
                                ),
                                ColorDotsRow(
                                  colors: [Colors.blue, Colors.black, Colors.green],
                                  size: 24,
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Choose your size',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 255, 238, 0),
                              ),
                            ),
                            SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: ['S', 'M', 'L', 'XL'].map((size) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 10.0),
                                    child: ChoiceChip(
                                      label: Text(size),
                                      selected: selectedSize == size,
                                      onSelected: (_) {
                                        setState(() {
                                          selectedSize = size;
                                        });
                                      },
                                      selectedColor: Colors.black,
                                      backgroundColor: Colors.white,
                                      labelStyle: TextStyle(
                                        color: selectedSize == size
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            SizedBox(height: 20),
                            Text(
                              product.description,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _addToCart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text('Add to Cart'),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _addToCart();
                              Navigator.pushNamed(context, '/checkout');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text('Checkout'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ColorDotsRow extends StatelessWidget {
  final List<Color> colors;
  final double size;

  const ColorDotsRow({super.key, required this.colors, required this.size});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: colors.map((color) {
        return Container(
          margin: EdgeInsets.only(right: 10),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        );
      }).toList(),
    );
  }
}
