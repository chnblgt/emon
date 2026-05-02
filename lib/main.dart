import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:math';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() {
  runApp(const EMongoliaApp());
}

// ── REAL e-Mongolia asset URLs ────────────────────────────
const String kLogoUrl =
    'https://cache.e-mongolia.mn/files/portal-v5/images/emon-logo-dark.svg';
const String kIdFrontUrl =
    'https://cache.e-mongolia.mn/files/portal-v5/images/documents/id-card-front.svg';
const String kIdBackUrl =
    'https://cache.e-mongolia.mn/files/portal-v5/images/documents/id-card-back.svg';

// ── GLOBAL USER DATA ──────────────────────────────────────
class UserData {
  static String familyName = '';
  static String surname = '';
  static String givenName = '';
  static String sex = '';
  static String dateOfBirth = '';
  static String registerNumber = '';
  static Uint8List? photoBytes;
  static bool isLoggedIn = false;
}

// ── APP ROOT ──────────────────────────────────────────────
class EMongoliaApp extends StatelessWidget {
  const EMongoliaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'e-Mongolia',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0055A4),
          brightness: Brightness.dark,
        ),
      ),
      home: UserData.isLoggedIn ? const MainScreen() : const LoginPage(),
    );
  }
}

// ── LOGIN PAGE ────────────────────────────────────────────
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _familyCtrl = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _givenCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _regCtrl = TextEditingController();
  Uint8List? _photoBytes;
  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    final img = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() => _photoBytes = bytes);
    }
  }

  void _submit() {
    if (_familyCtrl.text.isEmpty || _givenCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Овог, нэрээ оруулна уу')),
      );
      return;
    }
    UserData.familyName = _familyCtrl.text.toUpperCase();
    UserData.surname = _surnameCtrl.text.toUpperCase();
    UserData.givenName = _givenCtrl.text.toUpperCase();
    UserData.sex = _sexCtrl.text.toUpperCase();
    UserData.dateOfBirth = _dobCtrl.text;
    UserData.registerNumber = _regCtrl.text.toUpperCase();
    UserData.photoBytes = _photoBytes;
    UserData.isLoggedIn = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a1628),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0d1f3c), Color(0xFF091420)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const EMongoliaLogo(),
                const SizedBox(height: 36),
                const Text(
                  'Тавтай морил',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Иргэний үнэмлэхийн мэдээллээ оруулна уу',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 32),
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 110,
                      height: 130,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0d2144),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF3a7bd5),
                          width: 1.5,
                        ),
                      ),
                      child: _photoBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(_photoBytes!, fit: BoxFit.cover),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, color: Color(0xFF3a7bd5), size: 36),
                                SizedBox(height: 8),
                                Text('Зураг оруулах',
                                    style: TextStyle(color: Colors.white54, fontSize: 11),
                                    textAlign: TextAlign.center),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _field('Овог (Family name)', _familyCtrl),
                _field('Эцэг/эхийн нэр (Surname)', _surnameCtrl),
                _field('Нэр (Given name)', _givenCtrl),
                _field('Хүйс (Sex) — эрэгтэй/эмэгтэй', _sexCtrl),
                _field('Төрсөн он, сар, өдөр (жж/сс/өө)', _dobCtrl),
                _field('Иргэний бүртгэлийн дугаар', _regCtrl),
                const SizedBox(height: 36),
                GestureDetector(
                  onTap: _submit,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a3a8f),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text('Нэвтрэх',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF0d2144),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF3a7bd5)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ]),
    );
  }
}

// ── MAIN SCREEN ───────────────────────────────────────────
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeTab(),
      const ServiceTab(),
      const QRTab(),
      const NemeltTab(),
      ProfileTab(onLogout: () => setState(() {})),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0a1628),
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0d1e36),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_outlined, Icons.home, 'Нүүр'),
                _navItem(1, Icons.description_outlined, Icons.description, 'Үйлчилгээ'),
                _qrButton(),
                _navItem(3, Icons.storefront_outlined, Icons.storefront, 'Нэмэлт'),
                _navItem(4, Icons.person_outline, Icons.person, 'Профайл'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(active ? activeIcon : icon,
            color: active ? Colors.white : Colors.white38, size: 22),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
              color: active ? Colors.white : Colors.white38,
              fontSize: 10,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            )),
      ]),
    );
  }

  Widget _qrButton() {
    final active = _currentIndex == 2;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      child: Container(
        width: 54, height: 54,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2a5db5) : const Color(0xFF3a7bd5),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3a7bd5).withOpacity(0.45),
              blurRadius: 14, spreadRadius: 2,
            ),
          ],
        ),
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 26),
      ),
    );
  }
}

// ── HOME TAB ──────────────────────────────────────────────
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0d1f3c), Color(0xFF0a1525), Color(0xFF091420)],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
      ),
      Positioned.fill(child: CustomPaint(painter: StarFieldPainter())),
      SafeArea(
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _topBar(),
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Stack(children: [
                Positioned.fill(child: CustomPaint(painter: MountainPainter())),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Column(children: [
                    const Text(
                      'Төрийн үйлчилгээ, мэдээллийг\nнэг дороос',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 17, height: 1.55),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _gradientSearchBar(),
                    ),
                  ]),
                ),
              ]),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                _pill('🌧️', 'Шөнө -11° C'),
                _pill('📅', 'Цагалбар'),
                _pill('💵', '3,573.68 ₮'),
              ]),
            ),
            const SizedBox(height: 14),
            _sectionHeader('Хатагт', 'Бүгд'),
            const SizedBox(height: 10),
            _horizontalServiceCards(),
            const SizedBox(height: 16),
            _bannerCard(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Нээлттэй мэдээлэл',
                  style: TextStyle(color: Colors.blue[300], fontSize: 14, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 10),
            _statsGrid(),
            const SizedBox(height: 90),
          ]),
        ),
      ),
      Positioned(
        right: 12, bottom: 16,
        child: Container(
          width: 56, height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle, color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: const Icon(Icons.smart_toy, color: Color(0xFF3a7bd5), size: 30),
        ),
      ),
    ]);
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const EMongoliaLogo(),
      Row(children: [
        Icon(Icons.notifications_outlined, color: Colors.white.withOpacity(0.85), size: 24),
        const SizedBox(width: 18),
        Icon(Icons.menu, color: Colors.white.withOpacity(0.85), size: 24),
      ]),
    ]),
  );

  Widget _gradientSearchBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF0075FF), Color(0xFF9747FF), Color(0xFF00A3FF)],
        ),
      ),
      padding: const EdgeInsets.all(1.5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF0d1f3c), borderRadius: BorderRadius.circular(29),
        ),
        child: Row(children: [
          Container(
            width: 30, height: 30,
            decoration: const BoxDecoration(color: Color(0xFF3a7bd5), shape: BoxShape.circle),
            child: const Icon(Icons.mic, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Үйлчилгээ хайх...',
                style: TextStyle(color: Colors.white38, fontSize: 14),
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      ),
    );
  }

  Widget _pill(String emoji, String label) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.09), borderRadius: BorderRadius.circular(20),
    ),
    child: Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 13)),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
    ]),
  );

  Widget _sectionHeader(String title, String action) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: TextStyle(color: Colors.blue[300], fontSize: 13, fontWeight: FontWeight.w600)),
      Text('$action ›', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _horizontalServiceCards() {
    final services = [
      {'label': 'Цэргийн алба', 'icon': Icons.military_tech},
      {'label': 'Бичиг баримт', 'icon': Icons.description},
      {'label': 'Хүүхэд', 'icon': Icons.child_care},
      {'label': 'Эрүүл мэнд', 'icon': Icons.local_hospital},
    ];
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: services.length,
        itemBuilder: (_, i) => Container(
          width: 130,
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0d2144),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(services[i]['label'] as String,
                  style: const TextStyle(color: Colors.white, fontSize: 13)),
              Align(
                alignment: Alignment.bottomRight,
                child: Icon(services[i]['icon'] as IconData, color: Colors.blue, size: 38),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bannerCard() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF5ab0f5), Color(0xFF3a80d5)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned(
          right: -20, top: -20,
          child: Container(
            width: 150, height: 150,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07), shape: BoxShape.circle,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(18),
          child: Row(children: [
            Icon(Icons.medication, color: Colors.white, size: 60),
            SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('ЭМИЙН ҮНИЙН',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                Text('ИЛ ТОД БАЙДАЛ',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Мэдээлэл авах ›', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            )),
          ]),
        ),
      ]),
    ),
  );

  Widget _statsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: [
        Container(
          width: double.infinity, height: 100,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Stack(children: [
            Positioned.fill(child: Opacity(
              opacity: 0.06, child: CustomPaint(painter: MongoliaMapPainter()),
            )),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Хүн амын тоо', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  Row(children: [
                    Text('3,544,835',
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    SizedBox(width: 8),
                    Text('🇲🇳', style: TextStyle(fontSize: 22)),
                  ]),
                ],
              ),
            ),
          ]),
        ),
        Row(children: [
          Expanded(child: _statCard('Инфляцын түвшин', '7.5 %', showChart: true)),
          const SizedBox(width: 12),
          Expanded(child: _statCard('Ажилгүйдлийн түвшин', '5.6 %')),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _statCard('Дотоодын нийт бүтээгдэхүүн', '89.9 их наяд',
              valueColor: const Color(0xFF4a9eff), showBar: true)),
          const SizedBox(width: 12),
          Expanded(child: _statCard('Ажиллах хүчний оролцоо', '62.3 %')),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _statCard('Малын тоо', '58.1 сая')),
          const SizedBox(width: 12),
          Expanded(child: _statCard('Дундаж цалин', '2.3 сая')),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _statCard('Өрхийн дундаж орлого', '3.0 сая')),
          const SizedBox(width: 12),
          Expanded(child: Container()),
        ]),
      ]),
    );
  }

  Widget _statCard(String title, String value, {
    bool showChart = false, bool showBar = false, Color valueColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
        const SizedBox(height: 8),
        if (showChart) ...[
          SizedBox(height: 40, child: CustomPaint(painter: ChartLinePainter())),
          const SizedBox(height: 4),
        ],
        if (showBar) ...[
          Container(
            width: 3, height: 40,
            decoration: BoxDecoration(color: const Color(0xFF3a7bd5), borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 4),
        ],
        Text(value, style: TextStyle(color: valueColor, fontSize: 15, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

// ── SERVICE TAB ───────────────────────────────────────────
class ServiceTab extends StatelessWidget {
  const ServiceTab({super.key});

  static const List<Map<String, dynamic>> services = [
    {'paid': false, 'title': 'Иргэний үнэмлэхийн лавлагаа'},
    {'paid': false, 'title': 'Хөдөлмөрийн чадвар алдалтын хувь, хугацаа тогтоосон акт'},
    {'paid': true,  'title': 'Нотариатаар гэрчлүүлсэн үйлдлийн архивын хуулбар авах'},
    {'paid': false, 'title': 'Үндэсний энгийн гадаад паспортын бүртгэлийн лавлагаа (дахин авсан)'},
    {'paid': false, 'title': 'Иргэний оршин суугаа газрын хаягийн бүртгэлийн лавлагаа'},
    {'paid': false, 'title': 'Гэрлэлт дуусгавар болсны бүртгэлийн лавлагаа'},
    {'paid': false, 'title': 'Бүрэн дунд боловсролын үнэмлэхийн тодорхойлолт'},
    {'paid': false, 'title': 'Суурь боловсролын гэрчилгээний тодорхойлолт'},
    {'paid': true,  'title': 'Жолоодох эрхийн үнэмлэх захиалах'},
    {'paid': false, 'title': 'ЭМД-аар хөнгөлөлттэй авсан тусламж, үйлчилгээний талаар гомдол илгээх'},
    {'paid': false, 'title': 'Насны хишиг'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFF0d1f3c), Color(0xFF091420)],
        ),
      ),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const EMongoliaLogo(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF1e2a3a), borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(children: [
                  Icon(Icons.bookmark, color: Color(0xFFe88c3a), size: 16),
                  SizedBox(width: 6),
                  Text('Хадгалсан', style: TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0075FF), Color(0xFF9747FF), Color(0xFF00A3FF)],
                ),
              ),
              padding: const EdgeInsets.all(1.5),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0d1f3c), borderRadius: BorderRadius.circular(29),
                ),
                child: Row(children: [
                  Container(
                    width: 28, height: 28,
                    decoration: const BoxDecoration(color: Color(0xFF3a7bd5), shape: BoxShape.circle),
                    child: const Icon(Icons.mic, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Үйлчилгээ хайх...',
                        style: TextStyle(color: Colors.white38, fontSize: 14),
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Бүх үйлчилгээ',
                      style: TextStyle(color: Colors.blue[300], fontSize: 13, fontWeight: FontWeight.w600)),
                  const Text('Ангилал ›',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 10),
                ...services.map((s) => _serviceCard(paid: s['paid'] as bool, title: s['title'] as String)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity, padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a3a8f), borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: Text('Бүх үйлчилгээ үзэх',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600))),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _serviceCard({required bool paid, required String title}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(paid ? 'Төлбөртэй' : 'Төлбөргүй',
              style: TextStyle(
                color: paid ? const Color(0xFFe8a43a) : Colors.white54,
                fontSize: 12, fontWeight: FontWeight.w500,
              )),
          const Icon(Icons.bookmark_border, color: Colors.white38, size: 20),
        ]),
        const SizedBox(height: 6),
        Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Row(children: [
          const Text('Үйлчилгээ авах боломжтой суваг',
              style: TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(width: 8),
          _ch(Icons.phone_iphone), const SizedBox(width: 4),
          _ch(Icons.computer), const SizedBox(width: 4),
          _ch(Icons.person_pin_circle_outlined),
        ]),
      ]),
    );
  }

  Widget _ch(IconData icon) => Container(
    width: 26, height: 26,
    decoration: BoxDecoration(color: const Color(0xFF2a6a3a), borderRadius: BorderRadius.circular(6)),
    child: Icon(icon, color: Colors.white, size: 14),
  );
}

// ── QR TAB ────────────────────────────────────────────────
class QRTab extends StatefulWidget {
  const QRTab({super.key});
  @override
  State<QRTab> createState() => _QRTabState();
}

class _QRTabState extends State<QRTab> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            const Text('QR код уншуулах',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.image, color: Colors.black, size: 20),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2a2a2a), borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Expanded(child: GestureDetector(
                onTap: () => setState(() => _selected = 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: _selected == 0 ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text('QR уншуулах',
                      style: TextStyle(
                        color: _selected == 0 ? Colors.black : Colors.white54,
                        fontWeight: FontWeight.w600,
                      ))),
                ),
              )),
              Expanded(child: GestureDetector(
                onTap: () => setState(() => _selected = 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: _selected == 1 ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text('Миний QR',
                      style: TextStyle(
                        color: _selected == 1 ? Colors.black : Colors.white54,
                        fontWeight: FontWeight.w600,
                      ))),
                ),
              )),
            ]),
          ),
        ),
        const SizedBox(height: 30),
        Expanded(child: Stack(alignment: Alignment.center, children: [
          const SizedBox.expand(),
          CustomPaint(size: const Size(240, 240), painter: ViewfinderPainter()),
          const Icon(Icons.flashlight_on_outlined, color: Colors.white, size: 32),
        ])),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(children: [
            Text('Дараах QR кодыг уншуулах боломжтой',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            SizedBox(height: 10),
            Text('e-mongolia.mn-д QR ашиглан нэвтрэх',
                style: TextStyle(color: Colors.white54, fontSize: 13)),
            SizedBox(height: 4),
            Text('Лавлагаа шалгах', style: TextStyle(color: Colors.white54, fontSize: 13)),
            SizedBox(height: 4),
            Text('Хурал, уулзалтын ирц бүртгэх', style: TextStyle(color: Colors.white54, fontSize: 13)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: const Center(child: Text('AR камер нээх',
                style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w600))),
          ),
        ),
      ])),
    );
  }
}

// ── NEMELT TAB ────────────────────────────────────────────
class NemeltTab extends StatelessWidget {
  const NemeltTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      {'label': 'Төрийн албан хаагчийн цэс', 'color': 0xFF9e9e9e, 'icon': Icons.business_center},
      {'label': 'Оюутан', 'color': 0xFFe88c3a, 'icon': Icons.school},
      {'label': 'Ажлын байр', 'color': 0xFF3a7bd5, 'icon': Icons.work},
      {'label': 'Нийтийн тээврийн тасалбар захиалга', 'color': 0xFF9c27b0, 'icon': Icons.directions_bus},
      {'label': '11-11 төвд өргөдөл, гомдол илгээх', 'color': 0xFF3a7bd5, 'icon': Icons.feedback},
      {'label': 'АТГ-т хандах', 'color': 0xFFe88c3a, 'icon': Icons.gavel},
      {'label': 'Өмгөөлөгчид хандах', 'color': 0xFFb8a000, 'icon': Icons.balance},
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFF0d1f3c), Color(0xFF091420)],
        ),
      ),
      child: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: const [EMongoliaLogo()]),
        ),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.2,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final color = Color(items[i]['color'] as int);
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(items[i]['icon'] as IconData, color: color, size: 26),
                  ),
                  Text(items[i]['label'] as String,
                      style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3)),
                ],
              ),
            );
          },
        )),
      ])),
    );
  }
}

// ── PROFILE TAB ───────────────────────────────────────────
class ProfileTab extends StatelessWidget {
  final VoidCallback onLogout;
  const ProfileTab({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFF0d1f3c), Color(0xFF091420)],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(16),
                ),
                child: Column(children: [
                  Row(children: [
                    Stack(children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFF1a3a8f),
                        backgroundImage: UserData.photoBytes != null
                            ? MemoryImage(UserData.photoBytes!) : null,
                        child: UserData.photoBytes == null
                            ? const Icon(Icons.person, color: Colors.white, size: 30) : null,
                      ),
                      Positioned(bottom: 0, right: 0,
                        child: Container(
                          width: 18, height: 18,
                          decoration: const BoxDecoration(color: Color(0xFF3a7bd5), shape: BoxShape.circle),
                          child: const Icon(Icons.shield, color: Colors.white, size: 11),
                        ),
                      ),
                    ]),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        UserData.familyName.isNotEmpty
                            ? '${UserData.familyName[0]}.${UserData.givenName}'
                            : 'Нэвтрээгүй',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const Text('...@e-mongolia.mn',
                          style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ])),
                    const Icon(Icons.chevron_right, color: Colors.white38),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Expanded(child: Text(
                      'Та нийт 2 үйлчилгээ авч дараах хэмнэлтийг хийсэн байна.',
                      style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                    )),
                    const SizedBox(width: 8),
                    Container(
                      width: 36, height: 36,
                      decoration: const BoxDecoration(color: Color(0xFF1a3a8f), shape: BoxShape.circle),
                      child: const Icon(Icons.keyboard_double_arrow_down, color: Colors.white, size: 18),
                    ),
                  ]),
                ]),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Миний бичиг баримтууд',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Шинэчлэх', style: TextStyle(color: Colors.white60, fontSize: 12)),
                ),
              ]),
            ),
            const SizedBox(height: 12),

            // ── Swipeable ID cards using REAL SVG backgrounds ──
            SizedBox(
              height: 185,
              child: PageView(
                padEnds: false,
                controller: PageController(viewportFraction: 0.9),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: () => _showIDModal(context),
                      child: _buildCardPreview(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Opacity(opacity: 0.5, child: _buildCardPreview()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: Text('Бүх бичиг баримтыг харах',
                    style: TextStyle(color: Colors.white60, fontSize: 13))),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                _menuGroup([
                  _menuRow(Icons.person_outline, const Color(0xFFe65c2a), 'Төрд байгаа миний мэдээлэл'),
                  _menuRow(Icons.account_balance_wallet_outlined, const Color(0xFF3a9bd5), 'Цахим хэтэвч'),
                ]),
                const SizedBox(height: 10),
                _menuGroup([
                  _menuRow(Icons.history, const Color(0xFF3a7bd5), 'Үйлчилгээний түүх', isLast: true),
                ]),
                const SizedBox(height: 10),
                _menuGroup([
                  _menuRow(Icons.mail_outline, const Color(0xFFe65c2a), 'Үндэсний шуудан'),
                  _menuRow(Icons.favorite_outline, const Color(0xFF9c27b0), 'Талархал'),
                  _menuRow(Icons.poll_outlined, const Color(0xFF3a9bd5), 'Санал асуулга'),
                  _menuRow(Icons.upload_outlined, const Color(0xFFe65c2a), 'Өргөдөл, гомдол'),
                  _menuRow(Icons.verified_outlined, const Color(0xFF4caf50), 'Баталгаажуулалт', isLast: true),
                ]),
                const SizedBox(height: 10),
                _menuGroup([
                  _menuRow(Icons.logout, const Color(0xFFe65c2a), 'Системээс гарах',
                    isLast: true,
                    onTap: () {
                      UserData.isLoggedIn = false;
                      UserData.photoBytes = null;
                      UserData.familyName = '';
                      UserData.givenName = '';
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false,
                      );
                    }),
                ]),
                const SizedBox(height: 28),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  /// Card thumbnail — REAL e-Mongolia SVG + user data overlay
  Widget _buildCardPreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 1952 / 1231,
        child: Stack(children: [
          // Real front SVG
          Positioned.fill(
            child: SvgPicture.network(
              kIdFrontUrl,
              fit: BoxFit.cover,
              placeholderBuilder: (_) => Container(
                color: const Color(0xFFFAEDD8),
                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
          ),
          // Photo
          Positioned(
            top: 18, left: 14,
            child: Container(
              width: 52, height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFFccc4b4),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: const Color(0xFF1a3a8f).withOpacity(0.3), width: 0.7),
              ),
              clipBehavior: Clip.antiAlias,
              child: UserData.photoBytes != null
                  ? Image.memory(UserData.photoBytes!, fit: BoxFit.cover)
                  : const Icon(Icons.person, color: Color(0xFF9a8a7a), size: 32),
            ),
          ),
          // Fields
          Positioned(
            top: 18, left: 72, right: 14,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _overlayField('Овог / Family name', UserData.familyName),
              _overlayField('Эцэг/-эхийн нэр / Surname', UserData.surname),
              _overlayField('Нэр / Given name', UserData.givenName),
              _overlayField('Хүйс / Sex', UserData.sex),
              _overlayField('Төрсөн огноо / Date of birth', UserData.dateOfBirth),
            ]),
          ),
          if (UserData.registerNumber.isNotEmpty)
            Positioned(
              bottom: 6, left: 72,
              child: Text(UserData.registerNumber,
                  style: const TextStyle(
                    fontSize: 6.5, fontWeight: FontWeight.w800,
                    color: Color(0xFF111111), letterSpacing: 1,
                  )),
            ),
        ]),
      ),
    );
  }

  Widget _overlayField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 5.0, color: Color(0xFF1a3a8f), height: 1.1)),
        value.isNotEmpty
            ? Text(value, style: const TextStyle(
                fontSize: 7.5, fontWeight: FontWeight.w700, color: Color(0xFF111111), height: 1.2))
            : Container(height: 0.7, width: 55, color: const Color(0xFF1a3a8f).withOpacity(0.35)),
      ]),
    );
  }

  void _showIDModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const IDCardModal(),
    );
  }

  Widget _menuGroup(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(14),
    ),
    child: Column(children: children),
  );

  Widget _menuRow(IconData icon, Color color, String label,
      {bool isLast = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: isLast ? null : const Border(
            bottom: BorderSide(color: Color(0xFF1a2a4a), width: 0.5),
          ),
        ),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
        ]),
      ),
    );
  }
}

// ── ID CARD MODAL WITH FLIP ───────────────────────────────
class IDCardModal extends StatefulWidget {
  const IDCardModal({super.key});
  @override
  State<IDCardModal> createState() => _IDCardModalState();
}

class _IDCardModalState extends State<IDCardModal>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  bool _showBack = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _anim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _flip() {
    if (_showBack) _ctrl.reverse(); else _ctrl.forward();
    setState(() => _showBack = !_showBack);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0a1628),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          margin: const EdgeInsets.only(top: 12),
          width: 40, height: 4,
          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 14),
        const Text('Иргэний үнэмлэх',
            style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text('Дарж эргүүлэх ↩', style: TextStyle(color: Colors.white30, fontSize: 11)),
        const SizedBox(height: 16),

        GestureDetector(
          onTap: _flip,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) {
                final angle = _anim.value * pi;
                final isFront = angle < pi / 2;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002)
                    ..rotateY(angle),
                  child: isFront
                      ? _frontCard()
                      : Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..rotateY(pi),
                          child: _backCard(),
                        ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            Container(
              width: double.infinity, padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF1a3a8f), borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(child: Text('Лавлагаа авах',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600))),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity, padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF0d2144), borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(child: Text('Дахин захиалах',
                  style: TextStyle(color: Colors.white70, fontSize: 15))),
            ),
            const SizedBox(height: 28),
          ]),
        ),
      ]),
    );
  }

  /// Front card — REAL e-Mongolia SVG + user data overlay
  Widget _frontCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 1952 / 1231,
        child: Stack(children: [
          // Real front SVG background
          Positioned.fill(
            child: SvgPicture.network(
              kIdFrontUrl,
              fit: BoxFit.cover,
              placeholderBuilder: (_) => Container(
                color: const Color(0xFFFAEDD8),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
          // User photo
          Positioned(
            top: 22, left: 18,
            child: Container(
              width: 68, height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFccc4b4),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF1a3a8f).withOpacity(0.4), width: 0.8),
              ),
              clipBehavior: Clip.antiAlias,
              child: UserData.photoBytes != null
                  ? Image.memory(UserData.photoBytes!, fit: BoxFit.cover)
                  : const Icon(Icons.person, color: Color(0xFF9a8a7a), size: 44),
            ),
          ),
          // Text fields
          Positioned(
            top: 22, left: 92, right: 22,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _field('Овог / Family name', UserData.familyName),
              _field('Эцэг/-эхийн нэр / Surname', UserData.surname),
              _field('Нэр / Given name', UserData.givenName),
              _field('Хүйс / Sex', UserData.sex),
              _field('Төрсөн огноо / Date of birth', UserData.dateOfBirth),
            ]),
          ),
          if (UserData.registerNumber.isNotEmpty)
            Positioned(
              bottom: 10, left: 92,
              child: Text(UserData.registerNumber,
                  style: const TextStyle(
                    fontSize: 8, fontWeight: FontWeight.w800,
                    color: Color(0xFF111111), letterSpacing: 1.2,
                  )),
            ),
        ]),
      ),
    );
  }

  /// Back card — REAL e-Mongolia back SVG, no overlays needed
  Widget _backCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 1952 / 1231,
        child: SvgPicture.network(
          kIdBackUrl,
          fit: BoxFit.cover,
          placeholderBuilder: (_) => Container(
            color: const Color(0xFFFAEDD8),
            child: const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 5.5, color: Color(0xFF1a3a8f), height: 1.1)),
      value.isNotEmpty
          ? Text(value, style: const TextStyle(
              fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF111111), height: 1.2))
          : Container(height: 0.8, width: 80, color: const Color(0xFF1a3a8f).withOpacity(0.4)),
    ]),
  );
}

// ── EMONGOLIA LOGO — REAL SVG from cache ──────────────────
class EMongoliaLogo extends StatelessWidget {
  const EMongoliaLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.network(
      kLogoUrl,
      height: 28,
      // Fallback while loading
      placeholderBuilder: (_) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3a7bd5), width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text('e',
                style: TextStyle(
                  color: Color(0xFF3a7bd5), fontWeight: FontWeight.bold,
                  fontSize: 16, fontStyle: FontStyle.italic,
                )),
          ),
          const SizedBox(width: 6),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('mongolia',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
              Text('Цахим үндэстэн',
                  style: TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: 0.2)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── PAINTERS ──────────────────────────────────────────────
class StarFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(42);
    for (int i = 0; i < 90; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.65;
      final r = rng.nextDouble() * 1.5 + 0.3;
      final o = rng.nextDouble() * 0.55 + 0.2;
      canvas.drawCircle(Offset(x, y), r, Paint()..color = Colors.white.withOpacity(o));
    }
  }
  @override bool shouldRepaint(_) => false;
}

class MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;
    p.color = const Color(0xFF1a3a6a).withOpacity(0.45);
    final far = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.68)
      ..lineTo(size.width * 0.12, size.height * 0.48)
      ..lineTo(size.width * 0.26, size.height * 0.6)
      ..lineTo(size.width * 0.42, size.height * 0.38)
      ..lineTo(size.width * 0.56, size.height * 0.55)
      ..lineTo(size.width * 0.72, size.height * 0.32)
      ..lineTo(size.width * 0.86, size.height * 0.5)
      ..lineTo(size.width, size.height * 0.44)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(far, p);
    p.color = const Color(0xFF0d2040).withOpacity(0.85);
    final near = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.82)
      ..lineTo(size.width * 0.16, size.height * 0.62)
      ..lineTo(size.width * 0.3, size.height * 0.74)
      ..lineTo(size.width * 0.46, size.height * 0.52)
      ..lineTo(size.width * 0.62, size.height * 0.68)
      ..lineTo(size.width * 0.76, size.height * 0.58)
      ..lineTo(size.width * 0.9, size.height * 0.7)
      ..lineTo(size.width, size.height * 0.64)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(near, p);
  }
  @override bool shouldRepaint(_) => false;
}

class ChartLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF5ab0f5)..strokeWidth = 1.5..style = PaintingStyle.stroke;
    final pts = [0.6, 0.5, 0.55, 0.3, 0.7, 0.2, 0.9, 0.4, 0.6, 0.5, 0.7, 0.45];
    final path = Path();
    for (int i = 0; i < pts.length; i++) {
      final x = i * size.width / (pts.length - 1);
      final y = size.height - pts[i] * size.height;
      if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
    }
    canvas.drawPath(path, p);
    final fill = Path()
      ..addPath(path, Offset.zero)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()
      ..color = const Color(0xFF3a7bd5).withOpacity(0.12)
      ..style = PaintingStyle.fill);
  }
  @override bool shouldRepaint(_) => false;
}

class MongoliaMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF1a3a8f)..style = PaintingStyle.fill;
    final pts = [
      [0.05, 0.4], [0.1, 0.2], [0.2, 0.1], [0.35, 0.05], [0.5, 0.08],
      [0.65, 0.1], [0.8, 0.15], [0.95, 0.3], [1.0, 0.5], [0.9, 0.7],
      [0.75, 0.85], [0.6, 0.9], [0.45, 0.95], [0.3, 0.85], [0.15, 0.75],
      [0.05, 0.6], [0.05, 0.4],
    ];
    final path = Path();
    path.moveTo(pts[0][0] * size.width, pts[0][1] * size.height);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i][0] * size.width, pts[i][1] * size.height);
    }
    path.close();
    canvas.drawPath(path, p);
  }
  @override bool shouldRepaint(_) => false;
}

class ViewfinderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    const len = 36.0; const r = 10.0;
    canvas.drawLine(const Offset(0, len), const Offset(0, r), p);
    canvas.drawLine(const Offset(r, 0), const Offset(len, 0), p);
    canvas.drawLine(Offset(size.width - len, 0), Offset(size.width - r, 0), p);
    canvas.drawLine(Offset(size.width, r), Offset(size.width, len), p);
    canvas.drawLine(Offset(0, size.height - len), Offset(0, size.height - r), p);
    canvas.drawLine(Offset(r, size.height), Offset(len, size.height), p);
    canvas.drawLine(Offset(size.width - len, size.height), Offset(size.width - r, size.height), p);
    canvas.drawLine(Offset(size.width, size.height - r), Offset(size.width, size.height - len), p);
  }
  @override bool shouldRepaint(_) => false;
}