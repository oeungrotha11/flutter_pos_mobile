import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool showContent = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        showContent = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fade and slide Animation"),
      ),

      body: Column(
        children: [

          // =========================
          // FADE ANIMATION
          // =========================

          AnimatedOpacity(
            opacity: showContent ? 1 : 0,
            duration: const Duration(milliseconds: 1000),

            child: Column(
              children: [
                const SizedBox(height: 30),

                Container(
                  height: 250,
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      "👟",
                      style: TextStyle(fontSize: 100),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Nike Shoes",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  "\$59.99",
                  style: TextStyle(
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // =========================
          // SLIDE ANIMATION
          // =========================

          AnimatedSlide(
            offset: showContent
                ? Offset.zero
                : const Offset(0, 1),

            duration: const Duration(milliseconds: 600),

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: () {},

                  child: const Text(
                    "ADD TO CART",
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}