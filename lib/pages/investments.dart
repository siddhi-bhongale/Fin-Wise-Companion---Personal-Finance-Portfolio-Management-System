import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class InvestmentPage extends StatelessWidget {
  const InvestmentPage({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE9D5FF), 
              Color.fromARGB(255, 149, 145, 219), 
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                title: const Text(
                  "Investment Opportunities",
                  style: TextStyle(color: Colors.black),
                ),
                iconTheme: const IconThemeData(color: Colors.black),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      InvestmentCard(
                        title: "Crypto Investments",
                        subtitle: "Bitcoin, Ethereum & more",
                        icon: Icons.currency_bitcoin,
                        onTap: () =>
                            _launchURL("https://coinmarketcap.com/"),
                      ),
                      InvestmentCard(
                        title: "Stock Market",
                        subtitle: "Trade in top company stocks",
                        icon: Icons.show_chart,
                        onTap: () => _launchURL("https://scanx.trade/"),
                      ),
                      InvestmentCard(
                        title: "Real Estate",
                        subtitle: "Properties & rentals",
                        icon: Icons.home,
                        onTap: () =>
                            _launchURL("https://www.investopedia.com/"),
                      ),
                      InvestmentCard(
                        title: "Mutual Funds",
                        subtitle: "Professionally managed investments",
                        icon: Icons.pie_chart,
                        onTap: () => _launchURL("https://groww.in/"),
                      ),
                      const SizedBox(height: 20),
                      HotDealCard(
                        onTap: () =>
                            _launchURL("https://www.tataaia.com/"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InvestmentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const InvestmentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFFB388FF),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          GradientActionButton(
            text: "Invest Now",
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class HotDealCard extends StatelessWidget {
  final VoidCallback onTap;

  const HotDealCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFB388FF),
            Color.fromARGB(255, 202, 147, 242),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department,
              color: Colors.white, size: 40),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hot Deal!",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                SizedBox(height: 4),
                Text(
                  "High-yield investment up to 8%",
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          GradientActionButton(
            text: "Learn More",
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class GradientActionButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;

  const GradientActionButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  State<GradientActionButton> createState() => _GradientActionButtonState();
}

class _GradientActionButtonState extends State<GradientActionButton> {
  double scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => scale = 0.94),
      onTapUp: (_) {
        setState(() => scale = 1.0);
        widget.onTap();
      },
      onTapCancel: () => setState(() => scale = 1.0),
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFB388FF), // purple
                Color.fromARGB(255, 191, 126, 232), // mint
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            widget.text,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
