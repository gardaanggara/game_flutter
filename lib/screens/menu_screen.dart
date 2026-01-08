import 'dart:math';
import 'package:flutter/material.dart';
import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  final List<Bubble> bubbles = [];
  late AnimationController _controller;
  final Random random = Random();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _controller.addListener(() {
      if (random.nextDouble() < 0.03) {
        addBubble();
      }
      setState(() {});
    });
  }

  void addBubble() {
    bubbles.add(
      Bubble(
        x: random.nextDouble(),
        y: 1.2,
        size: random.nextInt(30) + 20,
        speed: random.nextDouble() * 0.01 + 0.003,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1D6),
      body: Stack(
        children: [
          /// BUBBLES
          ...bubbles.map((bubble) {
            bubble.y -= bubble.speed;

            return Positioned(
              left: bubble.x * size.width,
              top: bubble.y * size.height,
              child: GestureDetector(
                onTap: () {
                  setState(() => bubbles.remove(bubble));
                },
                child: Container(
                  width: bubble.size,
                  height: bubble.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.4),
                  ),
                ),
              ),
            );
          }).toList(),

          /// MENU CONTENT
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'BUNA GAME 💖',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),

                menuButton(
                  text: 'Mulai',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GameScreen(),
                      ),
                    );
                  },
                ),

                menuButton(
                  text: 'Kredit',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const AlertDialog(
                        title: Text('Kredit'),
                        content: Text(
                          'Game ini dibuat dengan cinta 💕\nOleh Garda',
                        ),
                      ),
                    );
                  },
                ),

                menuButton(
                  text: 'Exit',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget menuButton({
    required String text,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.pinkAccent,
          padding: const EdgeInsets.symmetric(
            horizontal: 60,
            vertical: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// MODEL BUBBLE
class Bubble {
  double x;
  double y;
  double speed;
  double size;

  Bubble({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
  });
}
