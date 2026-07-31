import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quote Geno',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050505),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
          background: const Color(0xFF050505),
        ),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  final Random _random = Random();
  final List<Map<String, String>> _quotes = const [
    {'text': 'Stay hungry, stay foolish.', 'author': 'Steve Jobs'},
    {
      'text': 'Simplicity is the ultimate sophistication.',
      'author': 'Leonardo da Vinci'
    },
    {'text': 'Make it work, make it right, make it fast.', 'author': 'Kent Beck'},
    {'text': 'Small steps every day.', 'author': 'Unknown'},
    {'text': 'Code with clarity, ship with confidence.', 'author': 'Copilot'},
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = _random.nextInt(_quotes.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showNewQuote() {
    setState(() {
      var nextIndex = _random.nextInt(_quotes.length);
      while (nextIndex == _currentIndex && _quotes.length > 1) {
        nextIndex = _random.nextInt(_quotes.length);
      }
      _currentIndex = nextIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quotes[_currentIndex];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.2, -0.4 + _controller.value * 0.2),
                    radius: 1.2,
                    colors: [
                      Colors.red.withOpacity(0.35 + _controller.value * 0.2),
                      const Color(0xFF050505),
                    ],
                  ),
                ),
                child: child,
              );
            },
            child: const SizedBox.expand(),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Quote Geno',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 28),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Container(
                        key: ValueKey(_currentIndex),
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF101010),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.redAccent.withOpacity(0.35),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.redAccent.withOpacity(0.18),
                              blurRadius: 28,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.format_quote,
                              color: Colors.redAccent,
                              size: 38,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              quote['text']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              '- ${quote['author']!}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.72),
                                fontSize: 16,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: _showNewQuote,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('New Quote'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
