import 'package:flutter/material.dart';
import '../services/support_widget.dart';
import 'signup.dart'; 

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 240, 240, 242),
      body: Column(
        children: [
          const SizedBox(height: 100.0),
          Image.asset("images/onboard.png"),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10.0),
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 140, 132, 255),
                borderRadius: BorderRadius.circular(60),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 30.0),
                  Text(
                    "Where Everyday Money \n Meets Future Wealth",
                    textAlign: TextAlign.center,
                    style: AppWidget.headlineTextStyle(26.0),
                  ),
                  const SizedBox(height: 10.0),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30.0),
                  ),
                  const SizedBox(height: 10.0),
                  const Text(
                    "FinWise Companion guides your\n financial journey  - Track expenses, \n see your money clearly, and \n invest wisely for a secure future.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color.fromARGB(217, 244, 241, 241),
                      fontWeight: FontWeight.w500,
                      fontSize: 17.0,
                    ),
                  ),
                  const SizedBox(height: 20.0),

                 
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(60),
                    ),
                  ),

                  const SizedBox(height: 10.0),

                 
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SignUp()),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40.0),
                      height: 70.0,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 140, 64, 195),
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: const Center(
                        child: Text(
                          "Get Started",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0), 
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
