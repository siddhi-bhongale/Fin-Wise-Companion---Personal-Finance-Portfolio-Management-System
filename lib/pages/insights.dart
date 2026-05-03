import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
  }

  double _calculateTotal(QuerySnapshot snapshot) {
    double total = 0;
    for (var doc in snapshot.docs) {
      total += (doc['amount'] as num).toDouble();
    }
    return total;
  }

  Stream<QuerySnapshot> _getExpensesStream(String period) {
  final uid = user?.uid;
  if (uid == null) return const Stream.empty();

  DateTime now = DateTime.now();
  DateTime start;
  DateTime end;

  switch (period) {
    case "Weekly":
      DateTime monday = now.subtract(Duration(days: now.weekday - 1));
      start = DateTime(monday.year, monday.month, monday.day);

      DateTime sunday = start.add(const Duration(days: 6));
      end = DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59);
      break;

    case "Monthly":
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
      break;

    case "Yearly":
      start = DateTime(now.year, 1, 1);
      end = DateTime(now.year, 12, 31, 23, 59, 59);
      break;

    default:
      start = DateTime(2000);
      end = now;
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('expenses')
      .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end)) 
      .snapshots();
}

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Insights"),
          backgroundColor: const Color(0xFF8C9EFF),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Weekly"),
              Tab(text: "Monthly"),
              Tab(text: "Yearly"),
            ],
          ),
        ),
        body: TabBarView(
          children: ["Weekly", "Monthly", "Yearly"].map((period) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: StreamBuilder<QuerySnapshot>(
                stream: _getExpensesStream(period),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.data!.docs.isEmpty) {
                    return Center(
                        child: Text("No $period expenses added yet."));
                  }

                  
                  Map<String, double> data = {};
                  for (var doc in snapshot.data!.docs) {
                    final category = doc['category'] ?? "Others";
                    data[category] =
                        (data[category] ?? 0) + (doc['amount'] as num).toDouble();
                  }

                  final categories = data.keys.toList();
                  final amounts = data.values.toList();

                  return Column(
                    children: [
                      SizedBox(
                        height: 300,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: (amounts.isNotEmpty
                                    ? amounts.reduce((a, b) => a > b ? a : b)
                                    : 100) *
                                1.2,
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 100,
                                  reservedSize: 40,
                                  getTitlesWidget: (value, meta) {
                                    return Text("₹${value.toInt()}",
                                        style: const TextStyle(fontSize: 10));
                                  },
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    int index = value.toInt();
                                    if (index < categories.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6.0),
                                        child: Text(
                                          categories[index],
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      );
                                    } else {
                                      return const SizedBox();
                                    }
                                  },
                                ),
                              ),
                            ),
                            gridData: FlGridData(show: true),
                            borderData: FlBorderData(
                              show: false,
                            ),
                            barGroups: List.generate(categories.length, (index) {
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: amounts[index],
                                    color: const Color(0xFF8C9EFF),
                                    width: 20,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                     
                      Text(
                        "Total ${period.toLowerCase()} expense: ₹${_calculateTotal(snapshot.data!).toInt()}",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                    
                      Expanded(
                        child: ListView(
                          children: data.entries
                              .map((entry) => Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                              color: const Color(0xFF8C9EFF),
                                              borderRadius:
                                                  BorderRadius.circular(7)),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          "${entry.key}: ₹${entry.value.toInt()}",
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
