import 'package:flutter/material.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  Offset position = const Offset(150, 250);
  Offset joystickOffset = Offset.zero;

  String direction = 'down';
  bool isPaused = false;

  final double baseSpeed = 1.5;
  final double joystickRadius = 40;
  final double characterSize = 60;

  /// 🌬 Idle breathing animation
  late AnimationController idleController;
  late Animation<double> idleAnimation;

  @override
  void initState() {
    super.initState();

    idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    idleAnimation = Tween<double>(
      begin: 0,
      end: 4,
    ).animate(CurvedAnimation(parent: idleController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    idleController.dispose();
    super.dispose();
  }

  void updateMovement(Offset delta, Size screenSize) {
    if (delta == Offset.zero || isPaused) return;

    final dx = delta.dx;
    final dy = delta.dy;

    if (dx.abs() > dy.abs()) {
      direction = dx > 0 ? 'right' : 'left';
    } else {
      direction = dy > 0 ? 'down' : 'up';
    }

    double newX = position.dx + dx * baseSpeed;
    double newY = position.dy + dy * baseSpeed;

    newX = newX.clamp(0, screenSize.width - characterSize);
    newY = newY.clamp(0, screenSize.height - characterSize - 130);

    setState(() {
      position = Offset(newX, newY);
    });
  }

  String get characterAsset {
    switch (direction) {
      case 'up':
        return 'assets/images/up.png';
      case 'down':
        return 'assets/images/down.png';
      case 'left':
        return 'assets/images/left.png';
      case 'right':
        return 'assets/images/right.png';
      default:
        return 'assets/images/down.png';
    }
  }

  /// 🟤 Shadow (lebih dekat ke kaki)
  Widget characterShadow() {
    return Container(
      width: 38,
      height: 10, // 🔽 lebih kecil, lebih dekat ke kaki
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  /// ⏸ Pause Menu
  Widget pauseOverlay() {
    if (!isPaused) return const SizedBox();

    return Container(
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                setState(() => isPaused = false);
              },
              child: const Text(
                'LANJUTKAN',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: const Color(0xFFFFF1D6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Text(
                      'KONFIRMASI',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    content: const Text(
                      'KAMU YAKIN MAU MENINGGALKANYA DIA SENDIRIAN ? :(',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'TIDAK',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'YA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: const Text(
                'EXIT',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1D6),
      body: Stack(
        children: [
          /// 👦 PIXEL BOY (SHADOW FIXED)
          Positioned(
            left: 30,
            top: 80,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                characterShadow(), // shadow tetap di bawah kaki
                Image.asset(
                  'assets/images/pixel_boy.png',
                  width: characterSize,
                  filterQuality: FilterQuality.none,
                ),
              ],
            ),
          ),

          /// 👧 PIXEL GIRL (IDLE + SHADOW FIXED)
          AnimatedBuilder(
            animation: idleAnimation,
            builder: (context, _) {
              return Positioned(
                left: position.dx,
                top: position.dy,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    characterShadow(), // shadow tetap di kaki
                    Transform.translate(
                      offset: Offset(0, -idleAnimation.value),
                      child: Image.asset(
                        characterAsset,
                        width: characterSize,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          /// 🎮 JOYSTICK
          Align(
            alignment: const Alignment(0, 0.65),
            child: GestureDetector(
              onPanUpdate: (details) {
                final local = details.localPosition - const Offset(50, 50);
                final distance = local.distance;

                final normalized = distance > joystickRadius
                    ? local / distance * joystickRadius
                    : local;

                joystickOffset = normalized;
                updateMovement(normalized / joystickRadius, screenSize);
              },
              onPanEnd: (_) {
                setState(() => joystickOffset = Offset.zero);
              },
              child: SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black12,
                      ),
                    ),
                    Transform.translate(
                      offset: joystickOffset,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.pinkAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// ⏸ PAUSE BUTTON
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.pause),
              onPressed: () {
                setState(() => isPaused = true);
              },
            ),
          ),

          pauseOverlay(),
        ],
      ),
    );
  }
}
