import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_fashion_app/widgets/quick_access_panel.dart';
import 'package:my_fashion_app/services/auth_service.dart';

class ProfileFirestorePage extends StatefulWidget {
  const ProfileFirestorePage({super.key});

  @override
  State<ProfileFirestorePage> createState() => _ProfileFirestorePageState();
}

class _ProfileFirestorePageState extends State<ProfileFirestorePage> {
  final AuthService _authService = AuthService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late Future<DocumentSnapshot<Map<String, dynamic>>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _loadProfile() async {
    final uid = _auth.currentUser?.uid ?? _authService.currentUser?.uid;
    if (uid == null) {
      throw FirebaseAuthException(code: 'not-authenticated', message: 'User not authenticated');
    }

    debugPrint('ProfileFirestorePage._loadProfile: fetching users/$uid');
    try {
      return await _firestore
          .collection('users')
          .doc(uid)
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw FirebaseException(
                plugin: 'cloud_firestore',
                code: 'timeout',
                message: 'Profile fetch timed out',
              );
            },
          );
    } on FirebaseException catch (e) {
      debugPrint('ProfileFirestorePage._loadProfile FirebaseException: ${e.code} ${e.message}');
      rethrow;
    } catch (e, st) {
      debugPrint('ProfileFirestorePage._loadProfile error: $e');
      debugPrint(st.toString());
      rethrow;
    }
  }

  void _reloadProfile() {
    setState(() {
      _profileFuture = _loadProfile();
    });
  }

  Future<void> _signOutAndGoHome() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _signOutAndGoHome,
          ),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final errorMessage = snapshot.error is FirebaseException
                ? (snapshot.error as FirebaseException).message ?? 'Unable to load profile.'
                : snapshot.error.toString();

            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                    SizedBox(height: 16),
                    Text(
                      'Unable to connect to your profile.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    SizedBox(height: 12),
                    Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _reloadProfile,
                      style: ElevatedButton.styleFrom(backgroundColor: Color.fromARGB(255, 87, 7, 7)),
                      child: Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_outline, size: 64, color: Colors.white30),
                    SizedBox(height: 16),
                    Text(
                      'Profile data not found.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Your account exists, but we could not load profile details. Please sign out and sign in again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _signOutAndGoHome,
                      style: ElevatedButton.styleFrom(backgroundColor: Color.fromARGB(255, 87, 7, 7)),
                      child: Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!.data() ?? <String, dynamic>{};
          final name = data['name'] ?? 'Guest';
          final email = data['email'] ?? 'Unknown email';

          final width = MediaQuery.of(context).size.width;
          final contentWidth = width > 700 ? 700.0 : width * 0.95;
          final titleSize = width > 700 ? 28.0 : 22.0;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    Text(
                      'Account Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 20, 20, 20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundImage: AssetImage('assets/profile.jpeg'),
                          backgroundColor: Colors.white12,
                        ),
                        title: Text(name, style: TextStyle(color: Colors.white, fontSize: 18)),
                        subtitle: Text(email, style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _signOutAndGoHome,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 87, 7, 7),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text('Log Out', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: QuickAccessPanel(currentIndex: 3),
    );
  }
}
