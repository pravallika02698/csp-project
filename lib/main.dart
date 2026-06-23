import 'package:flutter/material.dart';
import 'package:charts_flutter_new/flutter.dart' as charts;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const HealthApp());
}

class HealthApp extends StatelessWidget {
  const HealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Health & Hygiene",
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterTts flutterTts = FlutterTts();
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _loadScore();
  }

  Future<void> _loadScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _score = prefs.getInt('score') ?? 0;
    });
  }

  Future<void> _incrementScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _score++;
    });
    await prefs.setInt('score', _score);
  }

  Future<void> _speak(String text) async {
    await flutterTts.speak(text);
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = [
      HygieneData("Handwash", 80),
      HygieneData("Mask", 65),
      HygieneData("Exercise", 70),
      HygieneData("Diet", 90),
    ];

    final series = [
      charts.Series<HygieneData, String>(
        id: "Hygiene",
        domainFn: (HygieneData d, _) => d.name,
        measureFn: (HygieneData d, _) => d.value,
        data: data,
        colorFn: (_, __) => charts.MaterialPalette.teal.shadeDefault,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Health & Hygiene Awareness")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              "Your Awareness Score: $_score",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton(
              onPressed: _incrementScore,
              child: const Text("Improve My Health Score"),
            ),
            const SizedBox(height: 20),

            // Chart
            SizedBox(
              height: 250,
              child: charts.BarChart(series, animate: true),
            ),

            const SizedBox(height: 20),
            const Text(
              "Daily Hygiene Tips",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ListTile(
              leading: const Icon(Icons.handshake, color: Colors.teal),
              title: const Text("Wash your hands regularly"),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () => _speak("Wash your hands regularly"),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.mask, color: Colors.teal),
              title: const Text("Wear a mask in public"),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () => _speak("Wear a mask in public"),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.sports_gymnastics, color: Colors.teal),
              title: const Text("Exercise at least 30 minutes daily"),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () => _speak("Exercise at least 30 minutes daily"),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.fastfood, color: Colors.teal),
              title: const Text("Eat fruits and vegetables"),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () => _speak("Eat fruits and vegetables"),
              ),
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () =>
                  _launchUrl("https://www.who.int/health-topics/hygiene"),
              icon: const Icon(Icons.public),
              label: const Text("Learn More from WHO"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class HygieneData {
  final String name;
  final int value;
  HygieneData(this.name, this.value);
}
