import 'package:flutter/material.dart';
import 'insights.dart';
import 'profile.dart';
import 'investments.dart';
import '../services/support_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String userName = "Loading...";
  User? user;

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

 
  Future<void> _fetchUserName() async {
    user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      if (doc.exists) {
        setState(() {
          userName = doc['Name'] ?? "User";
        });
      } else {
        setState(() {
          userName = "User";
        });
      }
    } catch (e) {
      print("Error fetching user name: $e");
      setState(() {
        userName = "User";
      });
    }
  }

  
  double _calculateTotal(QuerySnapshot snapshot) {
    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc['amount'] as num).toDouble();
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final uid = user?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text("Not logged in")));
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromARGB(255, 225, 210, 244),
              Color.fromARGB(255, 198, 216, 234),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Welcome !",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            userName, 
                            style: AppWidget.headlineTextStyle(20),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ProfilePage()),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(35),
                          child: Image.asset(
                            "images/user1.jpg",
                            height: 70,
                            width: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                  Text(
                    "Track, Save, Invest👇",
                    style: AppWidget.headlineTextStyle(22),
                  ),

                  const SizedBox(height: 2),

                  
                  Container(
                    margin: const EdgeInsets.only(top: 18),
                    padding: const EdgeInsets.fromLTRB(50, 18, 16, 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F4FF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        width: 1.4,
                        color: const Color(0xFFB6B9F2),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F7C83FF),
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      height: 165,
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            .collection('expenses')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          Map<String, double> data = {};
                          for (var doc in snapshot.data!.docs) {
                            data[doc['category']] =
                                (data[doc['category']] ?? 0) +
                                    (doc['amount'] as num).toDouble();
                          }

                          if (data.isEmpty) {
                            return const Center(
                                child: Text("No expenses added"));
                          }

                          final List<Color> colors = [
                            Color(0xFF8C9EFF),
                            Color(0xFFB39DDB),
                            Color(0xFF7E8CE0),
                            Color(0xFF9FA8DA),
                            Color(0xFF7986CB),
                          ];

                          int i = 0;

                          return Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: PieChart(
                                    PieChartData(
                                      startDegreeOffset: -90,
                                      centerSpaceRadius: 36,
                                      sectionsSpace: 4,
                                      sections: data.entries.map((e) {
                                        final color =
                                            colors[i++ % colors.length];
                                        return PieChartSectionData(
                                          value: e.value,
                                          color: color,
                                          radius: 44,
                                          title: "",
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 50),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: data.entries
                                      .toList()
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                    final color =
                                        colors[entry.key % colors.length];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 7),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 11,
                                            height: 11,
                                            decoration: BoxDecoration(
                                              color: color,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            entry.value.key,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF2D2D2D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .collection('income')
                        .snapshots(),
                    builder: (context, incomeSnap) {
                      return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            .collection('expenses')
                            .snapshots(),
                        builder: (context, expenseSnap) {
                          double income = incomeSnap.hasData
                              ? _calculateTotal(incomeSnap.data!)
                              : 0;

                          double expense = expenseSnap.hasData
                              ? _calculateTotal(expenseSnap.data!)
                              : 0;

                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _box("Income", income,
                                        const Color.fromARGB(255, 200, 195, 245)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _box("Expenses", expense,
                                        const Color.fromARGB(255, 180, 190, 230)),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                            
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: income > expense
                                      ? const Color.fromARGB(255, 169, 136, 242)
                                          .withOpacity(0.2)
                                      : income < expense
                                          ? Colors.red.withOpacity(0.2)
                                          : Colors.orange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: const Color(0xFFB6B9F2),
                                    width: 0.3,
                                  ),
                                ),
                                child: Text(
                                  income > expense
                                      ? "Excellent! You're saving money 💰 \n Keep going!"
                                      : income < expense
                                          ? "Warning ⚠ Expenses are higher than income."
                                          : "You broke even 🙂 Try to save next month.",
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 15, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const InsightsPage()),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF8C9EFF),
                            Color.fromARGB(255, 133, 171, 210),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "View Insights📊",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const InvestmentPage()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [
                          Color.fromARGB(255, 124, 118, 227),
                          Color.fromARGB(255, 135, 178, 222),
                        ]),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Text(
                          "Seek Investment Options📈",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  
  Widget _box(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Text(title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(
            "₹${amount.toInt()}",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
