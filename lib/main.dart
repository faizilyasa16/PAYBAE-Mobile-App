import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart'; 
import 'screens/dashboard_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/verification_screen.dart';
import 'screens/auth/setup_pin_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paybae Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E48C9)),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        useMaterial3: true,
      ),
      home: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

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
        
        if (snapshot.hasData) {
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(snapshot.data!.uid).get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final data = userSnapshot.data!.data() as Map<String, dynamic>?;
                // Cek apakah field wajib sudah ada
                if (data != null && 
                    data['name'] != null && data['name'].toString().trim().isNotEmpty &&
                    data['phone'] != null && data['phone'].toString().trim().isNotEmpty &&
                    data['dob'] != null && data['dob'].toString().trim().isNotEmpty &&
                    data['address'] != null && data['address'].toString().trim().isNotEmpty &&
                    data['gender'] != null) {
                  
                  // Cek apakah PIN sudah diset
                  if (data['pin'] == null || data['pin'].toString().trim().isEmpty) {
                    return const SetupPinScreen();
                  }
                  
                  return const DashboardScreen();
                }
              }
              
              // Jika data belum lengkap atau document belum ada, arahkan ke halaman Lengkapi Profil
              return const VerificationScreen();
            },
          );
        }
        
        return const LoginScreen();
      },
    );
  }
}
