import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kissan_connect_expert/auth/screens/login_screen.dart';
import 'package:kissan_connect_expert/screens/expert_inbox_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return const ExpertLoginScreen();
        }
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, docSnap) {
            if (docSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (docSnap.hasError) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => FirebaseAuth.instance.signOut(),
              );
              return ExpertLoginScreen(
                initialError: 'Firestore error: ${docSnap.error}',
              );
            }

            final data = docSnap.data?.data() as Map<String, dynamic>?;
            final role = data?['role']?.toString().trim().toLowerCase();

            if (role != 'expert') {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => FirebaseAuth.instance.signOut(),
              );
              return ExpertLoginScreen(
                initialError:
                    'Role is "${role ?? 'missing'}" for UID: ${user.uid}. Set role = "expert" in Firestore.',
              );
            }

            return const ExpertInboxScreen();
          },
        );
      },
    );
  }
}
