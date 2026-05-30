import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_fashion_app/services/cart_provider.dart';
import 'package:my_fashion_app/services/order_service.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final OrderService _orderService = OrderService();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<Cart>();
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Your cart is empty'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await _orderService.placeOrder(
        items: cart.items,
        totalPrice: cart.totalPrice,
        fullName: _nameController.text.trim(),
        deliveryAddress: _addressController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        orderNotes: _notesController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        // Clear cart after successful order
        cart.clear();

        // Show success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: Color.fromARGB(255, 30, 30, 30),
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Color.fromARGB(255, 76, 175, 80), size: 32),
                SizedBox(width: 12),
                Text(
                  'Order Placed!',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
            content: Text(
              'Thank you! Your order has been placed successfully. You will receive a confirmation email shortly.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                },
                child: Text(
                  'Back to Home',
                  style: TextStyle(color: Color.fromARGB(255, 87, 7, 7)),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      // Show error dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Color.fromARGB(255, 30, 30, 30),
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.redAccent, size: 32),
              SizedBox(width: 12),
              Text(
                'Order Failed',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Text(
            'Error: ${e.toString()}',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Try Again',
                style: TextStyle(color: Color.fromARGB(255, 87, 7, 7)),
              ),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = screenWidth > 900 ? 900.0 : screenWidth * 0.95;
    final titleSize = screenWidth > 900 ? 24.0 : 20.0;
    final labelSize = screenWidth > 900 ? 16.0 : 14.0;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 87, 7, 7),
        title: Text('Checkout'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.white30),
                  SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/products-grid'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 87, 7, 7),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: Text('Continue Shopping'),
                  ),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary Section
                  Text(
                    'Order Summary',
                    style: TextStyle(
                      color: Colors.white,
                          fontSize: titleSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 30, 30, 30),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      children: [
                        ...cart.items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        'Qty: ${item.quantity} × Rs ${item.price.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 16),
                                Text(
                                  'Rs ${item.subtotal.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 255, 255, 0),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        Divider(color: Colors.white24, height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              'Rs ${cart.totalPrice.toStringAsFixed(2)}',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Delivery',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              'Free',
                              style: TextStyle(
                                color: Color.fromARGB(255, 76, 175, 80),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize - 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Rs ${cart.totalPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Color.fromARGB(255, 255, 255, 0),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                  // Delivery Details Section
                  Text(
                    'Delivery Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: titleSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          icon: Icons.person,
                          fontSize: labelSize,
                        ),
                        SizedBox(height: 14),
                        _buildTextField(
                          controller: _addressController,
                          label: 'Delivery Address',
                          hint: 'Enter your delivery address',
                          icon: Icons.location_on,
                          maxLines: 2,
                          fontSize: labelSize,
                        ),
                        SizedBox(height: 14),
                        _buildTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          hint: 'Enter your contact number',
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          fontSize: labelSize,
                        ),
                        SizedBox(height: 14),
                        _buildTextField(
                          controller: _notesController,
                          label: 'Order Notes (Optional)',
                          hint: 'Any special instructions...',
                          icon: Icons.note,
                          maxLines: 3,
                          isRequired: false,
                          fontSize: labelSize,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  // Place Order Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 87, 7, 7),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Color.fromARGB(255, 87, 7, 7).withOpacity(0.5),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Place Order',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ), // Column
            ), // SingleChildScrollView
          ), // ConstrainedBox
        ), // Center (else)
      ); // Scaffold
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool isRequired = true,
    double fontSize = 14.0,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: Colors.white, fontSize: fontSize),
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return 'Please enter $label.';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white70),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white30),
        filled: true,
        fillColor: Color.fromARGB(255, 20, 20, 20),
        prefixIcon: Icon(icon, color: Color.fromARGB(255, 87, 7, 7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Color.fromARGB(255, 87, 7, 7), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
