import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:demoapp/pages/otp_screen.dart';
import 'package:demoapp/pages/signup.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  Future<void> checkEmailVerified() async {
  User? user = FirebaseAuth.instance.currentUser;


  await user?.reload();
  user = FirebaseAuth.instance.currentUser;

  if (!mounted) return;
if (user != null && user.emailVerified) {
  final currentUser = user; 

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => OtpScreen(
        email: currentUser.email ?? "",
        password: "",
        name: currentUser.displayName ?? "",
      ),
    ),
  );
} else {
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Please verify your email first")),
  );
}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Your Email")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "A verification link has been sent to your email.\nPlease verify to continue.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: checkEmailVerified, 
              child: const Text("I've Verified My Email"),
            ),
          ],
        ),
      ),
    );
  }
}