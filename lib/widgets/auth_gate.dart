import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_fashion_app/screens/auth/login.dart';
import 'package:my_fashion_app/screens/product_list_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          debugPrint('AuthGate error: ${snapshot.error}');
          return Scaffold(
            body: Center(
              child: Text(
                'Unable to determine authentication state. Please restart the app.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          debugPrint('AuthGate: user=${snapshot.data?.uid} logged in');
          return const ProductListScreen();
        }

        debugPrint('AuthGate: no user, showing LoginPage');
        return const LoginPage();
      },
    );
  }
}
