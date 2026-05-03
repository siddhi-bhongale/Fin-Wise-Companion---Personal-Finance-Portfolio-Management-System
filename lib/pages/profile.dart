import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home.dart';
import 'login.dart';
import 'signup.dart';
import 'income.dart';
import 'expense.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? user;
  String userName = "Loading...";
  String userEmail = "Loading...";

  
  static const Color gradientStart = Color(0xFFD8BFF7); 
  static const Color gradientEnd = Color(0xFFB3D9FF); 
  static const Color cardColor = Color(0xFFFFFFFF); 
  static const Color accentColor = Color(0xFFB7C6FF);
  static const Color iconColor = Color.fromARGB(255, 44, 62, 167);

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      if (doc.exists) {
        setState(() {
          userName = doc['Name'] ?? "User";
          userEmail = doc['Email'] ?? "No Email";
        });
      } else {
        setState(() {
          userName = "User";
          userEmail = "No Email";
        });
      }
    } catch (e) {
      print("Error fetching profile data: $e");
      setState(() {
        userName = "User";
        userEmail = "No Email";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromARGB(255, 222, 211, 234), 
              Color.fromARGB(255, 185, 208, 231), 
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Color.fromARGB(255, 171, 181, 238)),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const Home()),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "My Profile",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

              
                const CircleAvatar(
                  radius: 55,
                  backgroundImage: AssetImage("images/user.png"),
                ),

                const SizedBox(height: 30),

              
                profileTile(icon: Icons.person, title: "Name", value: userName),

               
                profileTile(icon: Icons.email, title: "Email", value: userEmail),

                const SizedBox(height: 20),

             
                actionTile(
                  icon: Icons.receipt_long,
                  text: "Add Expense",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddExpensePage(),
                      ),
                    );
                  },
                ),

             
                actionTile(
                  icon: Icons.attach_money,
                  text: "Add Income",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddIncomePage(),
                      ),
                    );
                  },
                ),

               
                actionTile(
                  icon: Icons.logout,
                  text: "LogOut",
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const Login()),
                      (route) => false,
                    );
                  },
                ),

              
                actionTile(
                  icon: Icons.delete,
                  text: "Delete Account",
                  isDanger: true,
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const SignUp()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget profileTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(
        color: cardColor.withOpacity(0.85),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color.fromARGB(255, 66, 87, 205)),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget actionTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        decoration: BoxDecoration(
          color: isDanger
              ? Colors.red.shade100.withOpacity(0.7)
              : accentColor.withOpacity(0.7),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDanger
                  ? const Color.fromARGB(255, 197, 157, 155)
                  : const Color.fromARGB(255, 75, 95, 206),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDanger ? Colors.red : Colors.black,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
