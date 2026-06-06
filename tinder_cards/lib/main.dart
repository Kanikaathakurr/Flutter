import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TinderCardScreen(),
    );
  }
}

class TinderCardScreen extends StatefulWidget {
  const TinderCardScreen({super.key});

  @override
  State<TinderCardScreen> createState() => _TinderCardScreenState();
}

class _TinderCardScreenState extends State<TinderCardScreen> {
  final List<Map<String, dynamic>> profiles = [
    {"name": "Emma", "age": 22, "color": Colors.red, "icon": Icons.favorite},
    {"name": "Sophia", "age": 24, "color": Colors.blue, "icon": Icons.star},
    {
      "name": "Olivia",
      "age": 21,
      "color": Colors.green,
      "icon": Icons.music_note,
    },
    {
      "name": "Ava",
      "age": 23,
      "color": Colors.orange,
      "icon": Icons.camera_alt,
    },
  ];

  double xPosition = 0;
  double yPosition = 0;

  int currentCard = 0;

  @override
  Widget build(BuildContext context) {
    if (currentCard >= profiles.length) {
      return Scaffold(
        appBar: AppBar(title: const Text("Tinder Swipe Cards")),
        body: const Center(
          child: Text(
            "No More Profiles",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Tinder Swipe Cards")),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (currentCard + 1 < profiles.length)
              Container(
                width: 280,
                height: 400,
                decoration: BoxDecoration(
                  color: profiles[currentCard + 1]["color"],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

            GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  xPosition += details.delta.dx;
                  yPosition += details.delta.dy;
                });
              },

              onPanEnd: (details) {
                if (xPosition > 120 || xPosition < -120) {
                  setState(() {
                    currentCard++;
                    xPosition = 0;
                    yPosition = 0;
                  });
                } else {
                  setState(() {
                    xPosition = 0;
                    yPosition = 0;
                  });
                }
              },

              child: Transform.translate(
                offset: Offset(xPosition, yPosition),

                child: Transform.rotate(
                  angle: xPosition / 500,

                  child: Container(
                    width: 300,
                    height: 450,

                    decoration: BoxDecoration(
                      color: profiles[currentCard]["color"],
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(blurRadius: 10, color: Colors.black26),
                      ],
                    ),

                    child: Stack(
                      children: [
                        if (xPosition > 50)
                          Positioned(
                            top: 30,
                            left: 20,
                            child: Opacity(
                              opacity: (xPosition / 120).clamp(0.0, 1.0),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.green,
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.check, color: Colors.green),
                                    SizedBox(width: 5),
                                    Text(
                                      "LIKE",
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        if (xPosition < -50)
                          Positioned(
                            top: 30,
                            right: 20,
                            child: Opacity(
                              opacity: (-xPosition / 120).clamp(0.0, 1.0),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.red,
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.close, color: Colors.red),
                                    SizedBox(width: 5),
                                    Text(
                                      "NOPE",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                profiles[currentCard]["icon"],
                                size: 100,
                                color: Colors.white,
                              ),

                              const SizedBox(height: 20),

                              Text(
                                profiles[currentCard]["name"],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                "Age ${profiles[currentCard]["age"]}",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 22,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
