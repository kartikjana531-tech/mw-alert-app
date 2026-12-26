import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase init note: $e");
  }
  runApp(const MWAlertApp());
}

class MWAlertApp extends StatelessWidget {
  const MWAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MW Alert',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F172A)),
        useMaterial3: true,
      ),
      home: const AlertHomePage(),
    );
  }
}

class AlertHomePage extends StatefulWidget {
  const AlertHomePage({super.key});

  @override
  State<AlertHomePage> createState() => _AlertHomePageState();
}

class _AlertHomePageState extends State<AlertHomePage> {
  String _status = "অ্যালার্ট চালু আছে (Listening...)";
  bool _notificationsEnabled = true;

  // নমুনা লাইভ জব তালিকা
  final _sampleJobs = const [
    {
      "title": "TTV - YouTube: Subscribe + Watch",
      "pay": "\$0.10",
      "time": "এইমাত্র"
    },
    {
      "title": "Website: Visit & Click (1 min)",
      "pay": "\$0.08",
      "time": "২ মিনিট আগে"
    },
    {
      "title": "Sign Up + Email Verification",
      "pay": "\$0.25",
      "time": "৫ মিনিট আগে"
    },
  ];

  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  Future<void> _setupFCM() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.subscribeToTopic("mw_alerts");
      setState(() {
        _status = "Firebase Connected — নতুন কাজের অপেক্ষায়";
      });
    } catch (e) {
      setState(() {
        _status = "রেডি মোড (Firebase সংযোগ অপেক্ষমান)";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Text(
          'MW Alert App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Switch(
            value: _notificationsEnabled,
            activeColor: Colors.amber,
            onChanged: (val) {
              setState(() {
                _notificationsEnabled = val;
                _status = val ? "অ্যালার্ট চালু আছে" : "অ্যালার্ট বন্ধ আছে";
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: _notificationsEnabled
                ? const Color(0xFFDCFCE7)
                : const Color(0xFFFEE2E2),
            child: Row(
              children: [
                Icon(
                  _notificationsEnabled
                      ? Icons.notifications_active
                      : Icons.notifications_off,
                  color: _notificationsEnabled
                      ? Colors.green[800]
                      : Colors.red[800],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _status,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _notificationsEnabled
                          ? Colors.green[900]
                          : Colors.red[900],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _sampleJobs.length,
              itemBuilder: (context, index) {
                final job = _sampleJobs[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF0F172A),
                      child: Icon(Icons.work, color: Colors.amber),
                    ),
                    title: Text(
                      job["title"] ?? "",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("সময়: ${job["time"] ?? ""}"),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        job["pay"] ?? "",
                        style: TextStyle(
                          color: Colors.green[900],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
