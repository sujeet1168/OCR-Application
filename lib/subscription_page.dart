import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'preference_screen.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  String selectedPlan = "yearly"; // Default selection

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevents back swipe
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4FF),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            "Premium Plans",
            style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Color(0xFF448AFF)),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            // Background Decorative Blobs
            Positioned(
              top: -50,
              left: -50,
              child: _buildBlob(300, const Color(0xFFC5CAE9).withOpacity(0.3)),
            ),
            
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Icon(Icons.stars_rounded, size: 80, color: Colors.orangeAccent),
                  const SizedBox(height: 16),
                  const Text(
                    "Choose Your Plan",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF1A237E)),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      "Get unlimited AI bill extractions and export to Excel effortlessly.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.blueGrey, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Monthly Plan
                  _buildPlanCard(
                    id: "monthly",
                    title: "Monthly Pass",
                    price: "₹500",
                    period: "/month",
                    features: ["Unlimited Scans", "Excel Export", "Basic Support"],
                    gradient: [const Color(0xFF448AFF), const Color(0xFF00E5FF)],
                  ),

                  const SizedBox(height: 20),

                  // Yearly Plan
                  _buildPlanCard(
                    id: "yearly",
                    title: "Annual Savings",
                    price: "₹5000",
                    period: "/year",
                    features: ["All Monthly Features", "Priority AI Processing", "2 Months FREE"],
                    isBestValue: true,
                    gradient: [const Color(0xFF7C4DFF), const Color(0xFFB388FF)],
                  ),

                  const SizedBox(height: 40),

                  // Subscribe Button
                  _buildSubscribeButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildPlanCard({
    required String id,
    required String title,
    required String price,
    required String period,
    required List<String> features,
    required List<Color> gradient,
    bool isBestValue = false,
  }) {
    bool isSelected = selectedPlan == id;

    return GestureDetector(
      onTap: () => setState(() => selectedPlan = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? gradient[0] : Colors.transparent,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? gradient[0].withOpacity(0.2) : Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Stack(
          children: [
            if (isBestValue)
              Positioned(
                top: 0,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "BEST VALUE",
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                      if (isSelected) Icon(Icons.check_circle, color: gradient[0]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(price, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF1A237E))),
                      Text(period, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                  const Divider(height: 30),
                  ...features.map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          children: [
                            Icon(Icons.done_all_rounded, size: 18, color: gradient[0]),
                            const SizedBox(width: 10),
                            Text(f, style: const TextStyle(color: Colors.blueGrey)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscribeButton() {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: selectedPlan == "monthly" 
              ? [const Color(0xFF448AFF), const Color(0xFF00E5FF)]
              : [const Color(0xFF7C4DFF), const Color(0xFFB388FF)],
        ),
        boxShadow: [
          BoxShadow(
            color: (selectedPlan == "monthly" ? const Color(0xFF448AFF) : const Color(0xFF7C4DFF)).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PreferenceScreen()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: const Text(
          "ACTIVATE PLAN",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.5),
        ),
      ),
    );
  }
}