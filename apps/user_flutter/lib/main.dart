import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

const String API_BASE =
    String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:3001');

const String ADMIN_URL = String.fromEnvironment(
  'ADMIN_URL',
  defaultValue: 'http://10.0.2.2:3000', // Android Emulator ใช้ 10.0.2.2
);

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MyApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  final FlutterTts tts = FlutterTts();

  // User
  String userId = 'user-001';
  Map<String, dynamic> userProfile = {
    'name': 'คุณเอ',
    'disabilityType': 'ผู้พิการทางการเคลื่อนไหว',
    'assistiveTech': ['voice', 'screenreader'],
    'location': 'BKK',
  };

  // Data
  List<dynamic> suggestions = [];
  List<dynamic> jobs = [];
  List<dynamic> submissions = [];

  // Wallet + animation
  double wallet = 0.0;
  double _walletDisplay = 0.0; // for animation begin

  // Accessibility / Settings
  bool highContrast = false;
  bool voiceMode = true; // speak hints/confirmations
  double ttsRate = 0.5;  // 0.0 - 1.0
  double ttsPitch = 1.0; // 0.5 - 2.0

  AppState() {
    init();
  }

  Future<void> init() async {
    await tts.setLanguage('th-TH');
    await tts.setSpeechRate(ttsRate);
    await tts.setPitch(ttsPitch);
    await refreshAll();
  }

  ThemeData themeOf(BuildContext ctx) {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      useMaterial3: true,
    );
    if (!highContrast) return base;
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: Colors.black,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: Colors.black,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.black,
        displayColor: Colors.black,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadWallet(),
      loadJobs(),
      loadSubmissions(),
    ]);
  }

  // ============== API ==============
  Future<void> loadWallet() async {
    final r =
        await http.get(Uri.parse('$API_BASE/wallet/balance?userId=$userId'));
    if (r.statusCode >= 200 && r.statusCode < 300) {
      wallet = (jsonDecode(r.body)['balance'] as num).toDouble();
      notifyListeners();
    }
  }

  Future<void> loadJobs() async {
    final r = await http.get(Uri.parse('$API_BASE/jobs'));
    if (r.statusCode >= 200 && r.statusCode < 300) {
      jobs = jsonDecode(r.body);
      notifyListeners();
    }
  }

  Future<void> loadSubmissions() async {
    final r = await http.get(Uri.parse('$API_BASE/jobs/submissions'));
    if (r.statusCode >= 200 && r.statusCode < 300) {
      submissions = jsonDecode(r.body);
      notifyListeners();
    }
  }

  Future<void> speak(String text) async {
    if (!voiceMode) return;
    await tts.stop();
    await tts.setSpeechRate(ttsRate);
    await tts.setPitch(ttsPitch);
    await tts.speak(text);
  }

  /// DEMO voice command (no STT & no worker)
  Future<void> handleVoiceCommandDemo(BuildContext ctx) async {
    try {
      final transcript = 'อยากทำงานวันนี้ 1 ชั่วโมง';
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
            content: Text('โหมดเดโม่: จำลองคำสั่ง “อยากทำงานวันนี้ 1 ชั่วโมง”')),
      );
      await speak('คุณพูดว่า $transcript');
      await parseIntentAndSuggest(transcript);
    } catch (_) {
      await speak('เกิดข้อผิดพลาดในโหมดเดโม่');
    }
  }

  Future<void> parseIntentAndSuggest(String text) async {
    try {
      final r = await http.post(
        Uri.parse('$API_BASE/assistant/intent'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      );
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw 'status ${r.statusCode}';
      }
      final resp = jsonDecode(r.body);
      final intent = resp['intent'];
      if (intent['action'] == 'SUGGEST_JOBS') {
        final hours = intent['payload']?['hours'] ?? 1;
        await suggestJobs(hours);
      } else if (intent['action'] == 'NAV_EARNINGS') {
        await speak('ยอดเงินของคุณคือ $wallet บาท');
      } else {
        await speak('ฉันยังไม่เข้าใจ ลองพูดว่า อยากทำงานวันนี้ 1 ชั่วโมง');
      }
    } catch (_) {
      await speak('เชื่อมต่อผู้ช่วยไม่ได้');
    }
  }

  Future<void> suggestJobs(int hours) async {
    try {
      final r = await http.post(Uri.parse('$API_BASE/matching/suggest'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'userId': userId, 'hours': hours}));
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw 'status ${r.statusCode}';
      }
      suggestions = jsonDecode(r.body)['suggestions'];
      notifyListeners();
      await speak('แนะนำงานที่เหมาะสมให้แล้ว ดูหน้า “งาน” ได้เลย');
    } catch (_) {
      suggestions = [];
      notifyListeners();
    }
  }

  /// ส่งงาน + จ่ายเงินอัตโนมัติ (mock) + กระเป๋าเงินวิ่งเลข
  Future<Map<String, dynamic>> submitJob(String jobId, int pay) async {
    final r = await http.post(Uri.parse('$API_BASE/jobs/submit'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'jobId': jobId, 'userId': userId}));
    final data = jsonDecode(r.body);

    final p = await http.post(Uri.parse('$API_BASE/wallet/payout'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId, 'amount': pay}));

    final old = wallet;
    if (p.statusCode >= 200 && p.statusCode < 300) {
      wallet = wallet + (pay.toDouble()); 
      await speak(
          'ส่งงานแล้ว คะแนนคุณภาพ ${data['quality']} จ่ายเงินอัตโนมัติสำเร็จ');
    } else {
      await speak(
          'ส่งงานแล้ว คะแนนคุณภาพ ${data['quality']} ระบบจ่ายเงินมีปัญหา');
    }
    setWalletAnimated(from: old, to: wallet);
    await loadSubmissions();

    return {
      'submit': data,
      'payout': p.statusCode >= 200 && p.statusCode < 300 ? 'ok' : null
    };
  }

  // ===== Admin link via API (with fallback) =====
  Future<Uri> _fetchAdminLinkFromApi() async {
    final qp = Uri(queryParameters: {
      'userId': userId,
      'contrast': highContrast ? '1' : '0',
      'voice': voiceMode ? '1' : '0',
      'rate': ttsRate.toStringAsFixed(2),
      'pitch': ttsPitch.toStringAsFixed(2),
    }).query;
    final url = Uri.parse('$API_BASE/auth/admin-link?$qp');
    try {
      final r = await http.get(url, headers: {'Accept': 'application/json'});
      if (r.statusCode >= 200 && r.statusCode < 300) {
        final data = jsonDecode(r.body);
        if (data is Map && data['url'] is String) {
          return Uri.parse(data['url']);
        }
      }
    } catch (_) {}
    // fallback
    final fallback = Uri.parse(ADMIN_URL).replace(queryParameters: {
      'from': 'app',
      'userId': userId,
      'contrast': highContrast ? '1' : '0',
      'voice': voiceMode ? '1' : '0',
      'rate': ttsRate.toStringAsFixed(2),
      'pitch': ttsPitch.toStringAsFixed(2),
    });
    return fallback;
  }

  Future<void> openAdminDashboard(BuildContext context,
      {bool inApp = true}) async {
    final uri = await _fetchAdminLinkFromApi();
    try {
      final ok = await launchUrl(
        uri,
        mode:
            inApp ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication,
        webViewConfiguration: const WebViewConfiguration(enableJavaScript: true),
      );
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('เปิดแดชบอร์ดไม่สำเร็จ')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เปิดแดชบอร์ดไม่ได้: $e')),
      );
    }
  }

  // ============== Wallet animation helpers ==============
  double get walletDisplay => _walletDisplay;
  void setWalletAnimated({required double from, required double to}) {
    _walletDisplay = from;
    notifyListeners();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int idx = 0;

  final pages = const [
    DashboardPage(),
    JobsPage(),
    BuddyPage(),
    EarningsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return MaterialApp(
      title: 'Inclusive Job',
      theme: app.themeOf(context),
      home: Scaffold(
        appBar: AppBar(
        title: const Text('Inclusive Job — ผู้ใช้'),
        actions: [
          if (idx == 4)
            Builder(
              builder: (ctx) => IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.of(ctx).push(
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
              ),
            ),
        ],
      ),
        body: pages[idx],
        bottomNavigationBar: NavigationBar(
          selectedIndex: idx,
          onDestinationSelected: (i) => setState(() => idx = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'หน้าหลัก'),
            NavigationDestination(
                icon: Icon(Icons.work_outline),
                selectedIcon: Icon(Icons.work),
                label: 'งาน'),
            NavigationDestination(
                icon: Icon(Icons.mic_none),
                selectedIcon: Icon(Icons.mic),
                label: 'AI Buddy'),
            NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: 'รายได้'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'โปรไฟล์'),
          ],
        ),
      ),
    );
  }
}

// ===================== PAGES =====================
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return RefreshIndicator(
      onRefresh: () => app.refreshAll(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WalletCardAnimated(balance: app.wallet),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('เริ่มงานด่วน 1 ชั่วโมง'),
              subtitle: const Text('ระบบจะแนะนำงานย่อย 2–3 งานให้เหมาะกับทักษะ'),
              trailing: ElevatedButton(
                onPressed: () async {
                  await app.parseIntentAndSuggest('อยากทำงานวันนี้ 1 ชั่วโมง');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('ไปที่แท็บ “งาน” เพื่อดูรายการแนะนำ')),
                    );
                  }
                },
                child: const Text('เริ่ม'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('งานแนะนำล่าสุด',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (app.suggestions.isEmpty)
            const Text('ยังไม่มีรายการ ลองกด “เริ่มงานด่วน” ด้านบน'),
          for (final j in app.suggestions) JobTile(job: j),
        ],
      ),
    );
  }
}

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});
  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  String filter = 'all'; 

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final data = app.jobs.where((j) {
      if (filter == 'all') return true;
      return j['type'] == filter;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Text('ประเภทงาน:'),
              const SizedBox(width: 8),
              ChoiceChip(
                  label: const Text('ทั้งหมด'),
                  selected: filter == 'all',
                  onSelected: (_) => setState(() => filter = 'all')),
              const SizedBox(width: 6),
              ChoiceChip(
                  label: const Text('Micro'),
                  selected: filter == 'micro',
                  onSelected: (_) => setState(() => filter = 'micro')),
              const SizedBox(width: 6),
              ChoiceChip(
                  label: const Text('Project'),
                  selected: filter == 'project',
                  onSelected: (_) => setState(() => filter = 'project')),
              const Spacer(),
              IconButton(
                  onPressed: () => app.loadJobs(),
                  icon: const Icon(Icons.refresh)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (data.isEmpty) const Center(child: Text('ยังไม่มีงานในประเภทนี้')),
              for (final j in data) JobTile(job: j, tappable: true),
            ],
          ),
        ),
      ],
    );
  }
}

class BuddyPage extends StatelessWidget {
  const BuddyPage({super.key});

  String buildQualitySummary(List subs) {
    if (subs.isEmpty) return 'ยังไม่มีงานที่ส่งในระบบ';
    final recent = subs.reversed.take(10).toList();
    final total = recent.length;
    final passed = recent.where((e) => e['passed'] == true).length;
    final avgQ = (recent
                .map<double>((e) => (e['quality'] as num?)?.toDouble() ?? 0.0)
                .fold<double>(0.0, (a, b) => a + b) /
            total)
        .toStringAsFixed(2);
    return 'สรุปคุณภาพงานล่าสุดจำนวน $total งาน ผ่าน $passed งาน ค่าเฉลี่ยคุณภาพ $avgQ คะแนน';
    }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final summary = buildQualitySummary(app.submissions);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('AI Buddy — เดโม่คำสั่งเสียง/สรุปคุณภาพ',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => app.handleVoiceCommandDemo(context),
          icon: const Icon(Icons.mic),
          label: const Text('เริ่มพูด (เดโม่)'),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () async {
            await app.speak(summary);
            if (!context.mounted) return;
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('สรุปคุณภาพงาน (AI Buddy)'),
                content: Text(summary),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('ปิด'))
                ],
              ),
            );
          },
          icon: const Icon(Icons.analytics_outlined),
          label: const Text('สรุปคุณภาพ (รายงาน)'),
        ),
        const SizedBox(height: 16),
        const Text('สิ่งที่พูดได้ (ตัวอย่าง):'),
        const Text('• “อยากทำงานวันนี้ 1 ชั่วโมง”'),
        const Text('• “ดูเงินเข้า”'),
      ],
    );
  }
}

class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  String _formatThaiDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return RefreshIndicator(
      onRefresh: () => app.refreshAll(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WalletCardAnimated(balance: app.wallet),
          const SizedBox(height: 12),
          const Text('ประวัติงานที่ส่ง (ล่าสุด)',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (app.submissions.isEmpty) const Text('ยังไม่มีข้อมูล'),
          for (final s in app.submissions.reversed.take(20))
            Card(
              child: ListTile(
                title: Text('งาน: ${s['jobId']} • ผู้ใช้: ${s['userId']}'),
                subtitle: Text(
                    'คุณภาพ: ${s['quality']} • ผล: ${s['passed'] == true ? 'ผ่าน' : 'แก้ไข'}'),
                trailing: Text(_formatThaiDate(s['ts'] ?? '')),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String _formatTHnum(num n) => n.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    // คำนวณสถิติจาก submissions (เดโม่)
    final totalJobs = app.submissions.length;
    final passed = app.submissions.where((e) => e['passed'] == true).length;
    final avgQ = totalJobs == 0
        ? 0.0
        : app.submissions
                .map<double>((e) => (e['quality'] as num?)?.toDouble() ?? 0.0)
                .fold<double>(0.0, (a, b) => a + b) /
            totalJobs;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ส่วนหัวโปรไฟล์
        Row(
          children: [
            const CircleAvatar(radius: 28, child: Icon(Icons.person, size: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.userProfile['name'] ?? 'ผู้ใช้',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  Text('${app.userProfile['disabilityType']} • ${app.userProfile['location']}'),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                // ที่เหลือปรับแก้ชื่อ/ข้อมูลได้ในอนาคต (เดโม่)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('โหมดเดโม่: ยังไม่รองรับแก้ไขโปรไฟล์')),
                );
              },
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('แก้ไข'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _StatChip(
              icon: Icons.account_balance_wallet,
              label: 'ยอดเงิน',
              value: '฿${app.wallet.toStringAsFixed(2)}',
            ),
            _StatChip(
              icon: Icons.task_alt,
              label: 'งานสำเร็จ',
              value: _formatTHnum(passed),
            ),
            _StatChip(
              icon: Icons.assignment,
              label: 'ทั้งหมด',
              value: _formatTHnum(totalJobs),
            ),
            _StatChip(
              icon: Icons.analytics_outlined,
              label: 'ค่าเฉลี่ยคุณภาพ',
              value: avgQ.toStringAsFixed(2),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('แดชบอร์ดบริษัท (Admin)',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text(
                    'สำหรับโพสต์งาน/ตรวจคุณภาพ/ออกใบรายงาน CSR — เปิดผ่านเว็บ Next.js'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () =>
                          app.openAdminDashboard(context, inApp: true),
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('เปิดในแอป'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () =>
                          app.openAdminDashboard(context, inApp: false),
                      icon: const Icon(Icons.public),
                      label: const Text('เปิดด้วยเบราว์เซอร์'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('URL: $ADMIN_URL',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        Card(
          child: ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('วิธีใช้งาน/ติดต่อช่วยเหลือ'),
            subtitle: const Text('เปิดคำแนะนำการใช้งานและช่องทางติดต่อทีมสนับสนุน'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('โหมดเดโม่: help center')),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        const Text('ต้องการปรับธีม/โหมดเสียง ให้แตะไอคอนฟันเฟือง (มุมขวาบน)',
            style: TextStyle(color: Colors.black54)),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatChip({required this.icon, required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
            TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }
}


// ===================== Settings Page =====================
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Accessibility')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===== Accessibility =====
          const Text('Accessibility', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('High Contrast'),
            subtitle: const Text('เพิ่มความคอนทราสต์เพื่อการมองเห็น'),
            value: app.highContrast,
            onChanged: (v) { app.highContrast = v; app.notifyListeners(); },
          ),
          SwitchListTile(
            title: const Text('Voice Mode'),
            subtitle: const Text('ให้แอปอ่านออกเสียงข้อแนะนำและยืนยัน'),
            value: app.voiceMode,
            onChanged: (v) {
              app.voiceMode = v; app.notifyListeners();
              if (v) app.speak('เปิดโหมดเสียงเรียบร้อย');
            },
          ),
          const SizedBox(height: 8),
          const Text('TTS Rate (ความเร็วเสียง)'),
          Slider(
            value: app.ttsRate, min: 0.2, max: 1.0, divisions: 8,
            label: app.ttsRate.toStringAsFixed(2),
            onChanged: (v) { app.ttsRate = v; app.notifyListeners(); },
          ),
          const Text('TTS Pitch (โทนเสียง)'),
          Slider(
            value: app.ttsPitch, min: 0.5, max: 2.0, divisions: 15,
            label: app.ttsPitch.toStringAsFixed(2),
            onChanged: (v) { app.ttsPitch = v; app.notifyListeners(); },
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Text('Admin base URL: $ADMIN_URL',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Text('API base: $API_BASE',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}

// ===================== Widgets / Items =====================
class WalletCardAnimated extends StatelessWidget {
  final double balance;
  const WalletCardAnimated({super.key, required this.balance});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Semantics(
      label: 'ยอดเงินของฉัน',
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: app.walletDisplay, end: balance),
            duration: const Duration(milliseconds: 700),
            onEnd: () {
              // sync display to current balance (optional)
            },
            builder: (_, value, __) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('เงินในกระเป๋า',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('฿${value.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w900)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class JobTile extends StatelessWidget {
  final Map job;
  final bool tappable;
  const JobTile({super.key, required this.job, this.tappable = false});

  @override
  Widget build(BuildContext context) {
    final pay = (job['pay'] as num?)?.toInt() ?? 0;
    final content = ListTile(
      title: Text(job['title'] ?? 'งาน'),
      subtitle: Text(
          'ประเภท: ${job['type']} • เวลา: ${job['durationMin']} นาที • ราคา: ฿$pay'),
      trailing: tappable
          ? const Icon(Icons.chevron_right)
          : ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => JobDetailPage(job: job)));
              },
              child: const Text('รายละเอียด'),
            ),
      onTap: tappable
          ? () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => JobDetailPage(job: job)))
          : null,
    );
    return Card(child: content);
  }
}

// ============== Job Detail with Step-by-Step ==============
class JobDetailPage extends StatefulWidget {
  final Map job;
  const JobDetailPage({super.key, required this.job});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  int step = 0;
  bool finished = false;

  List<String> getSteps(Map job) {
    final base = [
      'อ่านคำชี้แจงงานให้เข้าใจ',
      'ทำตามตัวอย่างที่ระบบให้',
      'ตรวจทานผลลัพธ์ก่อนส่ง',
    ];
    if (job['type'] == 'micro') {
      return ['เปิดหน้าทำงาน (micro-task)', ...base, 'กดส่งงาน'];
    } else {
      return ['เริ่มโปรเจกต์', ...base, 'แนบไฟล์/หลักฐาน', 'กดส่งงาน'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final steps = getSteps(widget.job);
    final pay = (widget.job['pay'] as num?)?.toInt() ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('รายละเอียดงาน')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(widget.job['title'] ?? 'งาน'),
              subtitle: Text(
                  'ประเภท: ${widget.job['type']} • เวลา: ${widget.job['durationMin']} นาที • ราคา: ฿$pay'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('โหมดฝึกหัด (Step-by-step)',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('ขั้นตอน ${step + 1}/${steps.length}'),
                  const SizedBox(height: 6),
                  Text(steps[step]),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed:
                            step > 0 ? () => setState(() => step--) : null,
                        child: const Text('ย้อนกลับ'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: step < steps.length - 1
                            ? () => setState(() => step++)
                            : null,
                        child: const Text('ถัดไป'),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setState(() => step = steps.length - 1);
                        },
                        child: const Text('ข้ามไปหน้าส่งงาน'),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Action
          ElevatedButton.icon(
            onPressed: step == steps.length - 1 && !finished
                ? () async {
                    final result =
                        await app.submitJob(widget.job['id'], pay);
                    if (!mounted) return;
                    setState(() => finished = true);
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('ส่งงานสำเร็จ'),
                        content: Text('Quality: ${result['submit']?['quality']} • '
                            'Payout: ${result['payout'] != null ? 'สำเร็จ' : 'ล้มเหลว'}'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('ปิด'),
                          )
                        ],
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.send),
            label: const Text('ส่งงาน'),
          ),
         

          if (finished)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text('ส่งงานแล้ว! สามารถกลับไปดูที่ “รายได้” ได้เลย',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}


