import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:demoapp/pages/home.dart';
import 'package:demoapp/services/database.dart';
import 'package:demoapp/services/shared_pref.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String password;
  final String name;

  const OtpScreen({
    super.key,
    required this.email,
    required this.password,
    required this.name,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  bool isVerifying = false;
  bool isResending = false;

  Future<void> checkEmailVerified() async {
    setState(() {
      isVerifying = true;
    });

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User not found."),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        isVerifying = false;
      });
      return;
    }


    await user.reload();
    user = FirebaseAuth.instance.currentUser;

 
    if (!mounted) return;

    if (user != null && user.emailVerified) {
      final currentUser = user;

      String uid = currentUser.uid;

      Map<String, dynamic> userInfoMap = {
        "Name": widget.name,
        "Email": widget.email,
        "CreatedAt": FieldValue.serverTimestamp(),
      };

      await DatabaseMethods().addUserInfo(userInfoMap, uid);

      await SharedpreferenceHelper().saveUserId(uid);
      await SharedpreferenceHelper().saveUserName(widget.name);
      await SharedpreferenceHelper().saveUserEmail(widget.email);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Email not verified yet. Please check your inbox and click the verification link.",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) {
      setState(() {
        isVerifying = false;
      });
    }
  }


  Future<void> resendVerificationEmail() async {
    setState(() {
      isResending = true;
    });

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User not found."),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        isResending = false;
      });
      return;
    }

    try {
      await user.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Verification email resent. Check your inbox."),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to resend email: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) {
      setState(() {
        isResending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Email")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "A verification email has been sent to your email address.\nPlease check your inbox and click the verification link to continue.",
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: isVerifying ? null : checkEmailVerified,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: isVerifying
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("I Have Verified My Email"),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: isResending ? null : resendVerificationEmail,
              child: isResending
                  ? const CircularProgressIndicator()
                  : const Text("Resend Verification Email"),
            ),
          ],
        ),
      ),
    );
  }
}