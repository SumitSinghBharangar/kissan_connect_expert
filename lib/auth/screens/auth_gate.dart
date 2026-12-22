import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kissan_connect_expert/auth/screens/login_screen.dart';
import 'package:kissan_connect_expert/screens/expert_inbox_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate();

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
            final role =
                (docSnap.data?.data() as Map<String, dynamic>?)?['role'];
            if (role != 'expert') {
              FirebaseAuth.instance.signOut();
              return const ExpertLoginScreen(
                initialError:
                    'Access denied. Only expert accounts can sign in.',
              );
            }
            return const ExpertInboxScreen();
          },
        );
      },
    );
  }
}
