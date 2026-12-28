import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  try {
    await DatabaseService.seedInitialDatabase();
    await DatabaseService.loadEventsAndFestivals();
  } catch (_) {
    // The app can still open if Firestore is temporarily unavailable.
  }

  runApp(const CampusConnectApp());
}

/* ============================================================
   COLORS
============================================================ */

const Color primaryPurple = Color(0xFF6C4AB6);
const Color darkPurple = Color(0xFF39245F);
const Color lightPurple = Color(0xFFF3EEFF);
const Color softPurple = Color(0xFFE9DFFF);
const Color accentPink = Color(0xFFD95C9F);
const Color backgroundColor = Color(0xFFF8F7FC);

/* ============================================================
   APP DATA
============================================================ */

class Festival {
  String name;
  String emoji;

  Festival({
    required this.name,
    required this.emoji,
  });
}

class EventModel {
  String id;
  String festival;
  String name;
  String emoji;
  String date;
  String time;
  String venue;
  String theme;
  int seats;
  String rules;
  String description;
  List<String> registrations;

  EventModel({
    required this.id,
    required this.festival,
    required this.name,
    required this.emoji,
    required this.date,
    required this.time,
    required this.venue,
    required this.theme,
    required this.seats,
    required this.rules,
    required this.description,
    List<String>? registrations,
  }) : registrations = registrations ?? [];
}

class StudentModel {
  String regNo;
  String name;
  String dob;
  String phone;
  String course;
  String email;
  String year;

  StudentModel({
    required this.regNo,
    required this.name,
    required this.dob,
    required this.phone,
    required this.course,
    required this.email,
    required this.year,
  });
}

class RegistrationModel {
  String id;
  String regNo;
  String eventId;
  String eventName;
  String festival;
  String studentName;
  String course;
  String year;
  String email;
  String phone;
  bool attendance;
  bool certificateApproved;

  RegistrationModel({
    required this.id,
    required this.regNo,
    required this.eventId,
    required this.eventName,
    required this.festival,
    required this.studentName,
    required this.course,
    required this.year,
    required this.email,
    required this.phone,
    this.attendance = false,
    this.certificateApproved = false,
  });
}

/* ============================================================
   GLOBAL APP STATE
============================================================ */

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._internal();

  AppState._internal();

  factory AppState() => instance;

  StudentModel student = StudentModel(
    regNo: 'U18HG24S0080',
    name: 'Shreedarshini T',
    dob: '09 December 2006',
    phone: '9876543210',
    course: 'BCA',
    email: 'student@campusconnect.com',
    year: '3rd Year',
  );

  String currentStudentDocId = '';

  String currentCoordinatorDocId = '';
  String currentCoordinatorName = '';
  String currentCoordinatorCourse = '';
  String currentCoordinatorPhone = '';
  String currentCoordinatorEmail = '';

  String currentAdminDocId = 'admin001';
  String currentAdminName = 'Marina B';
  String currentAdminCourse = 'BCA';
  String currentAdminPhone = '8884604333';
  String currentAdminEmail = 'annescollege@gmail.com';
  String currentAdminUsername = 'stannes';

  final List<Festival> festivals = [
    Festival(name: 'Kala', emoji: '🎨'),
    Festival(name: 'Tech Fest', emoji: '💻'),
    Festival(name: 'Annual Day', emoji: '🎓'),
    Festival(name: 'Sports Day', emoji: '🏆'),
    Festival(name: 'Department Fest', emoji: '🏫'),
  ];

  final List<EventModel> events = [
    EventModel(
      id: 'EV001',
      festival: 'Kala',
      name: 'Dance Competition',
      emoji: '🩰',
      date: '15 October 2026',
      time: '10:00 AM',
      venue: 'College Auditorium',
      theme: 'Indian Culture',
      seats: 50,
      rules: 'Participants must report 30 minutes before the event.',
      description: 'An energetic cultural dance competition.',
    ),
    EventModel(
      id: 'EV002',
      festival: 'Kala',
      name: 'Singing Competition',
      emoji: '🎤',
      date: '15 October 2026',
      time: '12:00 PM',
      venue: 'Music Hall',
      theme: 'Open Theme',
      seats: 40,
      rules: 'Each participant gets a maximum of 5 minutes.',
      description: 'Showcase your singing talent.',
    ),
    EventModel(
      id: 'EV003',
      festival: 'Kala',
      name: 'Drama',
      emoji: '🎭',
      date: '16 October 2026',
      time: '2:00 PM',
      venue: 'Main Auditorium',
      theme: 'Social Awareness',
      seats: 30,
      rules: 'Teams should arrive 45 minutes before the event.',
      description: 'A stage performance based on creativity and storytelling.',
    ),
    EventModel(
      id: 'EV004',
      festival: 'Tech Fest',
      name: 'Coding Challenge',
      emoji: '💻',
      date: '20 October 2026',
      time: '10:00 AM',
      venue: 'Computer Lab',
      theme: 'Programming',
      seats: 60,
      rules: 'Participants must carry their college ID.',
      description: 'Test your programming and problem-solving skills.',
    ),
    EventModel(
      id: 'EV005',
      festival: 'Tech Fest',
      name: 'Technical Quiz',
      emoji: '🧠',
      date: '20 October 2026',
      time: '1:00 PM',
      venue: 'Seminar Hall',
      theme: 'Technology',
      seats: 50,
      rules: 'No electronic devices are allowed during the quiz.',
      description: 'A technology-focused quiz competition.',
    ),
    EventModel(
      id: 'EV006',
      festival: 'Annual Day',
      name: 'Cultural Performance',
      emoji: '🎪',
      date: '25 October 2026',
      time: '5:00 PM',
      venue: 'Main Auditorium',
      theme: 'Celebration',
      seats: 100,
      rules: 'Participants should follow the coordinator instructions.',
      description: 'A special performance during the Annual Day.',
    ),
    EventModel(
      id: 'EV007',
      festival: 'Sports Day',
      name: '100 Metre Race',
      emoji: '🏃',
      date: '30 October 2026',
      time: '9:00 AM',
      venue: 'College Ground',
      theme: 'Athletics',
      seats: 40,
      rules: 'Participants must report to the ground 30 minutes early.',
      description: 'Track event for student athletes.',
    ),
    EventModel(
      id: 'EV008',
      festival: 'Sports Day',
      name: 'Throwball',
      emoji: '🏐',
      date: '30 October 2026',
      time: '11:00 AM',
      venue: 'College Ground',
      theme: 'Team Sport',
      seats: 50,
      rules: 'Players must follow the official game rules.',
      description: 'A team-based throwball competition.',
    ),
    EventModel(
      id: 'EV009',
      festival: 'Department Fest',
      name: 'Project Presentation',
      emoji: '📊',
      date: '05 November 2026',
      time: '10:00 AM',
      venue: 'Seminar Hall',
      theme: 'Innovation',
      seats: 35,
      rules: 'Participants must submit their project details before the event.',
      description: 'Present innovative academic and technical projects.',
    ),
    EventModel(
      id: 'EV010',
      festival: 'Department Fest',
      name: 'Poster Making',
      emoji: '🎨',
      date: '05 November 2026',
      time: '2:00 PM',
      venue: 'Department Block',
      theme: 'Creativity',
      seats: 45,
      rules: 'All materials should be arranged by the participant.',
      description: 'A creative poster making competition.',
    ),
  ];

  final List<RegistrationModel> registrations = [];

  final List<String> notifications = [
    'Welcome to CampusConnect.',
    'New events are available for registration.',
    'Check the event details before registering.',
  ];

  int registrationCounter = 1;

  void updateStudent({
    String? regNo,
    String? name,
    String? dob,
    String? phone,
    String? course,
    String? email,
    String? year,
  }) {
    student.regNo = regNo ?? student.regNo;
    student.name = name ?? student.name;
    student.dob = dob ?? student.dob;
    student.phone = phone ?? student.phone;
    student.course = course ?? student.course;
    student.email = email ?? student.email;
    student.year = year ?? student.year;
    notifyListeners();
  }

  EventModel? getEvent(String id) {
    try {
      return events.firstWhere((event) => event.id == id);
    } catch (_) {
      return null;
    }
  }

  List<EventModel> eventsForFestival(String festival) {
    return events.where((e) => e.festival == festival).toList();
  }

  List<RegistrationModel> registrationsForEvent(String eventId) {
    return registrations.where((r) => r.eventId == eventId).toList();
  }

  List<RegistrationModel> get studentRegistrations {
    return registrations.where((r) => r.studentName == student.name).toList();
  }

  List<RegistrationModel> get studentCertificates {
    return studentRegistrations
        .where((r) => r.certificateApproved)
        .toList();
  }

  bool isStudentRegistered(String eventId) {
    return registrations.any(
          (r) => r.eventId == eventId && r.studentName == student.name,
    );
  }

  RegistrationModel? getStudentRegistration(String eventId) {
    try {
      return registrations.firstWhere(
            (r) => r.eventId == eventId && r.studentName == student.name,
      );
    } catch (_) {
      return null;
    }
  }

  String registerStudent(EventModel event) {
    if (isStudentRegistered(event.id)) {
      return getStudentRegistration(event.id)!.id;
    }

    final registrationId =
        'CC${DateTime.now().millisecondsSinceEpoch}';

    registrationCounter++;

    final registration = RegistrationModel(
      id: registrationId,
      regNo: student.regNo,
      eventId: event.id,
      eventName: event.name,
      festival: event.festival,
      studentName: student.name,
      course: student.course,
      year: student.year,
      email: student.email,
      phone: student.phone,
    );

    registrations.add(registration);
    event.registrations.add(student.name);

    notifications.insert(
      0,
      'Registration successful for ${event.name}.',
    );

    notifyListeners();

    return registrationId;
  }

  void markAttendance(String registrationId) {
    final index = registrations.indexWhere(
          (r) => r.id == registrationId,
    );

    if (index != -1) {
      registrations[index].attendance = true;
      registrations[index].certificateApproved = true;

      notifications.insert(
        0,
        'Attendance marked for ${registrations[index].eventName}.',
      );

      notifyListeners();
    }
  }

  Future<void> addEvent(EventModel event) async {
    events.add(event);

    if (!festivals.any(
      (f) => f.name.toLowerCase() == event.festival.toLowerCase(),
    )) {
      festivals.add(Festival(name: event.festival, emoji: event.emoji));
      await DatabaseService.saveFestival(
        Festival(name: event.festival, emoji: event.emoji),
      );
    }

    notifications.insert(
      0,
      '${event.name} has been added.',
    );

    notifyListeners();
    await DatabaseService.saveEvent(event);
  }

  Future<void> updateEvent(EventModel updated) async {
    final index = events.indexWhere((e) => e.id == updated.id);

    if (index != -1) {
      // Keep track of the old festival so an orphaned festival can be
      // removed when the last event is moved to another festival.
      final oldFestival = events[index].festival.trim();
      events[index] = updated;

      if (!festivals.any(
        (f) => f.name.toLowerCase() == updated.festival.toLowerCase(),
      )) {
        final newFestival = Festival(
          name: updated.festival,
          emoji: updated.emoji,
        );
        festivals.add(newFestival);
        await DatabaseService.saveFestival(newFestival);
      }

      notifyListeners();
      await DatabaseService.saveEvent(updated);

      // If the event was moved away from its old festival and that festival
      // no longer has any events, remove the orphaned festival too.
      if (oldFestival.isNotEmpty &&
          oldFestival.toLowerCase() != updated.festival.trim().toLowerCase() &&
          !events.any(
            (e) => e.festival.trim().toLowerCase() == oldFestival.toLowerCase(),
          )) {
        festivals.removeWhere(
          (f) => f.name.trim().toLowerCase() == oldFestival.toLowerCase(),
        );
        await DatabaseService.deleteFestival(oldFestival);
        notifyListeners();
      }
    }
  }

  Future<void> deleteEvent(String eventId) async {
    // Remember the festival before deleting the event.
    final event = getEvent(eventId);
    final eventFestival = event?.festival.trim() ?? '';

    events.removeWhere((e) => e.id == eventId);
    registrations.removeWhere((r) => r.eventId == eventId);
    notifyListeners();

    await DatabaseService.deleteEvent(eventId);

    // When the deleted event was the last event under its festival,
    // automatically remove that festival from both the app and Firestore.
    if (eventFestival.isNotEmpty &&
        !events.any(
          (e) => e.festival.trim().toLowerCase() == eventFestival.toLowerCase(),
        )) {
      festivals.removeWhere(
        (f) => f.name.trim().toLowerCase() == eventFestival.toLowerCase(),
      );
      await DatabaseService.deleteFestival(eventFestival);
      notifyListeners();
    }
  }
}


/* ============================================================
   ANIMATED APP BACKGROUND
============================================================ */

class AnimatedAppBackground extends StatefulWidget {
  final Widget child;

  const AnimatedAppBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedAppBackground> createState() =>
      _AnimatedAppBackgroundState();
}

class _AnimatedAppBackgroundState extends State<AnimatedAppBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // Fixed star positions keep the galaxy stable while their opacity gently changes.
  final List<Offset> _stars = const [
    Offset(.04, .08), Offset(.12, .18), Offset(.21, .07), Offset(.31, .14),
    Offset(.42, .05), Offset(.54, .16), Offset(.66, .08), Offset(.78, .19),
    Offset(.91, .07), Offset(.15, .34), Offset(.27, .28), Offset(.39, .38),
    Offset(.51, .30), Offset(.63, .40), Offset(.74, .31), Offset(.86, .36),
    Offset(.96, .29), Offset(.06, .52), Offset(.18, .61), Offset(.30, .50),
    Offset(.44, .58), Offset(.56, .49), Offset(.69, .60), Offset(.81, .51),
    Offset(.93, .62), Offset(.10, .78), Offset(.24, .70), Offset(.36, .82),
    Offset(.49, .73), Offset(.62, .84), Offset(.75, .74), Offset(.88, .83),
    Offset(.97, .76), Offset(.05, .93), Offset(.19, .89), Offset(.33, .96),
    Offset(.47, .91), Offset(.59, .97), Offset(.72, .90), Offset(.84, .95),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _nebula({
    required double size,
    required Color color,
    required double left,
    required double top,
    required double dx,
    required double dy,
    required double phase,
  }) {
    final t = (_controller.value + phase) % 1.0;
    final movement = (0.5 - (0.5 - t).abs()) * 2;
    final x = left + dx * movement;
    final y = top + dy * movement;

    return Positioned(
      left: MediaQuery.of(context).size.width * x - size / 2,
      top: MediaQuery.of(context).size.height * y - size / 2,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withOpacity(.30),
                color.withOpacity(.13),
                color.withOpacity(.035),
                Colors.transparent,
              ],
              stops: const [0.0, .30, .62, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  Widget _star(int index, Size size) {
    final p = _stars[index];
    final wave = math.sin((_controller.value * math.pi * 2) + index * .83);
    final opacity = (.35 + ((wave + 1) / 2) * .65).clamp(.20, 1.0);
    final starSize = index % 7 == 0 ? 3.0 : (index % 3 == 0 ? 2.1 : 1.4);

    return Positioned(
      left: size.width * p.dx,
      top: size.height * p.dy,
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: starSize,
          height: starSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index % 5 == 0
                ? const Color(0xFFBDEBFF)
                : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(.55),
                blurRadius: index % 7 == 0 ? 7 : 3,
                spreadRadius: index % 7 == 0 ? 1 : 0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Deep black space base.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF010106),
                    Color(0xFF05020D),
                    Color(0xFF02030A),
                    Color(0xFF000005),
                  ],
                ),
              ),
            ),

            // Slow-moving galaxy / nebula glows.
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _nebula(
                      size: 430,
                      color: const Color(0xFF7A2CFF),
                      left: .10,
                      top: .18,
                      dx: .10,
                      dy: .08,
                      phase: .00,
                    ),
                    _nebula(
                      size: 500,
                      color: const Color(0xFFFF2FA8),
                      left: .88,
                      top: .20,
                      dx: -.10,
                      dy: .12,
                      phase: .24,
                    ),
                    _nebula(
                      size: 460,
                      color: const Color(0xFF1E72FF),
                      left: .18,
                      top: .82,
                      dx: .13,
                      dy: -.10,
                      phase: .48,
                    ),
                    _nebula(
                      size: 420,
                      color: const Color(0xFF00D9FF),
                      left: .88,
                      top: .78,
                      dx: -.12,
                      dy: -.09,
                      phase: .72,
                    ),
                    _nebula(
                      size: 360,
                      color: const Color(0xFF9B4DFF),
                      left: .52,
                      top: .50,
                      dx: -.06,
                      dy: .08,
                      phase: .58,
                    ),
                    ...List.generate(
                      _stars.length,
                      (index) => _star(index, size),
                    ),
                  ],
                );
              },
            ),

            // Very subtle dark overlay keeps text/cards readable.
            const ColoredBox(
              color: Color(0x22000000),
            ),

            widget.child,
          ],
        );
      },
    );
  }
}

/* ============================================================
   APP
============================================================ */

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState(),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CampusConnect',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.transparent,
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryPurple,
              brightness: Brightness.dark,
            ),
            fontFamily: 'Arial',
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xEFFFFFFF),
              elevation: 0,
              foregroundColor: Colors.black,
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: IconThemeData(color: Colors.black),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xCC05030D),
              indicatorColor: const Color(0xFF6D2CFF),
              labelTextStyle: MaterialStatePropertyAll(
                TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              iconTheme: MaterialStatePropertyAll(
                IconThemeData(color: Colors.white),
              ),
            ),
          ),
          builder: (context, child) {
            return AnimatedAppBackground(
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const WelcomePage(),
        );
      },
    );
  }
}

/* ============================================================
   WELCOME PAGE
============================================================ */

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    fadeAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ),
    );

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: FadeTransition(
            opacity: fadeAnimation,
            child: ScaleTransition(
              scale: scaleAnimation,
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 115,
                      height: 115,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.45),
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.school_rounded,
                          size: 62,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'CampusConnect',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Campus Cultural Event Management',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 55),
                    SizedBox(
                      width: 230,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primaryPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
  }
}

/* ============================================================
   LOGIN PAGE
============================================================ */

enum UserRole {
  student,
  coordinator,
  admin,
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  UserRole selectedRole = UserRole.student;

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your login details.')),
      );
      return;
    }

    try {
      QuerySnapshot<Map<String, dynamic>> result;

      switch (selectedRole) {
        case UserRole.student:
          result = await FirebaseFirestore.instance
              .collection('students')
              .where('regNo', isEqualTo: username)
              .where('dob', isEqualTo: password)
              .limit(1)
              .get();
          if (result.docs.isNotEmpty) {
            final doc = result.docs.first;
            final data = doc.data();
            AppState().currentStudentDocId = doc.id;
            AppState().updateStudent(
              regNo: data['regNo'] ?? username,
              name: data['name'] ?? '',
              dob: data['dob'] ?? '',
              phone: data['phone'] ?? '',
              course: data['course'] ?? '',
              email: data['email'] ?? '',
              year: data['year'] ?? '',
            );
            await DatabaseService.loadStudentRegistrations(data['regNo'] ?? username);
          }
          break;
        case UserRole.coordinator:
          result = await FirebaseFirestore.instance
              .collection('coordinators')
              .where('course', isEqualTo: username)
              .where('name', isEqualTo: password)
              .limit(1)
              .get();
          if (result.docs.isNotEmpty) {
            final doc = result.docs.first;
            final data = doc.data();
            final state = AppState();
            state.currentCoordinatorDocId = doc.id;
            state.currentCoordinatorName = (data['name'] ?? '').toString();
            state.currentCoordinatorCourse = (data['course'] ?? '').toString();
            state.currentCoordinatorPhone = (data['phone'] ?? '').toString();
            state.currentCoordinatorEmail = (data['email'] ?? '').toString();
          }
          break;
        case UserRole.admin:
          result = await FirebaseFirestore.instance
              .collection('admins')
              .where('collegeUsername', isEqualTo: username)
              .where('password', isEqualTo: password)
              .limit(1)
              .get();
          if (result.docs.isNotEmpty) {
            final doc = result.docs.first;
            final data = doc.data();
            final state = AppState();
            state.currentAdminDocId = doc.id;
            state.currentAdminName = (data['name'] ?? '').toString();
            state.currentAdminCourse = (data['course'] ?? '').toString();
            state.currentAdminPhone = (data['phone'] ?? '').toString();
            state.currentAdminEmail = (data['email'] ?? '').toString();
            state.currentAdminUsername = (data['collegeUsername'] ?? username).toString();
          }
          break;
      }

      if (result.docs.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid username or password.')),
        );
        return;
      }

      Widget page;
      switch (selectedRole) {
        case UserRole.student:
          page = const StudentDashboard();
          break;
        case UserRole.coordinator:
          page = const CoordinatorDashboard();
          break;
        case UserRole.admin:
          page = const AdminDashboard();
          break;
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => page),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to connect to database: $e')),
      );
    }
  }

  String roleName() {
    switch (selectedRole) {
      case UserRole.student:
        return 'Student';
      case UserRole.coordinator:
        return 'Coordinator';
      case UserRole.admin:
        return 'Admin';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  Container(
                    width: 75,
                    height: 75,
                    decoration: BoxDecoration(
                      color: lightPurple,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: primaryPurple,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Login as ${roleName()}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 28),

                  /* ROLE SELECTION */

                  Row(
                    children: [
                      Expanded(
                        child: RoleButton(
                          icon: Icons.school,
                          title: 'Student',
                          selected: selectedRole == UserRole.student,
                          onTap: () {
                            setState(() {
                              selectedRole = UserRole.student;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RoleButton(
                          icon: Icons.person_pin,
                          title: 'Coordinator',
                          selected:
                          selectedRole == UserRole.coordinator,
                          onTap: () {
                            setState(() {
                              selectedRole = UserRole.coordinator;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RoleButton(
                          icon: Icons.admin_panel_settings,
                          title: 'Admin',
                          selected: selectedRole == UserRole.admin,
                          onTap: () {
                            setState(() {
                              selectedRole = UserRole.admin;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  AppTextField(
                    controller: usernameController,
                    label: 'Username',
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 16),

                  AppTextField(
                    controller: passwordController,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: obscurePassword,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPurple,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Login as ${roleName()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ============================================================
   ROLE BUTTON
============================================================ */

class RoleButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const RoleButton({
    super.key,
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? primaryPurple : Colors.grey.shade300,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: primaryPurple,
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ============================================================
   COMMON TEXT FIELD
============================================================ */

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffix;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffix,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      cursorColor: Colors.black,
      obscureText: obscureText,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black),
        floatingLabelStyle: const TextStyle(color: Colors.black),
        prefixIcon: Icon(icon, color: Colors.black),
        suffixIcon: suffix == null
            ? null
            : IconTheme(
                data: const IconThemeData(color: Colors.black),
                child: suffix!,
              ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
      ),
    );
  }
}

/* ============================================================
   COMMON APP BAR
============================================================ */

PreferredSizeWidget commonAppBar(
    BuildContext context, {
      required String title,
      required VoidCallback onNotification,
      required VoidCallback onProfile,
    }) {
  return AppBar(
    title: Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: darkPurple,
      ),
    ),
    actions: [
      IconButton(
        onPressed: onNotification,
        icon: const Icon(Icons.notifications_none_rounded),
      ),
      IconButton(
        onPressed: onProfile,
        icon: const Icon(Icons.account_circle_outlined),
      ),
      const SizedBox(width: 8),
    ],
  );
}

/* ============================================================
   STUDENT DASHBOARD
============================================================ */

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int currentIndex = 0;
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const StudentProfilePage(),
      ),
    );
  }

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsPage(role: 'Student'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      StudentHome(
        searchController: searchController,
      ),
      const StudentQrPassPage(),
      const StudentCertificatesPage(),
      ChatbotPage(
        role: 'Student',
        showBackButton: true,
        onBack: () {
          setState(() {
            currentIndex = 0;
          });
        },
      ),
      const StudentProfilePage(),
    ];

    return Scaffold(
      appBar: commonAppBar(
        context,
        title: 'CampusConnect',
        onNotification: openNotifications,
        onProfile: openProfile,
      ),
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        indicatorColor: softPurple,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2),
            label: 'QR Pass',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium),
            label: 'Certificates',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'AI Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   STUDENT HOME
============================================================ */

class StudentHome extends StatefulWidget {
  final TextEditingController searchController;

  const StudentHome({
    super.key,
    required this.searchController,
  });

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    final filteredFestivals = state.festivals.where((festival) {
      return festival.name.toLowerCase().contains(
        search.toLowerCase(),
      );
    }).toList();

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 5, 18, 30),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      primaryPurple,
                      accentPink,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hello 👋',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.student.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Explore campus events',
                            style: TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.celebration,
                      color: Colors.white,
                      size: 52,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: widget.searchController,
                onChanged: (value) {
                  setState(() {
                    search = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search festivals or events',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const SectionTitle(
                title: 'Festivals',
                subtitle: 'Explore and participate',
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredFestivals.length,
                  itemBuilder: (context, index) {
                    final festival = filteredFestivals[index];

                    return FestivalCard(
                      festival: festival,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventListPage(
                              festival: festival.name,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              const SectionTitle(
                title: 'My QR Passes',
                subtitle: 'Your event registrations',
              ),

              const SizedBox(height: 12),

              if (state.studentRegistrations.isEmpty)
                const EmptyCard(
                  icon: Icons.qr_code_2,
                  text: 'No QR passes yet',
                )
              else
                ...state.studentRegistrations.map(
                      (registration) => RegistrationMiniCard(
                    registration: registration,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QrPassPage(
                            registration: registration,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 20),

              const SectionTitle(
                title: 'My Certificates',
                subtitle: 'Certificates from your participation',
              ),

              const SizedBox(height: 12),

              if (state.studentCertificates.isEmpty)
                const EmptyCard(
                  icon: Icons.workspace_premium_outlined,
                  text: 'No certificates available',
                )
              else
                ...state.studentCertificates.map(
                      (certificate) => CertificateMiniCard(
                    registration: certificate,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CertificatePage(
                            registration: certificate,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 20),

              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChatbotPage(
                        role: 'Student',
                        showBackButton: true,
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: softPurple,
                    ),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: lightPurple,
                        child: Icon(
                          Icons.smart_toy,
                          color: primaryPurple,
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CampusConnect AI',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Ask about events, registration, QR passes and certificates.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: primaryPurple,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/* ============================================================
   FESTIVAL CARD
============================================================ */

class FestivalCard extends StatelessWidget {
  final Festival festival;
  final VoidCallback onTap;

  const FestivalCard({
    super.key,
    required this.festival,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 125,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              festival.emoji,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(height: 8),
            Text(
              festival.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ============================================================
   EVENT LIST
============================================================ */

class EventListPage extends StatelessWidget {
  final String festival;

  const EventListPage({
    super.key,
    required this.festival,
  });

  @override
  Widget build(BuildContext context) {
    final events = AppState().eventsForFestival(festival);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          festival,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: events.isEmpty
          ? const Center(
        child: Text('No events available.'),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: events.length,
        itemBuilder: (context, index) {
          return EventCard(
            event: events[index],
            showManagement: false,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventDetailsPage(
                    event: events[index],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/* ============================================================
   EVENT CARD
============================================================ */

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  final bool showManagement;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onStudents;

  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    required this.showManagement,
    this.onEdit,
    this.onDelete,
    this.onStudents,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    event.emoji,
                    style: const TextStyle(fontSize: 31),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: darkPurple,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      event.festival,
                      style: const TextStyle(
                        color: primaryPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          InfoLine(
            icon: Icons.calendar_month_outlined,
            text: event.date,
          ),
          InfoLine(
            icon: Icons.access_time_outlined,
            text: event.time,
          ),
          InfoLine(
            icon: Icons.location_on_outlined,
            text: event.venue,
          ),
          InfoLine(
            icon: Icons.event_seat_outlined,
            text: '${event.seats} seats',
          ),

          if (showManagement) ...[
            const SizedBox(height: 10),
            FutureBuilder<int>(
              future: DatabaseService.registrationCountForEvent(event.id),
              builder: (context, snapshot) {
                final count = snapshot.data ?? event.registrations.length;
                return Text(
                  '$count students registered',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: accentPink,
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 15),

          if (!showManagement)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text('View Event'),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onStudents,
                  icon: const Icon(Icons.people_outline),
                  label: const Text('Students'),
                ),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/* ============================================================
   EVENT DETAILS
============================================================ */

class EventDetailsPage extends StatelessWidget {
  final EventModel event;

  const EventDetailsPage({
    super.key,
    required this.event,
  });

  Future<int> _registeredCount() async {
    return DatabaseService.registrationCountForEvent(event.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final alreadyRegistered = state.isStudentRegistered(event.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Event Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  primaryPurple,
                  accentPink,
                ],
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              children: [
                Text(
                  event.emoji,
                  style: const TextStyle(fontSize: 60),
                ),
                const SizedBox(height: 12),
                Text(
                  event.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.festival,
                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          DetailBox(
            title: 'Event Information',
            children: [
              InfoLine(
                icon: Icons.calendar_month,
                text: event.date,
              ),
              InfoLine(
                icon: Icons.access_time,
                text: event.time,
              ),
              InfoLine(
                icon: Icons.location_on,
                text: event.venue,
              ),
              InfoLine(
                icon: Icons.palette_outlined,
                text: 'Theme: ${event.theme}',
              ),
              FutureBuilder<int>(
                future: _registeredCount(),
                builder: (context, snapshot) {
                  final registered = snapshot.data ?? event.registrations.length;
                  final remaining = (event.seats - registered).clamp(0, event.seats);
                  return InfoLine(
                    icon: Icons.event_seat,
                    text: '$remaining of ${event.seats} seats remaining',
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 15),

          DetailBox(
            title: 'About the Event',
            children: [
              Text(
                event.description,
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          DetailBox(
            title: 'Rules & Regulations',
            children: [
              Text(
                event.rules,
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          FutureBuilder<int>(
            future: _registeredCount(),
            builder: (context, snapshot) {
              final registered = snapshot.data ?? event.registrations.length;
              final full = registered >= event.seats;
              final disabled = alreadyRegistered || full;

              return SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: disabled
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegistrationPage(
                                event: event,
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    alreadyRegistered
                        ? 'Already Registered'
                        : full
                            ? 'Event Full'
                            : 'Register Now',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   REGISTRATION PAGE
============================================================ */

class RegistrationPage extends StatefulWidget {
  final EventModel event;

  const RegistrationPage({
    super.key,
    required this.event,
  });

  @override
  State<RegistrationPage> createState() =>
      _RegistrationPageState();
}

class _RegistrationPageState
    extends State<RegistrationPage> {
  late TextEditingController name;
  late TextEditingController course;
  late TextEditingController year;
  late TextEditingController email;
  late TextEditingController phone;

  bool agree = false;

  @override
  void initState() {
    super.initState();

    final student = AppState().student;

    name = TextEditingController(text: student.name);
    course = TextEditingController(text: student.course);
    year = TextEditingController(text: student.year);
    email = TextEditingController(text: student.email);
    phone = TextEditingController(text: student.phone);
  }

  @override
  void dispose() {
    name.dispose();
    course.dispose();
    year.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> register() async {
    if (name.text.trim().isEmpty ||
        course.text.trim().isEmpty ||
        year.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields.'),
        ),
      );
      return;
    }

    if (!agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please accept the rules and regulations.',
          ),
        ),
      );
      return;
    }

    final state = AppState();

    state.updateStudent(
      name: name.text,
      course: course.text,
      year: year.text,
      email: email.text,
      phone: phone.text,
    );

    // Prevent registrations beyond the event seat capacity.
    final registeredCount =
        await DatabaseService.registrationCountForEvent(widget.event.id);
    if (registeredCount >= widget.event.seats) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This event is full. No more registrations are available.'),
        ),
      );
      return;
    }

    final id = state.registerStudent(widget.event);

    final registration =
    state.registrations.firstWhere((r) => r.id == id);

    try {
      await DatabaseService.saveRegistration(registration);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RegistrationSuccessPage(
            registration: registration,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppState().registrations.removeWhere((r) => r.id == registration.id);
      widget.event.registrations.remove(registration.studentName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration could not be saved: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Event Registration',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DetailBox(
            title: widget.event.name,
            children: [
              InfoLine(
                icon: Icons.celebration,
                text: widget.event.festival,
              ),
              InfoLine(
                icon: Icons.calendar_month,
                text: widget.event.date,
              ),
              InfoLine(
                icon: Icons.access_time,
                text: widget.event.time,
              ),
              InfoLine(
                icon: Icons.location_on,
                text: widget.event.venue,
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Rules & Regulations',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              widget.event.rules,
              style: const TextStyle(
                color: Colors.black,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Student Details',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),

          const SizedBox(height: 12),

          AppTextField(
            controller: name,
            label: 'Name',
            icon: Icons.person_outline,
          ),

          const SizedBox(height: 14),

          AppTextField(
            controller: course,
            label: 'Course',
            icon: Icons.school_outlined,
          ),

          const SizedBox(height: 14),

          AppTextField(
            controller: year,
            label: 'Year',
            icon: Icons.calendar_today_outlined,
          ),

          const SizedBox(height: 14),

          AppTextField(
            controller: email,
            label: 'Email',
            icon: Icons.email_outlined,
          ),

          const SizedBox(height: 14),

          AppTextField(
            controller: phone,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
          ),

          const SizedBox(height: 15),

          CheckboxListTile(
            value: agree,
            onChanged: (value) {
              setState(() {
                agree = value ?? false;
              });
            },
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'I agree to the rules and regulations of this event.',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: register,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Register Now',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   REGISTRATION SUCCESS
============================================================ */

class RegistrationSuccessPage extends StatelessWidget {
  final RegistrationModel registration;

  const RegistrationSuccessPage({
    super.key,
    required this.registration,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 95,
                height: 95,
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F7EA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 60,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Registration Successful',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                registration.eventName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Registration ID: ${registration.id}',
                style: const TextStyle(
                  color: primaryPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QrPassPage(
                          registration: registration,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('View QR Pass'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ============================================================
   QR PASS PAGE
============================================================ */

class QrPassPage extends StatelessWidget {
  final RegistrationModel registration;

  const QrPassPage({
    super.key,
    required this.registration,
  });

  String qrData() {
    return [
      'CampusConnect',
      'Registration:${registration.id}',
      'RegNo:${registration.regNo}',
      'Student:${registration.studentName}',
      'Event:${registration.eventName}',
      'Festival:${registration.festival}',
    ].join('|');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'QR Pass',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    primaryPurple,
                    accentPink,
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.confirmation_number_outlined,
                    color: Colors.white,
                    size: 45,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'CampusConnect',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Event QR Pass',
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: qrData(),
                    version: QrVersions.auto,
                    size: 230,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    registration.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: primaryPurple,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            DetailBox(
              title: 'Registration Details',
              children: [
                InfoLine(
                  icon: Icons.person_outline,
                  text: registration.studentName,
                ),
                InfoLine(
                  icon: Icons.celebration_outlined,
                  text: registration.festival,
                ),
                InfoLine(
                  icon: Icons.event_outlined,
                  text: registration.eventName,
                ),
                InfoLine(
                  icon: Icons.school_outlined,
                  text: registration.course,
                ),
                InfoLine(
                  icon: Icons.calendar_today_outlined,
                  text: registration.year,
                ),
                InfoLine(
                  icon: Icons.verified_outlined,
                  text: registration.attendance
                      ? 'Attendance: Present'
                      : 'Attendance: Pending',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/* ============================================================
   STUDENT QR PASSES
============================================================ */

class StudentQrPassPage extends StatelessWidget {
  const StudentQrPassPage({super.key});

  @override
  Widget build(BuildContext context) {
    final registrations = AppState().studentRegistrations;

    return registrations.isEmpty
        ? const Center(
      child: EmptyCard(
        icon: Icons.qr_code_2,
        text: 'No QR passes yet',
      ),
    )
        : ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageHeading(
          title: 'My QR Passes',
          subtitle: 'Access your event passes',
        ),
        const SizedBox(height: 15),
        ...registrations.map(
              (registration) => RegistrationMiniCard(
            registration: registration,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QrPassPage(
                    registration: registration,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/* ============================================================
   CERTIFICATES
============================================================ */

class StudentCertificatesPage extends StatelessWidget {
  const StudentCertificatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final certificates = AppState().studentCertificates;

    return certificates.isEmpty
        ? const Center(
      child: EmptyCard(
        icon: Icons.workspace_premium_outlined,
        text: 'No certificates available',
      ),
    )
        : ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageHeading(
          title: 'My Certificates',
          subtitle: 'Your participation certificates',
        ),
        const SizedBox(height: 15),
        ...certificates.map(
              (certificate) => CertificateMiniCard(
            registration: certificate,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CertificatePage(
                    registration: certificate,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class CertificatePage extends StatelessWidget {
  final RegistrationModel registration;

  const CertificatePage({
    super.key,
    required this.registration,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Certificate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: primaryPurple,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.workspace_premium,
                  color: primaryPurple,
                  size: 65,
                ),
                const SizedBox(height: 12),
                const Text(
                  'CERTIFICATE OF PARTICIPATION',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'This certificate is proudly presented to',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  registration.studentName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: primaryPurple,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'for participating in',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  registration.eventName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  registration.festival,
                  style: const TextStyle(
                    color: accentPink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 35),
                const Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Coordinator',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 25),
                        Text(
                          '____________',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'CampusConnect',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 25),
                        Text(
                          '____________',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ============================================================
   PROFILE
============================================================ */

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  late TextEditingController name;
  late TextEditingController dob;
  late TextEditingController phone;
  late TextEditingController course;
  late TextEditingController email;
  late TextEditingController year;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final s = AppState().student;
    name = TextEditingController(text: s.name);
    dob = TextEditingController(text: s.dob);
    phone = TextEditingController(text: s.phone);
    course = TextEditingController(text: s.course);
    email = TextEditingController(text: s.email);
    year = TextEditingController(text: s.year);
  }

  @override
  void dispose() {
    name.dispose();
    dob.dispose();
    phone.dispose();
    course.dispose();
    email.dispose();
    year.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    setState(() => saving = true);
    final state = AppState();
    state.updateStudent(
      name: name.text.trim(),
      dob: dob.text.trim(),
      phone: phone.text.trim(),
      course: course.text.trim(),
      email: email.text.trim(),
      year: year.text.trim(),
    );
    try {
      await DatabaseService.saveCurrentStudentProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save profile: $e')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 48,
            backgroundColor: softPurple,
            child: Icon(Icons.person, size: 55, color: primaryPurple),
          ),
          const SizedBox(height: 25),
          ProfileEditField(label: 'Name', controller: name, icon: Icons.person_outline),
          ProfileEditField(label: 'Date of Birth', controller: dob, icon: Icons.cake_outlined),
          ProfileEditField(label: 'Phone Number', controller: phone, icon: Icons.phone_outlined),
          ProfileEditField(label: 'Course', controller: course, icon: Icons.school_outlined),
          ProfileEditField(label: 'Email', controller: email, icon: Icons.email_outlined),
          ProfileEditField(label: 'Year', controller: year, icon: Icons.calendar_today_outlined),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: saving ? null : save,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.black,
              ),
              icon: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Icon(Icons.save, color: Colors.black),
              label: Text(saving ? 'Saving...' : 'Save Changes', style: const TextStyle(color: Colors.black)),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ComposeBroadcastPage(
                      targetRole: 'coordinator',
                      title: 'Message Coordinator',
                      buttonLabel: 'Send Message',
                      messageType: 'message',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentPink,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.message_outlined),
              label: const Text(
                'Message Coordinator',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: logout,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              icon: const Icon(Icons.logout, color: Colors.black),
              label: const Text('Logout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   PROFILE EDIT FIELD
============================================================ */

class ProfileEditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;

  const ProfileEditField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        cursorColor: Colors.black,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          floatingLabelStyle: const TextStyle(color: Colors.black),
          prefixIcon: Icon(icon, color: Colors.black),
          suffixIcon: const Icon(Icons.edit_outlined, size: 19, color: Colors.black),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.black12)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: primaryPurple, width: 2)),
        ),
      ),
    );
  }
}

/* ============================================================
   BROADCAST / MESSAGE COMPOSER
============================================================ */

class ComposeBroadcastPage extends StatefulWidget {
  final String targetRole;
  final String title;
  final String buttonLabel;
  final String messageType;

  const ComposeBroadcastPage({
    super.key,
    required this.targetRole,
    required this.title,
    required this.buttonLabel,
    required this.messageType,
  });

  @override
  State<ComposeBroadcastPage> createState() => _ComposeBroadcastPageState();
}

class _ComposeBroadcastPageState extends State<ComposeBroadcastPage> {
  final controller = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final value = controller.text.trim();
    if (value.isEmpty || sending) return;

    setState(() => sending = true);
    final state = AppState();

    String senderRole = 'CampusConnect';
    String senderName = 'CampusConnect';

    if (widget.targetRole == 'student') {
      senderRole = 'Coordinator';
      senderName = state.currentCoordinatorName.isEmpty
          ? 'Coordinator'
          : state.currentCoordinatorName;
    } else if (widget.targetRole == 'coordinator') {
      if (widget.messageType == 'message') {
        senderRole = 'Student';
        senderName = state.student.name;
      } else {
        senderRole = 'Admin';
        senderName = state.currentAdminName;
      }
    }

    try {
      final collection =
          widget.messageType == 'message' ? 'messages' : 'notifications';

      await DatabaseService.db.collection(collection).add({
        'message': value,
        'targetRole': widget.targetRole,
        'targetId': 'all',
        'senderRole': senderRole,
        'senderName': senderName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.targetRole == 'student'
                ? 'Message sent to all students.'
                : widget.messageType == 'message'
                    ? 'Message sent to coordinators.'
                    : 'Notification sent to all coordinators.',
          ),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to send: $e')),
      );
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipient = widget.targetRole == 'student'
        ? 'All Students'
        : 'All Coordinators';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Recipient: $recipient',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: controller,
            maxLines: 7,
            style: const TextStyle(color: Colors.black),
            cursorColor: Colors.black,
            decoration: InputDecoration(
              labelText: widget.messageType == 'message'
                  ? 'Message'
                  : 'Notification',
              labelStyle: const TextStyle(color: Colors.black),
              alignLabelWithHint: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: sending ? null : send,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
              icon: sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
              label: Text(
                sending ? 'Sending...' : widget.buttonLabel,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   NOTIFICATIONS
============================================================ */

class NotificationsPage extends StatefulWidget {
  final String role;

  const NotificationsPage({
    super.key,
    required this.role,
  });

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool loading = true;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<void> loadItems() async {
    final state = AppState();
    final local = state.notifications
        .map((message) => {
              'message': message,
              'senderRole': 'CampusConnect',
              'type': 'notification',
            })
        .toList();

    try {
      final targetRole = widget.role.toLowerCase();
      final snapshot = await DatabaseService.db
          .collection('notifications')
          .where('targetRole', whereIn: [targetRole, 'all'])
          .get();

      final loaded = snapshot.docs.map((doc) {
        final data = doc.data();
        return <String, dynamic>{
          'message': (data['message'] ?? '').toString(),
          'senderRole': (data['senderRole'] ?? 'CampusConnect').toString(),
          'type': 'notification',
        };
      }).toList();

      if (widget.role == 'Coordinator') {
        final messagesSnapshot = await DatabaseService.db
            .collection('messages')
            .where('targetRole', isEqualTo: targetRole)
            .get();

        loaded.addAll(messagesSnapshot.docs.map((doc) {
          final data = doc.data();
          return <String, dynamic>{
            'message': 'Message from ${(data['senderName'] ?? 'Student').toString()}:\n${(data['message'] ?? '').toString()}',
            'senderRole': 'Student',
            'type': 'message',
          };
        }));
      }

      if (!mounted) return;
      setState(() {
        items = [...loaded, ...local];
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        items = local;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text('No notifications'))
              : RefreshIndicator(
                  onRefresh: loadItems,
                  child: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: lightPurple,
                  child: Icon(
                    Icons.notifications_none,
                    color: primaryPurple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    items[index]['message'].toString(),
                    style: const TextStyle(
                      color: Colors.black,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
                ),
    );
  }
}

/* ============================================================
   CHATBOT
============================================================ */

class ChatbotPage extends StatefulWidget {
  final String role;
  final bool showBackButton;
  final VoidCallback? onBack;

  const ChatbotPage({
    super.key,
    required this.role,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final controller = TextEditingController();
  final scrollController = ScrollController();
  final List<Map<String, String>> messages = [];

  final studentQuestions = [
    'Show me all festivals',
    'List all events',
    'What events are there in Kala?',
    'What events are there in Tech Fest?',
    'Tell me the details of Dance Competition',
    'How can I register for an event?',
    'Show my registrations',
    'Where can I find my QR pass?',
    'Has my attendance been marked?',
    'Do I have any certificates?',
    'What are the rules for the event?',
    'How can I update my profile?',
    'Show my notifications',
  ];

  final coordinatorQuestions = [
    'Show all festivals',
    'List all events',
    'Show Kala events',
    'How many students registered for Dance Competition?',
    'Show students registered for an event',
    'How do I add an event?',
    'How do I edit an event?',
    'How do I delete an event?',
    'How do I mark attendance?',
    'How does QR scanning work?',
    'How do certificates get approved?',
    'Show the participation report',
    'How many students registered in total?',
  ];

  final adminQuestions = [
    'Show all festivals',
    'List all events',
    'Show Kala events',
    'Show all registrations',
    'Show registered students',
    'How can I manage events?',
    'How can I add an event?',
    'How can I edit an event?',
    'How can I delete an event?',
    'How can I manage students?',
    'How can I manage coordinators?',
    'Show the participation report',
    'How many students registered in total?',
  ];

  List<String> get questions {
    if (widget.role == 'Student') return studentQuestions;
    if (widget.role == 'Coordinator') return coordinatorQuestions;
    return adminQuestions;
  }

  String _clean(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _hasAny(String q, List<String> words) {
    return words.any(q.contains);
  }

  EventModel? _findEvent(String q) {
    final state = AppState();
    for (final event in state.events) {
      final eventName = _clean(event.name);
      if (q.contains(eventName)) return event;

      final words = eventName
          .split(' ')
          .where((word) => word.length > 3)
          .toList();

      if (words.isNotEmpty &&
          words.where((word) => q.contains(word)).length >=
              (words.length >= 2 ? 2 : 1)) {
        return event;
      }
    }
    return null;
  }

  String _festivalEvents(String festival) {
    final events = AppState().eventsForFestival(festival);
    if (events.isEmpty) return 'There are no events available for $festival yet.';

    final lines = events.map((event) {
      final registered = event.registrations.length;
      return '${event.emoji} ${event.name}\n'
          '   📅 ${event.date} • ${event.time}\n'
          '   📍 ${event.venue}\n'
          '   🎟️ ${event.seats} seats • $registered registered';
    }).join('\n\n');

    return 'Events in $festival:\n\n$lines';
  }

  String _allEvents() {
    final state = AppState();
    final grouped = <String, List<EventModel>>{};

    for (final event in state.events) {
      grouped.putIfAbsent(event.festival, () => []).add(event);
    }

    final buffer = StringBuffer('Here are the available events:\n\n');

    for (final festival in state.festivals) {
      final list = grouped[festival.name] ?? [];
      if (list.isEmpty) continue;

      buffer.writeln('${festival.emoji} ${festival.name}');
      for (final event in list) {
        buffer.writeln(
          '  ${event.emoji} ${event.name} • ${event.date} • ${event.time}',
        );
      }
      buffer.writeln();
    }

    return buffer.toString().trim();
  }

  String _eventDetails(EventModel event) {
    return '${event.emoji} ${event.name}\n\n'
        '🎉 Festival: ${event.festival}\n'
        '📅 Date: ${event.date}\n'
        '⏰ Time: ${event.time}\n'
        '📍 Venue: ${event.venue}\n'
        '🎨 Theme: ${event.theme}\n'
        '🎟️ Seats: ${event.seats}\n'
        '👥 Registered: ${event.registrations.length}\n\n'
        '📋 Rules & Regulations:\n${event.rules}\n\n'
        'ℹ️ ${event.description}';
  }

  String _studentAnswer(String q) {
    final state = AppState();
    final event = _findEvent(q);

    if (_hasAny(q, ['hello', 'hi', 'hey', 'good morning', 'good evening'])) {
      return 'Hello ${state.student.name}! 👋 I am CampusConnect AI. Ask me about festivals, events, registration, QR passes, attendance, certificates, profile or notifications.';
    }

    if (_hasAny(q, ['thank', 'thanks'])) {
      return 'You are welcome! 💜 I am here whenever you need help with CampusConnect.';
    }

    if (_hasAny(q, ['festival', 'festivals'])) {
      final names = state.festivals
          .map((festival) => '${festival.emoji} ${festival.name}')
          .join('\n');
      if (_hasAny(q, ['event', 'events', 'list', 'available']) &&
          q.contains('festival')) {
        return 'The CampusConnect festivals are:\n\n$names\n\nAsk me “list all events” to see the events too.';
      }
      for (final festival in state.festivals) {
        if (q.contains(_clean(festival.name))) {
          return _festivalEvents(festival.name);
        }
      }
      return 'The CampusConnect festivals are:\n\n$names';
    }

    if (_hasAny(q, ['all event', 'list event', 'show event', 'available event'])) {
      return _allEvents();
    }

    if (event != null &&
        _hasAny(q, ['detail', 'information', 'when', 'where', 'time',
          'date', 'venue', 'rule', 'theme', 'seat', 'about'])) {
      return _eventDetails(event);
    }

    for (final festival in state.festivals) {
      if (q.contains(_clean(festival.name)) &&
          _hasAny(q, ['event', 'events', 'what', 'list', 'show'])) {
        return _festivalEvents(festival.name);
      }
    }

    if (_hasAny(q, ['register', 'registration', 'participate', 'join'])) {
      if (event != null) {
        if (state.isStudentRegistered(event.id)) {
          return 'You are already registered for ${event.name}. Your registration ID is ${state.getStudentRegistration(event.id)!.id}. You can find the QR pass under My QR Passes.';
        }
        return 'To register for ${event.name}, open the event, review the rules and press Register Now. Complete your details and accept the rules. After successful registration, your QR pass is generated automatically.';
      }
      return 'To register, open a festival → choose an event → View Event → Register Now. Complete your name, course, year, email and phone number, accept the rules, and submit.';
    }

    if (_hasAny(q, ['my registration', 'my registrations', 'registered event',
      'what did i register', 'events i registered'])) {
      final regs = state.studentRegistrations;
      if (regs.isEmpty) return 'You do not have any event registrations yet.';
      return 'Your registrations:\n\n${regs.map((r) => '🎟️ ${r.eventName}\n   ${r.festival} • ${r.id}').join('\n\n')}';
    }

    if (_hasAny(q, ['qr', 'pass', 'ticket'])) {
      final regs = state.studentRegistrations;
      if (regs.isEmpty) return 'You do not have a QR pass yet. Register for an event first.';
      return 'Your QR passes are available under My QR Passes in the Student Dashboard.\n\nRegistered passes:\n${regs.map((r) => '• ${r.eventName} — ${r.id}').join('\n')}\n\nOpen any registration to view its QR code.';
    }

    if (_hasAny(q, ['certificate', 'certificates'])) {
      final certificates = state.studentCertificates;
      if (certificates.isEmpty) {
        final pending = state.studentRegistrations
            .where((r) => !r.certificateApproved)
            .toList();
        if (pending.isEmpty) {
          return 'You do not have any certificates yet. Participate in an event and have your attendance marked by the coordinator.';
        }
        return 'No certificates are available yet. Your registered event attendance must be marked first.\n\nPending events:\n${pending.map((r) => '• ${r.eventName}').join('\n')}';
      }
      return 'Your available certificates:\n\n${certificates.map((r) => '🏆 ${r.eventName} — Approved').join('\n')}';
    }

    if (_hasAny(q, ['attendance', 'attended', 'present'])) {
      final regs = state.studentRegistrations;
      if (regs.isEmpty) return 'You have no registrations, so there is no attendance record yet.';
      return 'Your attendance status:\n\n${regs.map((r) => '${r.attendance ? '✅' : '⏳'} ${r.eventName} — ${r.attendance ? 'Attendance marked' : 'Not marked yet'}').join('\n')}';
    }

    if (_hasAny(q, ['profile', 'dob', 'phone', 'email', 'course', 'year',
      'name', 'update', 'edit'])) {
      return 'Your profile:\n\n'
          '👤 ${state.student.name}\n'
          '🎂 ${state.student.dob}\n'
          '📞 ${state.student.phone}\n'
          '🎓 ${state.student.course} • ${state.student.year}\n'
          '✉️ ${state.student.email}\n\n'
          'You can edit these details from Profile in the Student Dashboard.';
    }

    if (_hasAny(q, ['notification', 'notifications', 'alert'])) {
      if (state.notifications.isEmpty) return 'You have no notifications.';
      return 'Your latest notifications:\n\n${state.notifications.map((n) => '🔔 $n').join('\n')}';
    }

    if (_hasAny(q, ['help', 'what can you do', 'who are you'])) {
      return 'I can help you with:\n\n'
          '🎉 Festivals and events\n'
          '📝 Registration\n'
          '🎟️ QR passes\n'
          '📋 Event rules and details\n'
          '✅ Attendance\n'
          '🏆 Certificates\n'
          '👤 Profile information\n'
          '🔔 Notifications\n\n'
          'You can ask your question naturally, for example: “What events are there in Tech Fest?”';
    }

    return 'I could not find that information yet. Try asking about an event name, festival, registration, QR pass, attendance, certificate, profile or notification. You can also ask “list all events”.';
  }

  String _managementSummary() {
    final state = AppState();
    final totalRegistrations = state.registrations.length;
    final totalAttendance =
        state.registrations.where((r) => r.attendance).length;
    return '📊 CampusConnect summary\n\n'
        '🎉 Festivals: ${state.festivals.length}\n'
        '🎪 Events: ${state.events.length}\n'
        '👥 Registrations: $totalRegistrations\n'
        '✅ Attendance marked: $totalAttendance\n'
        '🏆 Certificates approved: ${state.registrations.where((r) => r.certificateApproved).length}';
  }

  String _coordinatorAnswer(String q) {
    final state = AppState();
    final event = _findEvent(q);

    if (_hasAny(q, ['hello', 'hi', 'hey'])) {
      return 'Hello! 👋 I am the Coordinator CampusConnect AI assistant. Ask me about events, registrations, students, attendance, certificates or reports.';
    }

    if (_hasAny(q, ['festival', 'festivals'])) {
      for (final festival in state.festivals) {
        if (q.contains(_clean(festival.name))) {
          return _festivalEvents(festival.name);
        }
      }
      return 'Festivals:\n\n${state.festivals.map((f) => '${f.emoji} ${f.name}').join('\n')}';
    }

    if (_hasAny(q, ['all event', 'list event', 'show event'])) {
      return _allEvents();
    }

    if (event != null &&
        _hasAny(q, ['detail', 'information', 'when', 'where', 'time',
          'date', 'venue', 'rule', 'theme', 'seat', 'about'])) {
      return _eventDetails(event);
    }

    if (event != null &&
        _hasAny(q, ['student', 'students', 'registered', 'registration',
          'participant', 'participants', 'how many'])) {
      final regs = state.registrationsForEvent(event.id);
      if (regs.isEmpty) return 'No students are registered for ${event.name} yet.';
      return 'Students registered for ${event.name} (${regs.length}):\n\n'
          '${regs.map((r) => '👤 ${r.studentName}\n   ${r.course} • ${r.year}\n   📞 ${r.phone} • ✉️ ${r.email}\n   ${r.attendance ? '✅ Attendance marked' : '⏳ Attendance pending'}').join('\n\n')}';
    }

    if (_hasAny(q, ['student', 'students', 'registered', 'registration'])) {
      final regs = state.registrations;
      if (regs.isEmpty) return 'There are no registrations yet.';
      return 'Current registrations (${regs.length}):\n\n${regs.map((r) => '👤 ${r.studentName} — ${r.eventName} — ${r.id}').join('\n')}';
    }

    if (_hasAny(q, ['attendance', 'scan', 'qr'])) {
      return 'To mark attendance, open the Coordinator Dashboard and use Scan QR Pass. Scan the student QR code. The matching registration is marked attended automatically, and the certificate is approved automatically.';
    }

    if (_hasAny(q, ['certificate', 'certificates'])) {
      return 'When a registered student’s attendance is marked through the coordinator QR scan, the certificate for that registration is approved automatically. Approved certificates appear in the student’s Certificate section.';
    }

    if (_hasAny(q, ['report', 'reports', 'graph', 'chart'])) {
      return _managementSummary();
    }

    if (_hasAny(q, ['add', 'create', 'new']) && q.contains('event')) {
      return 'To add an event, use the + button on the Coordinator Home page. Enter the festival, event name, emoji, date, time, venue, theme, seats, rules and description, then save it.';
    }

    if (_hasAny(q, ['edit', 'update', 'change']) && q.contains('event')) {
      return 'To edit an event, open the event list, choose Edit, update its festival, name, date, time, venue, theme, seats, rules or description, and save.';
    }

    if (_hasAny(q, ['delete', 'remove']) && q.contains('event')) {
      return 'To delete an event, open event management and select Delete for that event. Its related registrations are removed along with the event.';
    }

    if (_hasAny(q, ['profile', 'logout'])) {
      return 'Open Coordinator Profile from the dashboard. You can view your profile information and use Logout to return to the login page.';
    }

    if (_hasAny(q, ['help', 'what can you do'])) {
      return 'I can help with event management, festival event lists, registered students, attendance, QR scanning, automatic certificates, reports, adding, editing and deleting events.';
    }

    return 'Ask me about a festival, event, registered students, attendance, QR scanning, certificates, reports, or event management.';
  }

  String _adminAnswer(String q) {
    final state = AppState();
    final event = _findEvent(q);

    if (_hasAny(q, ['hello', 'hi', 'hey'])) {
      return 'Hello! 👋 I am the Admin CampusConnect AI assistant. I can help you manage and review the complete event system.';
    }

    if (_hasAny(q, ['festival', 'festivals'])) {
      for (final festival in state.festivals) {
        if (q.contains(_clean(festival.name))) {
          return _festivalEvents(festival.name);
        }
      }
      return 'Festivals:\n\n${state.festivals.map((f) => '${f.emoji} ${f.name}').join('\n')}';
    }

    if (_hasAny(q, ['all event', 'list event', 'show event'])) {
      return _allEvents();
    }

    if (event != null &&
        _hasAny(q, ['detail', 'information', 'when', 'where', 'time',
          'date', 'venue', 'rule', 'theme', 'seat', 'about'])) {
      return _eventDetails(event);
    }

    if (_hasAny(q, ['all registration', 'registrations', 'registration'])) {
      if (state.registrations.isEmpty) return 'There are no registrations yet.';
      return 'All registrations (${state.registrations.length}):\n\n'
          '${state.registrations.map((r) => '👤 ${r.studentName}\n   🎪 ${r.eventName} • ${r.festival}\n   🆔 ${r.id}\n   ${r.attendance ? '✅ Attendance marked' : '⏳ Attendance pending'}').join('\n\n')}';
    }

    if (_hasAny(q, ['student', 'students'])) {
      final unique = <String, RegistrationModel>{};
      for (final registration in state.registrations) {
        unique[registration.studentName] = registration;
      }
      if (unique.isEmpty) return 'No registered students are available yet.';
      return 'Registered students (${unique.length}):\n\n${unique.values.map((r) => '👤 ${r.studentName} — ${r.course} — ${r.year}\n   ✉️ ${r.email} • 📞 ${r.phone}').join('\n\n')}';
    }

    if (_hasAny(q, ['attendance', 'certificate'])) {
      return _managementSummary();
    }

    if (_hasAny(q, ['report', 'reports', 'graph', 'chart', 'summary'])) {
      return _managementSummary();
    }

    if (_hasAny(q, ['add', 'create', 'new']) && q.contains('event')) {
      return 'To add an event, open Admin Management → Events → +. Enter the festival, event name, date, time, venue, theme, seats, rules and description, then save.';
    }

    if (_hasAny(q, ['edit', 'update', 'change']) && q.contains('event')) {
      return 'To edit an event, open Admin Management → Events and choose Edit on the required event.';
    }

    if (_hasAny(q, ['delete', 'remove']) && q.contains('event')) {
      return 'To delete an event, open Admin Management → Events and choose Delete for the required event.';
    }

    if (_hasAny(q, ['manage', 'management'])) {
      return 'Admin Management lets you work with festivals, events, students, coordinators and registrations. Open the Management section from the Admin Dashboard.';
    }

    if (_hasAny(q, ['coordinator', 'coordinators'])) {
      return 'Coordinator management is available from Admin Management → Coordinators.';
    }

    if (_hasAny(q, ['help', 'what can you do'])) {
      return 'I can help with festivals, events, registrations, students, coordinators, reports, event management and system information.';
    }

    return 'Ask me about festivals, events, registrations, students, coordinators, reports, or event management.';
  }

  String answer(String question) {
    final q = _clean(question);

    if (widget.role == 'Student') return _studentAnswer(q);
    if (widget.role == 'Coordinator') return _coordinatorAnswer(q);
    return _adminAnswer(q);
  }

  void sendMessage(String text) {
    final value = text.trim();
    if (value.isEmpty) return;

    setState(() {
      messages.add({
        'sender': 'You',
        'message': value,
      });
      messages.add({
        'sender': 'CampusConnect AI',
        'message': answer(value),
      });
    });

    controller.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.38),
            const Color(0xFFF5EFFF).withOpacity(0.42),
            const Color(0xFFFFEFF8).withOpacity(0.38),
          ],
        ),
      ),
        child: Column(
          children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.94),
              border: const Border(
                bottom: BorderSide(color: softPurple, width: 1),
              ),
            ),
            child: Row(
              children: [
                if (widget.showBackButton || widget.onBack != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: IconButton(
                      onPressed: () {
                        if (widget.onBack != null) {
                          widget.onBack!();
                        } else {
                          Navigator.maybePop(context);
                        }
                      },
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
                      tooltip: 'Back',
                    ),
                  ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.88, end: 1.0),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeInOut,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.smart_toy_rounded,
                      color: primaryPurple,
                      size: 27,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CampusConnect AI',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '${widget.role} Assistant • Ask naturally',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: messages.isEmpty
                ? ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(18),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.82),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: softPurple,
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: primaryPurple,
                              size: 25,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Ask me a complete question. I can understand event names, festivals, registrations, QR passes, attendance, certificates, reports and more.',
                                style: TextStyle(
                                  height: 1.45,
                                  color: darkPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Try asking',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: darkPurple,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...questions.map(
                        (question) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => sendMessage(question),
                              child: Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.82),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: softPurple,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.chat_bubble_outline,
                                      color: primaryPurple,
                                      size: 19,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        question,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14,
                                      color: accentPink,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(18),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isUser = message['sender'] == 'You';

                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 10 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: Align(
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 360),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              gradient: isUser
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFFE9DDFF),
                                        Color(0xFFFFDFF0),
                                      ],
                                    )
                                  : null,
                              color: isUser ? null : Colors.white.withOpacity(0.90),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(isUser ? 18 : 5),
                                bottomRight: Radius.circular(isUser ? 5 : 18),
                              ),
                              border: isUser
                                  ? null
                                  : Border.all(color: softPurple),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryPurple.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Text(
                              message['message']!,
                              style: const TextStyle(
                                color: Colors.black,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(color: Colors.black),
                      cursorColor: Colors.black,
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: 'Ask CampusConnect AI...',
                        hintStyle: const TextStyle(color: Colors.black54),
                        prefixIcon: const Icon(
                          Icons.auto_awesome,
                          color: primaryPurple,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.92),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(color: softPurple),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(color: softPurple),
                        ),
                      ),
                      onSubmitted: sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          primaryPurple,
                          accentPink,
                        ],
                      ),
                    ),
                    child: IconButton(
                      onPressed: () => sendMessage(controller.text),
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

/* ============================================================
   COORDINATOR DASHBOARD
============================================================ */

class CoordinatorDashboard extends StatefulWidget {
  const CoordinatorDashboard({super.key});

  @override
  State<CoordinatorDashboard> createState() =>
      _CoordinatorDashboardState();
}

class _CoordinatorDashboardState
    extends State<CoordinatorDashboard> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const CoordinatorHome(),
      const CoordinatorReportsPage(),
      ChatbotPage(
        role: 'Coordinator',
        showBackButton: true,
        onBack: () {
          setState(() {
            currentIndex = 0;
          });
        },
      ),
      const CoordinatorProfilePage(),
    ];

    return Scaffold(
      appBar: commonAppBar(
        context,
        title: 'Coordinator',
        onNotification: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NotificationsPage(role: 'Coordinator'),
            ),
          );
        },
        onProfile: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
              const CoordinatorProfilePage(),
            ),
          );
        },
      ),
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'AI Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   COORDINATOR HOME
============================================================ */

class CoordinatorHome extends StatelessWidget {
  const CoordinatorHome({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(
                18,
                5,
                18,
                100,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        darkPurple,
                        primaryPurple,
                      ],
                    ),
                    borderRadius:
                    BorderRadius.circular(24),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Coordinator Dashboard',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Manage festivals and events',
                              style: TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.event_available,
                        color: Colors.white,
                        size: 45,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const PageHeading(
                  title: 'Festivals',
                  subtitle: 'Select a festival to manage its events',
                ),

                const SizedBox(height: 15),

                ...state.festivals.map(
                      (festival) => ManagementFestivalTile(
                    festival: festival,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CoordinatorEventManagementPage(
                                festival: festival.name,
                              ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ComposeBroadcastPage(
                            targetRole: 'student',
                            title: 'Send Message to Students',
                            buttonLabel: 'Send to All Students',
                            messageType: 'notification',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.send_outlined),
                    label: const Text(
                      'Send Message to Students',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentPink,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const QrScannerPage(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.qr_code_scanner,
                    ),
                    label: const Text(
                      'Scan QR Pass',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              right: 20,
              bottom: 20,
              child: FloatingActionButton(
                backgroundColor: accentPink,
                foregroundColor: Colors.white,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const EventEditorPage(),
                    ),
                  );
                },
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }
}

/* ============================================================
   COORDINATOR EVENT MANAGEMENT
============================================================ */

class CoordinatorEventManagementPage
    extends StatelessWidget {
  final String festival;

  const CoordinatorEventManagementPage({
    super.key,
    required this.festival,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final events = state.eventsForFestival(festival);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          festival,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final currentEvents =
          state.eventsForFestival(festival);

          if (currentEvents.isEmpty) {
            return const Center(
              child: Text('No events available.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                '${currentEvents.length} Events',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: darkPurple,
                ),
              ),
              const SizedBox(height: 15),
              ...currentEvents.map(
                    (event) => EventCard(
                  event: event,
                  showManagement: true,
                  onTap: () {},
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventEditorPage(
                          event: event,
                        ),
                      ),
                    );
                  },
                  onDelete: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text(
                          'Delete Event',
                        ),
                        content: Text(
                          'Delete ${event.name}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await state.deleteEvent(
                                event.id,
                              );
                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                  onStudents: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RegisteredStudentsPage(
                              event: event,
                            ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentPink,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventEditorPage(
                initialFestival: festival,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/* ============================================================
   EVENT EDITOR
============================================================ */

class EventEditorPage extends StatefulWidget {
  final EventModel? event;
  final String? initialFestival;

  const EventEditorPage({
    super.key,
    this.event,
    this.initialFestival,
  });

  @override
  State<EventEditorPage> createState() =>
      _EventEditorPageState();
}

class _EventEditorPageState
    extends State<EventEditorPage> {
  late TextEditingController festival;
  late TextEditingController eventName;
  late TextEditingController date;
  late TextEditingController time;
  late TextEditingController venue;
  late TextEditingController theme;
  late TextEditingController seats;
  late TextEditingController rules;
  late TextEditingController description;

  String emoji = '🎉';

  final emojis = [
    '🎉',
    '🩰',
    '🎤',
    '🎭',
    '💻',
    '🧠',
    '🏃',
    '🏐',
    '📊',
    '🎨',
    '🎸',
  ];

  @override
  void initState() {
    super.initState();

    final e = widget.event;

    festival = TextEditingController(
      text: e?.festival ?? widget.initialFestival ?? 'Kala',
    );
    eventName = TextEditingController(
      text: e?.name ?? '',
    );
    date = TextEditingController(
      text: e?.date ?? '',
    );
    time = TextEditingController(
      text: e?.time ?? '',
    );
    venue = TextEditingController(
      text: e?.venue ?? '',
    );
    theme = TextEditingController(
      text: e?.theme ?? '',
    );
    seats = TextEditingController(
      text: e?.seats.toString() ?? '',
    );
    rules = TextEditingController(
      text: e?.rules ?? '',
    );
    description = TextEditingController(
      text: e?.description ?? '',
    );

    emoji = e?.emoji ?? '🎉';
  }

  @override
  void dispose() {
    festival.dispose();
    eventName.dispose();
    date.dispose();
    time.dispose();
    venue.dispose();
    theme.dispose();
    seats.dispose();
    rules.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (festival.text.trim().isEmpty ||
        eventName.text.trim().isEmpty ||
        date.text.trim().isEmpty ||
        time.text.trim().isEmpty ||
        venue.text.trim().isEmpty ||
        seats.text.trim().isEmpty ||
        rules.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all event details.'),
        ),
      );
      return;
    }

    final state = AppState();

    if (widget.event == null) {
      final newEvent = EventModel(
        id: 'EV${DateTime.now().millisecondsSinceEpoch}',
        festival: festival.text.trim(),
        name: eventName.text.trim(),
        emoji: emoji,
        date: date.text.trim(),
        time: time.text.trim(),
        venue: venue.text.trim(),
        theme: theme.text.trim(),
        seats: int.tryParse(seats.text) ?? 0,
        rules: rules.text.trim(),
        description: description.text.trim(),
      );

      await state.addEvent(newEvent);
    } else {
      final updated = EventModel(
        id: widget.event!.id,
        festival: festival.text.trim(),
        name: eventName.text.trim(),
        emoji: emoji,
        date: date.text.trim(),
        time: time.text.trim(),
        venue: venue.text.trim(),
        theme: theme.text.trim(),
        seats: int.tryParse(seats.text) ?? 0,
        rules: rules.text.trim(),
        description: description.text.trim(),
        registrations:
        List<String>.from(widget.event!.registrations),
      );

      await state.updateEvent(updated);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.event != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editing ? 'Edit Event' : 'Add Event',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
            controller: festival,
            label: 'Festival Name',
            icon: Icons.celebration_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: eventName,
            label: 'Event Name',
            icon: Icons.event_outlined,
          ),
          const SizedBox(height: 14),

          const Text(
            'Event Icon',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            children: emojis.map((item) {
              return ChoiceChip(
                label: Text(
                  item,
                  style: const TextStyle(fontSize: 22),
                ),
                selected: emoji == item,
                onSelected: (_) {
                  setState(() {
                    emoji = item;
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          AppTextField(
            controller: date,
            label: 'Date',
            icon: Icons.calendar_month_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: time,
            label: 'Time',
            icon: Icons.access_time_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: venue,
            label: 'Venue',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: theme,
            label: 'Theme',
            icon: Icons.palette_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: seats,
            label: 'Number of Seats',
            icon: Icons.event_seat_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: rules,
            label: 'Rules & Regulations',
            icon: Icons.rule_outlined,
            maxLines: 4,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: description,
            label: 'Event Description',
            icon: Icons.description_outlined,
            maxLines: 4,
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: save,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
              child: Text(
                editing ? 'Save Changes' : 'Add Event',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   REGISTERED STUDENTS
============================================================ */

class RegisteredStudentsPage extends StatefulWidget {
  final EventModel event;

  const RegisteredStudentsPage({
    super.key,
    required this.event,
  });

  @override
  State<RegisteredStudentsPage> createState() =>
      _RegisteredStudentsPageState();
}

class _RegisteredStudentsPageState extends State<RegisteredStudentsPage> {
  List<RegistrationModel> registrations = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRegistrations();
  }

  Future<void> loadRegistrations() async {
    final state = AppState();

    // Start with registrations already available in memory.
    final local = state.registrationsForEvent(widget.event.id);
    if (mounted) {
      setState(() {
        registrations = List<RegistrationModel>.from(local);
      });
    }

    // Then load ALL registrations for this event from Firestore.
    // This is important for Coordinator/Admin because their local state
    // may only contain the registrations loaded for one student.
    try {
      final snapshot = await DatabaseService.db
          .collection('registrations')
          .where('eventId', isEqualTo: widget.event.id)
          .get();

      final firestoreRegistrations = snapshot.docs.map((doc) {
        final data = doc.data();
        return RegistrationModel(
          id: (data['id'] ?? doc.id).toString(),
          regNo: (data['regNo'] ?? '').toString(),
          eventId: (data['eventId'] ?? widget.event.id).toString(),
          eventName: (data['eventName'] ?? widget.event.name).toString(),
          festival: (data['festival'] ?? widget.event.festival).toString(),
          studentName: (data['studentName'] ?? '').toString(),
          course: (data['course'] ?? '').toString(),
          year: (data['year'] ?? '').toString(),
          email: (data['email'] ?? '').toString(),
          phone: (data['phone'] ?? '').toString(),
          attendance: data['attendance'] == true,
          certificateApproved: data['certificateApproved'] == true,
        );
      }).toList();

      // Merge Firestore and local data without duplicates.
      final merged = <String, RegistrationModel>{};
      for (final r in registrations) {
        merged[r.id] = r;
      }
      for (final r in firestoreRegistrations) {
        merged[r.id] = r;
      }

      if (!mounted) return;
      setState(() {
        registrations = merged.values.toList();
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registered Students',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: loading && registrations.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : registrations.isEmpty
              ? const Center(
                  child: EmptyCard(
                    icon: Icons.people_outline,
                    text: 'No students registered yet',
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadRegistrations,
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Text(
                        widget.event.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: darkPurple,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${registrations.length} student(s) registered',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ...registrations.map(
                        (registration) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: lightPurple,
                                    child: Icon(
                                      Icons.person,
                                      color: primaryPurple,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      registration.studentName,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    registration.attendance
                                        ? Icons.check_circle
                                        : Icons.pending_outlined,
                                    color: registration.attendance
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                ],
                              ),
                              const Divider(height: 25),
                              Text(
                                'Course: ${registration.course}',
                                style: const TextStyle(color: Colors.black87),
                              ),
                              Text(
                                'Year: ${registration.year}',
                                style: const TextStyle(color: Colors.black87),
                              ),
                              Text(
                                'Email: ${registration.email}',
                                style: const TextStyle(color: Colors.black87),
                              ),
                              Text(
                                'Phone: ${registration.phone}',
                                style: const TextStyle(color: Colors.black87),
                              ),
                              Text(
                                'Registration ID: ${registration.id}',
                                style: const TextStyle(color: Colors.black87),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                registration.attendance
                                    ? 'Attendance: Present'
                                    : 'Attendance: Pending',
                                style: TextStyle(
                                  color: registration.attendance
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

/* ============================================================
   QR SCANNER
============================================================ */

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() =>
      _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  bool scanned = false;
  final manualController = TextEditingController();

  @override
  void dispose() {
    manualController.dispose();
    super.dispose();
  }

  Future<void> processQr(String value) async {
    if (scanned) return;

    final match = RegExp(
      r'Registration:([^|]+)',
    ).firstMatch(value);

    final id = match?.group(1)?.trim();

    if (id == null || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid QR pass.'),
        ),
      );
      return;
    }

    // First check the current app memory.
    RegistrationModel? registration;
    try {
      registration = AppState().registrations.firstWhere(
        (r) => r.id == id,
      );
    } catch (_) {
      registration = null;
    }

    // If the app was restarted, the registration may no longer be in memory.
    // In that case, load it directly from Firestore.
    if (registration == null) {
      try {
        final doc = await DatabaseService.db
            .collection('registrations')
            .doc(id)
            .get();

        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          registration = RegistrationModel(
            id: (data['id'] ?? doc.id).toString(),
            regNo: (data['regNo'] ?? '').toString(),
            eventId: (data['eventId'] ?? '').toString(),
            eventName: (data['eventName'] ?? '').toString(),
            festival: (data['festival'] ?? '').toString(),
            studentName: (data['studentName'] ?? '').toString(),
            course: (data['course'] ?? '').toString(),
            year: (data['year'] ?? '').toString(),
            email: (data['email'] ?? '').toString(),
            phone: (data['phone'] ?? '').toString(),
            attendance: data['attendance'] == true,
            certificateApproved: data['certificateApproved'] == true,
          );

          AppState().registrations.add(registration);

          final event = AppState().getEvent(registration.eventId);
          if (event != null &&
              !event.registrations.contains(registration.studentName)) {
            event.registrations.add(registration.studentName);
          }
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load registration: $e')),
        );
        return;
      }
    }

    if (registration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration not found in Firestore.'),
        ),
      );
      return;
    }

    final registrationId = registration.id;
    AppState().markAttendance(registrationId);

    // Save the attendance/certificate status permanently in Firestore.
    await DatabaseService.db
        .collection('registrations')
        .doc(registrationId)
        .update({
      'attendance': true,
      'certificateApproved': true,
    });

    if (!mounted) return;

    setState(() {
      scanned = true;
    });

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Attendance Marked',
          style: TextStyle(color: darkPurple),
        ),
        content: Text(
          '${registration!.studentName}\n\n'
              '${registration.eventName}\n\n'
              'Attendance marked successfully.\n'
              'Certificate approved.',
          style: const TextStyle(color: Colors.black87),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (mounted) {
                setState(() {
                  scanned = false;
                });
              }
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scannerAvailable =
        !kIsWeb &&
            (defaultTargetPlatform ==
                TargetPlatform.android ||
                defaultTargetPlatform ==
                    TargetPlatform.iOS);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Scan QR Pass',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: scannerAvailable
          ? Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              for (final barcode in capture.barcodes) {
                final value = barcode.rawValue;

                if (value != null) {
                  processQr(value);
                  break;
                }
              }
            },
          ),
          Center(
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                borderRadius:
                BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            left: 30,
            right: 30,
            bottom: 35,
            child: ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) {
                    final controller = TextEditingController();
                    return AlertDialog(
                      title: const Text(
                        'Enter Registration ID',
                        style: TextStyle(color: darkPurple),
                      ),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Registration ID',
                          hintText: 'Example: CC179069247350',
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            final id = controller.text.trim();
                            Navigator.pop(dialogContext);
                            if (id.isNotEmpty) {
                              processQr('CampusConnect|Registration:$id');
                            }
                          },
                          child: const Text('Mark Attendance'),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.keyboard_alt_outlined),
              label: const Text('Enter Registration ID'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: darkPurple,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      )
          : Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.qr_code_scanner,
              size: 90,
              color: primaryPurple,
            ),
            const SizedBox(height: 20),
            const Text(
              'Enter QR registration data',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'QR scanning is available when the application is running on a supported camera device.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: manualController,
              decoration: InputDecoration(
                hintText: 'Registration:CC0001',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                processQr(
                  'CampusConnect|Registration:${manualController.text.trim()}',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Mark Attendance',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ============================================================
   COORDINATOR REPORTS
============================================================ */

class CoordinatorReportsPage extends StatelessWidget {
  const CoordinatorReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageHeading(
          title: 'Reports',
          subtitle: 'Event participation overview',
        ),
        const SizedBox(height: 25),

        ...state.festivals.map(
              (festival) {
            final events =
            state.eventsForFestival(festival.name);

            return Container(
              margin:
              const EdgeInsets.only(bottom: 25),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    '${festival.emoji} ${festival.name}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 220,
                    child: ParticipationBarChart(
                      events: events,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/* ============================================================
   BAR CHART
============================================================ */

class ParticipationBarChart extends StatefulWidget {
  final List<EventModel> events;

  const ParticipationBarChart({
    super.key,
    required this.events,
  });

  @override
  State<ParticipationBarChart> createState() => _ParticipationBarChartState();
}

class _ParticipationBarChartState extends State<ParticipationBarChart> {
  final Map<String, int> counts = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  @override
  void didUpdateWidget(covariant ParticipationBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds = oldWidget.events.map((e) => e.id).join('|');
    final newIds = widget.events.map((e) => e.id).join('|');
    if (oldIds != newIds) {
      _loadCounts();
    }
  }

  Future<void> _loadCounts() async {
    if (widget.events.isEmpty) {
      if (mounted) setState(() => loading = false);
      return;
    }

    final next = <String, int>{};
    for (final event in widget.events) {
      try {
        next[event.id] = await DatabaseService.registrationCountForEvent(event.id);
      } catch (_) {
        next[event.id] = event.registrations.length;
      }
    }

    if (!mounted) return;
    setState(() {
      counts
        ..clear()
        ..addAll(next);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.events.isEmpty) {
      return const Center(
        child: Text(
          'No events available',
          style: TextStyle(color: Colors.black),
        ),
      );
    }

    if (loading && counts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primaryPurple),
      );
    }

    int maxValue = 1;
    for (final event in widget.events) {
      final count = counts[event.id] ?? event.registrations.length;
      if (count > maxValue) maxValue = count;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: widget.events.map((event) {
        final count = counts[event.id] ?? event.registrations.length;
        final height = 25 + ((count / maxValue) * 130);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  height: height,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primaryPurple,
                        accentPink,
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.name.length > 9
                      ? '${event.name.substring(0, 9)}...'
                      : event.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/* ============================================================
   COORDINATOR PROFILE
============================================================ */

class CoordinatorProfilePage extends StatefulWidget {
  const CoordinatorProfilePage({super.key});

  @override
  State<CoordinatorProfilePage> createState() => _CoordinatorProfilePageState();
}

class _CoordinatorProfilePageState extends State<CoordinatorProfilePage> {
  late TextEditingController name;
  late TextEditingController course;
  late TextEditingController phone;
  late TextEditingController email;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final state = AppState();
    name = TextEditingController(text: state.currentCoordinatorName);
    course = TextEditingController(text: state.currentCoordinatorCourse);
    phone = TextEditingController(text: state.currentCoordinatorPhone);
    email = TextEditingController(text: state.currentCoordinatorEmail);
  }

  @override
  void dispose() {
    name.dispose();
    course.dispose();
    phone.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final state = AppState();
    if (state.currentCoordinatorDocId.isEmpty || saving) return;
    setState(() => saving = true);
    state.currentCoordinatorName = name.text.trim();
    state.currentCoordinatorCourse = course.text.trim();
    state.currentCoordinatorPhone = phone.text.trim();
    state.currentCoordinatorEmail = email.text.trim();
    try {
      await DatabaseService.saveCurrentCoordinatorProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coordinator profile updated successfully.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to save profile: $e')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void logout() {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomePage()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text('Coordinator Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(radius: 50, backgroundColor: softPurple, child: Icon(Icons.person_pin, size: 55, color: primaryPurple)),
          const SizedBox(height: 25),
          ProfileEditField(label: 'Name', controller: name, icon: Icons.person_outline),
          ProfileEditField(label: 'Course', controller: course, icon: Icons.school_outlined),
          ProfileEditField(label: 'Phone Number', controller: phone, icon: Icons.phone_outlined),
          ProfileEditField(label: 'Email', controller: email, icon: Icons.email_outlined),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: saving ? null : save,
              style: ElevatedButton.styleFrom(backgroundColor: primaryPurple, foregroundColor: Colors.black),
              icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.save, color: Colors.black),
              label: Text(saving ? 'Saving...' : 'Save Changes', style: const TextStyle(color: Colors.black)),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: logout,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              icon: const Icon(Icons.logout, color: Colors.black),
              label: const Text('Logout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   ADMIN DASHBOARD
============================================================ */

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState
    extends State<AdminDashboard> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const AdminHome(),
      const AdminManagementPage(),
      const CoordinatorReportsPage(),
      const AdminProfilePage(),
    ];

    return Scaffold(
      appBar: commonAppBar(
        context,
        title: 'Admin',
        onNotification: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NotificationsPage(role: 'Admin'),
            ),
          );
        },
        onProfile: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminProfilePage(),
            ),
          );
        },
      ),
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.manage_accounts_outlined),
            selectedIcon: Icon(Icons.manage_accounts),
            label: 'Manage',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   ADMIN HOME
============================================================ */

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                darkPurple,
                primaryPurple,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Manage CampusConnect',
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
                size: 50,
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        const PageHeading(
          title: 'Festivals',
          subtitle: 'Manage events under each festival',
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 58,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ComposeBroadcastPage(
                    targetRole: 'coordinator',
                    title: 'Send Notification to Coordinators',
                    buttonLabel: 'Send to All Coordinators',
                    messageType: 'notification',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text(
              'Send Notification to Coordinators',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ),

        const SizedBox(height: 18),

        ...state.festivals.map(
              (festival) => ManagementFestivalTile(
            festival: festival,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AdminEventManagementPage(
                        festival: festival.name,
                      ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/* ============================================================
   ADMIN FESTIVALS
============================================================ */

class AdminFestivalsPage extends StatelessWidget {
  const AdminFestivalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Festivals',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PageHeading(
            title: 'All Festivals',
            subtitle: 'Open a festival to view and manage its events',
          ),
          const SizedBox(height: 15),
          ...state.festivals.map(
            (festival) => ManagementFestivalTile(
              festival: festival,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminEventManagementPage(
                      festival: festival.name,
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

/* ============================================================
   ADMIN EVENT MANAGEMENT
============================================================ */

class AdminEventManagementPage
    extends StatelessWidget {
  final String festival;

  const AdminEventManagementPage({
    super.key,
    required this.festival,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          festival,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final events =
          state.eventsForFestival(festival);

          if (events.isEmpty) {
            return const Center(
              child: Text('No events available.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ...events.map(
                    (event) => EventCard(
                  event: event,
                  showManagement: true,
                  onTap: () {},
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventEditorPage(
                          event: event,
                        ),
                      ),
                    );
                  },
                  onDelete: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text(
                          'Delete Event',
                        ),
                        content: Text(
                          'Delete ${event.name}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await state.deleteEvent(
                                event.id,
                              );
                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                  onStudents: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RegisteredStudentsPage(
                              event: event,
                            ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentPink,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventEditorPage(
                initialFestival: festival,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/* ============================================================
   ADMIN MANAGEMENT
============================================================ */

class AdminManagementPage extends StatelessWidget {
  const AdminManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageHeading(
          title: 'Management',
          subtitle: 'Manage CampusConnect information',
        ),
        const SizedBox(height: 20),
        ManagementTile(
          icon: Icons.people_outline,
          title: 'Students',
          subtitle: 'Add, edit, delete and search students',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FirestoreStudentsPage()),
            );
          },
        ),
        ManagementTile(
          icon: Icons.person_pin_outlined,
          title: 'Coordinators',
          subtitle: 'Add, edit, delete and search coordinators',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FirestoreCoordinatorsPage()),
            );
          },
        ),
        ManagementTile(
          icon: Icons.celebration_outlined,
          title: 'Festivals',
          subtitle: 'View and manage festivals',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AdminFestivalsPage(),
              ),
            );
          },
        ),
        ManagementTile(
          icon: Icons.event_outlined,
          title: 'Events',
          subtitle: 'Add, edit and delete events',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AllEventsManagementPage()),
            );
          },
        ),
        ManagementTile(
          icon: Icons.app_registration_outlined,
          title: 'Registrations',
          subtitle: 'View event registrations',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AllRegistrationsPage()),
            );
          },
        ),
        ManagementTile(
          icon: Icons.smart_toy_outlined,
          title: 'AI Chatbot',
          subtitle: 'CampusConnect assistant',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChatbotPage(role: 'Admin', showBackButton: true),
              ),
            );
          },
        ),
      ],
    );
  }
}

/* ============================================================
   FIRESTORE DATABASE SERVICE
============================================================ */

class DatabaseService {
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static Map<String, dynamic> _eventToMap(EventModel event) {
    return {
      'id': event.id,
      'festival': event.festival,
      'name': event.name,
      'emoji': event.emoji,
      'date': event.date,
      'time': event.time,
      'venue': event.venue,
      'theme': event.theme,
      'seats': event.seats,
      'rules': event.rules,
      'description': event.description,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static EventModel _eventFromMap(
    Map<String, dynamic> data,
    String fallbackId,
  ) {
    return EventModel(
      id: (data['id'] ?? fallbackId).toString(),
      festival: (data['festival'] ?? 'Kala').toString(),
      name: (data['name'] ?? '').toString(),
      emoji: (data['emoji'] ?? '🎉').toString(),
      date: (data['date'] ?? '').toString(),
      time: (data['time'] ?? '').toString(),
      venue: (data['venue'] ?? '').toString(),
      theme: (data['theme'] ?? '').toString(),
      seats: data['seats'] is int
          ? data['seats'] as int
          : int.tryParse((data['seats'] ?? '0').toString()) ?? 0,
      rules: (data['rules'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
    );
  }

  static Future<void> saveEvent(EventModel event) async {
    await db.collection('events').doc(event.id).set(
      _eventToMap(event),
      SetOptions(merge: true),
    );
  }

  static Future<void> deleteEvent(String eventId) async {
    await db.collection('events').doc(eventId).delete();
  }

  static Future<void> saveFestival(Festival festival) async {
    await db.collection('festivals').doc(festival.name).set({
      'name': festival.name,
      'emoji': festival.emoji,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> deleteFestival(String festivalName) async {
    await db.collection('festivals').doc(festivalName).delete();
  }

  static Future<void> loadEventsAndFestivals() async {
    final state = AppState();

    final eventSnapshot = await db.collection('events').get();
    if (eventSnapshot.docs.isNotEmpty) {
      final currentById = <String, EventModel>{
        for (final event in state.events) event.id: event,
      };
      final loadedById = <String, EventModel>{};

      for (final doc in eventSnapshot.docs) {
        final data = doc.data();
        final event = _eventFromMap(data, doc.id);
        final previous = currentById[event.id];
        if (previous != null) {
          event.registrations = List<String>.from(previous.registrations);
        }
        loadedById[event.id] = event;
      }

      final ordered = <EventModel>[];
      for (final current in state.events) {
        final loaded = loadedById.remove(current.id);
        if (loaded != null) {
          ordered.add(loaded);
        }
      }
      ordered.addAll(loadedById.values);
      state.events
        ..clear()
        ..addAll(ordered);
    }

    final festivalSnapshot = await db.collection('festivals').get();
    if (festivalSnapshot.docs.isNotEmpty) {
      final currentByName = <String, Festival>{
        for (final festival in state.festivals)
          festival.name.toLowerCase(): festival,
      };
      final loadedByName = <String, Festival>{};

      for (final doc in festivalSnapshot.docs) {
        final data = doc.data();
        final festival = Festival(
          name: (data['name'] ?? doc.id).toString(),
          emoji: (data['emoji'] ?? '🎉').toString(),
        );
        loadedByName[festival.name.toLowerCase()] = festival;
      }

      final orderedFestivals = <Festival>[];
      for (final current in state.festivals) {
        final loaded = loadedByName.remove(current.name.toLowerCase());
        if (loaded != null) {
          orderedFestivals.add(loaded);
        }
      }
      orderedFestivals.addAll(loadedByName.values);
      state.festivals
        ..clear()
        ..addAll(orderedFestivals);
    }

    state.notifyListeners();
  }

  static Future<void> saveRegistration(RegistrationModel registration) async {
    await db.collection('registrations').doc(registration.id).set({
      'id': registration.id,
      'regNo': registration.regNo,
      'eventId': registration.eventId,
      'eventName': registration.eventName,
      'festival': registration.festival,
      'studentName': registration.studentName,
      'course': registration.course,
      'year': registration.year,
      'email': registration.email,
      'phone': registration.phone,
      'attendance': registration.attendance,
      'certificateApproved': registration.certificateApproved,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<int> registrationCountForEvent(String eventId) async {
    final snapshot = await db
        .collection('registrations')
        .where('eventId', isEqualTo: eventId)
        .get();
    return snapshot.docs.length;
  }

  static Future<void> loadStudentRegistrations(String regNo) async {
    final snapshot = await db
        .collection('registrations')
        .where('regNo', isEqualTo: regNo)
        .get();

    final state = AppState();
    state.registrations.clear();

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final registration = RegistrationModel(
        id: (data['id'] ?? doc.id).toString(),
        regNo: (data['regNo'] ?? regNo).toString(),
        eventId: (data['eventId'] ?? '').toString(),
        eventName: (data['eventName'] ?? '').toString(),
        festival: (data['festival'] ?? '').toString(),
        studentName: (data['studentName'] ?? '').toString(),
        course: (data['course'] ?? '').toString(),
        year: (data['year'] ?? '').toString(),
        email: (data['email'] ?? '').toString(),
        phone: (data['phone'] ?? '').toString(),
        attendance: data['attendance'] == true,
        certificateApproved: data['certificateApproved'] == true,
      );
      state.registrations.add(registration);

      final event = state.getEvent(registration.eventId);
      if (event != null && !event.registrations.contains(registration.studentName)) {
        event.registrations.add(registration.studentName);
      }
    }
    state.notifyListeners();
  }

  static Future<void> saveCurrentStudentProfile() async {
    final state = AppState();
    final s = state.student;

    final data = <String, dynamic>{
      'regNo': s.regNo,
      'name': s.name,
      'dob': s.dob,
      'phone': s.phone,
      'course': s.course,
      'email': s.email,
      'year': s.year,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    String docId = state.currentStudentDocId;
    if (docId.isEmpty) {
      // Fallback for older sessions: find the current student by the
      // registration number and remember the actual Firestore document id.
      final query = await db
          .collection('students')
          .where('regNo', isEqualTo: s.regNo)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        docId = query.docs.first.id;
        state.currentStudentDocId = docId;
      }
    }

    if (docId.isEmpty) {
      // Last-resort fallback keeps the document addressable by regNo.
      docId = s.regNo;
      state.currentStudentDocId = docId;
    }

    await db.collection('students').doc(docId).set(
      data,
      SetOptions(merge: true),
    );
  }

  static Future<void> saveCurrentCoordinatorProfile() async {
    final state = AppState();
    if (state.currentCoordinatorDocId.isEmpty) {
      throw Exception('Coordinator account is not loaded. Please log in again.');
    }
    await db.collection('coordinators').doc(state.currentCoordinatorDocId).set({
      'name': state.currentCoordinatorName,
      'course': state.currentCoordinatorCourse,
      'phone': state.currentCoordinatorPhone,
      'email': state.currentCoordinatorEmail,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> saveCurrentAdminProfile() async {
    final state = AppState();
    final docId = state.currentAdminDocId.isNotEmpty ? state.currentAdminDocId : 'admin001';
    state.currentAdminDocId = docId;
    await db.collection('admins').doc(docId).set({
      'name': state.currentAdminName,
      'course': state.currentAdminCourse,
      'phone': state.currentAdminPhone,
      'email': state.currentAdminEmail,
      'collegeUsername': state.currentAdminUsername,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> seedInitialDatabase() async {
    final seedRef = db.collection('app_config').doc('initial_data');
    final seedSnapshot = await seedRef.get();

    if (seedSnapshot.exists) {
      return;
    }

    final students = [
      {'regNo':'U18HG24S0080','name':'Shreedarshini T','dob':'09/12/2006','phone':'9108056197','course':'BCA','email':'shreedarsh2003@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0072','name':'Rekha R','dob':'20/12/2006','phone':'9113098184','course':'BCA','email':'rekhark@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0036','name':'Ashwini J','dob':'03/02/2006','phone':'8105406917','course':'BCA','email':'ashwini77791@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0033','name':'safiya A','dob':'19/05/2005','phone':'7619349694','course':'BCA','email':'a61468888@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0081','name':'Shreeya A','dob':'03/11/2006','phone':'9036785583','course':'BCA','email':'shreeya.a0311@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0032','name':'sabiya A','dob':'19/05/2005','phone':'9148987481','course':'BCA','email':'ssabiya537@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0084','name':'sujee B','dob':'21/05/2006','phone':'9108274257','course':'BCA','email':'anithababusujee@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0077','name':'noorain shaikh','dob':'14/10/2006','phone':'8657087291','course':'BCA','email':'noorainshaikh216@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0051','name':'keziah sony','dob':'09/12/2006','phone':'9742978920','course':'BCA','email':'keziahsoni546@gmail.com','year':'3rd year'},
      {'regNo':'U18HG24S0078','name':'Sheela','dob':'09/07/2006','phone':'8310974808','course':'BCA','email':'sheelaramagonda@gmail.com','year':'3rd year'},
    ];
    final coordinators = [
      {'name':'shreedarshini T','course':'BCA','phone':'9108056197','email':'annescollege@gmail.com'},
      {'name':'Rekha R','course':'BCA','phone':'9113098184','email':'annescollege@gmail.com'},
      {'name':'Shreeya A','course':'BCA','phone':'9036785583','email':'annescollege@gmail.com'},
      {'name':'sheela','course':'BCA','phone':'8310974808','email':'annescollege@gmail.com'},
      {'name':'keziah sony','course':'BCA','phone':'9742978920','email':'annescollege@gmail.com'},
      {'name':'marina B','course':'BCA','phone':'8884604333','email':'annescollege@gmail.com'},
      {'name':'neha','course':'BCA','phone':'9886561623','email':'annescollege@gmail.com'},
      {'name':'pradeepa','course':'BCA','phone':'9066316484','email':'annescollege@gmail.com'},
      {'name':'Rekha','course':'BCA','phone':'9886445353','email':'annescollege@gmail.com'},
      {'name':'abinaya','course':'BCA','phone':'6382992170','email':'annescollege@gmail.com'},
    ];
    final admin = {'name':'marina B','course':'BCA','collegeUsername':'stannes','password':'Marina','phone':'8884604333','email':'annescollege@gmail.com'};

    for (final student in students) {
      final regNo = student['regNo'].toString();
      final studentRef = db.collection('students').doc(regNo);
      final studentSnapshot = await studentRef.get();
      if (!studentSnapshot.exists) {
        await studentRef.set(student);
      }
    }

    for (final coordinator in coordinators) {
      final phone = coordinator['phone'].toString();
      final existing = await db
          .collection('coordinators')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();
      if (existing.docs.isEmpty) {
        await db.collection('coordinators').add(coordinator);
      }
    }

    final adminRef = db.collection('admins').doc('admin001');
    final adminSnapshot = await adminRef.get();
    if (!adminSnapshot.exists) {
      await adminRef.set(admin);
    }

    final defaultEvents = AppState().events;
    for (final event in defaultEvents) {
      final eventRef = db.collection('events').doc(event.id);
      final eventSnapshot = await eventRef.get();
      if (!eventSnapshot.exists) {
        await eventRef.set(_eventToMap(event));
      }
    }

    final defaultFestivals = AppState().festivals;
    for (final festival in defaultFestivals) {
      final festivalRef = db.collection('festivals').doc(festival.name);
      final festivalSnapshot = await festivalRef.get();
      if (!festivalSnapshot.exists) {
        await festivalRef.set({
          'name': festival.name,
          'emoji': festival.emoji,
        });
      }
    }

    await seedRef.set({
      'completedAt': FieldValue.serverTimestamp(),
      'version': 2,
    });
  }

}

/* ============================================================
   FIRESTORE STUDENT MANAGEMENT
============================================================ */

class FirestoreStudentsPage extends StatefulWidget {
  const FirestoreStudentsPage({super.key});

  @override
  State<FirestoreStudentsPage> createState() => _FirestoreStudentsPageState();
}

class _FirestoreStudentsPageState extends State<FirestoreStudentsPage> {
  final searchController = TextEditingController();
  String search = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> openStudentForm({DocumentSnapshot<Map<String, dynamic>>? doc}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentFormPage(doc: doc),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Students')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openStudentForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (v) => setState(() => search = v.toLowerCase()),
              style: const TextStyle(color: Colors.black),
              decoration: const InputDecoration(
                labelText: 'Search students',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('students').orderBy('name').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs.where((d) {
                  final x = d.data();
                  final text = '${x['name'] ?? ''} ${x['regNo'] ?? ''} ${x['course'] ?? ''} ${x['email'] ?? ''}'.toLowerCase();
                  return text.contains(search);
                }).toList();
                if (docs.isEmpty) {
                  return const Center(child: Text('No students found.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i];
                    final x = d.data();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(
                          '${x['name'] ?? ''}',
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${x['regNo'] ?? ''}\n${x['course'] ?? ''} • ${x['year'] ?? ''}\n${x['email'] ?? ''}',
                          style: const TextStyle(color: Colors.black87),
                        ),
                        isThreeLine: true,
                        trailing: Wrap(
                          children: [
                            IconButton(
                              onPressed: () => openStudentForm(doc: d),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              onPressed: () async {
                                await d.reference.delete();
                              },
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class StudentFormPage extends StatefulWidget {
  final DocumentSnapshot<Map<String, dynamic>>? doc;

  const StudentFormPage({super.key, this.doc});

  @override
  State<StudentFormPage> createState() => _StudentFormPageState();
}

class _StudentFormPageState extends State<StudentFormPage> {
  late final TextEditingController name;
  late final TextEditingController regNo;
  late final TextEditingController dob;
  late final TextEditingController phone;
  late final TextEditingController course;
  late final TextEditingController email;
  late final TextEditingController year;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.doc?.data() ?? {};
    name = TextEditingController(text: data['name'] ?? '');
    regNo = TextEditingController(text: data['regNo'] ?? widget.doc?.id ?? '');
    dob = TextEditingController(text: data['dob'] ?? '');
    phone = TextEditingController(text: data['phone'] ?? '');
    course = TextEditingController(text: data['course'] ?? 'BCA');
    email = TextEditingController(text: data['email'] ?? '');
    year = TextEditingController(text: data['year'] ?? '3rd year');
  }

  @override
  void dispose() {
    name.dispose();
    regNo.dispose();
    dob.dispose();
    phone.dispose();
    course.dispose();
    email.dispose();
    year.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        floatingLabelStyle: const TextStyle(color: Colors.white),
        hintStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black26),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: primaryPurple, width: 2),
        ),
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white70),
        ),
      );

  Future<void> saveStudent() async {
    if (name.text.trim().isEmpty || regNo.text.trim().isEmpty || dob.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Name, Reg No. and DOB.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final payload = {
        'name': name.text.trim(),
        'regNo': regNo.text.trim(),
        'dob': dob.text.trim(),
        'phone': phone.text.trim(),
        'course': course.text.trim(),
        'email': email.text.trim(),
        'year': year.text.trim(),
      };

      final db = FirebaseFirestore.instance.collection('students');
      final newId = regNo.text.trim();

      if (widget.doc == null) {
        await db.doc(newId).set(payload);
      } else if (widget.doc!.id != newId) {
        await db.doc(newId).set(payload);
        await widget.doc!.reference.delete();
      } else {
        await widget.doc!.reference.set(payload);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save student: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.doc == null ? 'Add Student' : 'Edit Student'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Student Details',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 18),
          TextField(controller: name, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Name')),
          const SizedBox(height: 12),
          TextField(controller: regNo, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Reg No.')),
          const SizedBox(height: 12),
          TextField(controller: dob, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('DOB (DD/MM/YYYY)')),
          const SizedBox(height: 12),
          TextField(controller: phone, keyboardType: TextInputType.phone, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Phone')),
          const SizedBox(height: 12),
          TextField(controller: course, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Course')),
          const SizedBox(height: 12),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Email')),
          const SizedBox(height: 12),
          TextField(controller: year, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Year')),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: saving ? null : saveStudent,
              child: saving
                  ? const CircularProgressIndicator()
                  : Text(widget.doc == null ? 'Add Student' : 'Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   FIRESTORE COORDINATOR MANAGEMENT
============================================================ */

class FirestoreCoordinatorsPage extends StatefulWidget {
  const FirestoreCoordinatorsPage({super.key});

  @override
  State<FirestoreCoordinatorsPage> createState() => _FirestoreCoordinatorsPageState();
}

class _FirestoreCoordinatorsPageState extends State<FirestoreCoordinatorsPage> {
  final searchController = TextEditingController();
  String search = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> openCoordinatorForm({DocumentSnapshot<Map<String, dynamic>>? doc}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CoordinatorFormPage(doc: doc)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Coordinators')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openCoordinatorForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (v) => setState(() => search = v.toLowerCase()),
              style: const TextStyle(color: Colors.black),
              decoration: const InputDecoration(
                labelText: 'Search coordinators',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('coordinators').orderBy('name').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs.where((d) {
                  final x = d.data();
                  return '${x['name'] ?? ''} ${x['course'] ?? ''} ${x['phone'] ?? ''}'.toLowerCase().contains(search);
                }).toList();
                if (docs.isEmpty) return const Center(child: Text('No coordinators found.'));
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i];
                    final x = d.data();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person_pin)),
                        title: Text(x['name'] ?? '', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        subtitle: Text('${x['course'] ?? ''}\n${x['phone'] ?? ''}\n${x['email'] ?? ''}', style: const TextStyle(color: Colors.black87)),
                        isThreeLine: true,
                        trailing: Wrap(
                          children: [
                            IconButton(onPressed: () => openCoordinatorForm(doc: d), icon: const Icon(Icons.edit_outlined)),
                            IconButton(onPressed: () => d.reference.delete(), icon: const Icon(Icons.delete_outline)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CoordinatorFormPage extends StatefulWidget {
  final DocumentSnapshot<Map<String, dynamic>>? doc;

  const CoordinatorFormPage({super.key, this.doc});

  @override
  State<CoordinatorFormPage> createState() => _CoordinatorFormPageState();
}

class _CoordinatorFormPageState extends State<CoordinatorFormPage> {
  late final TextEditingController name;
  late final TextEditingController course;
  late final TextEditingController phone;
  late final TextEditingController email;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.doc?.data() ?? {};
    name = TextEditingController(text: data['name'] ?? '');
    course = TextEditingController(text: data['course'] ?? 'BCA');
    phone = TextEditingController(text: data['phone'] ?? '');
    email = TextEditingController(text: data['email'] ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    course.dispose();
    phone.dispose();
    email.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        floatingLabelStyle: const TextStyle(color: Colors.white),
        hintStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
        border: const OutlineInputBorder(),
      );

  Future<void> saveCoordinator() async {
    if (name.text.trim().isEmpty || course.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Name and Course.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final payload = {
        'name': name.text.trim(),
        'course': course.text.trim(),
        'phone': phone.text.trim(),
        'email': email.text.trim(),
      };

      final db = FirebaseFirestore.instance.collection('coordinators');
      if (widget.doc == null) {
        await db.add(payload);
      } else {
        await widget.doc!.reference.set(payload);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save coordinator: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.doc == null ? 'Add Coordinator' : 'Edit Coordinator')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Coordinator Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 18),
          TextField(controller: name, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Name')),
          const SizedBox(height: 12),
          TextField(controller: course, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Course')),
          const SizedBox(height: 12),
          TextField(controller: phone, keyboardType: TextInputType.phone, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Phone')),
          const SizedBox(height: 12),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: Colors.white), cursorColor: Colors.white, decoration: decoration('Email')),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: saving ? null : saveCoordinator,
              child: saving ? const CircularProgressIndicator() : Text(widget.doc == null ? 'Add Coordinator' : 'Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   ALL EVENTS
============================================================ */

class AllEventsManagementPage
    extends StatelessWidget {
  const AllEventsManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'All Events',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ...state.events.map(
                    (event) => EventCard(
                  event: event,
                  showManagement: true,
                  onTap: () {},
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EventEditorPage(
                              event: event,
                            ),
                      ),
                    );
                  },
                  onDelete: () async {
                    await state.deleteEvent(event.id);
                  },
                  onStudents: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RegisteredStudentsPage(
                              event: event,
                            ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentPink,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EventEditorPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/* ============================================================
   ALL STUDENTS
============================================================ */

class AllStudentsPage extends StatelessWidget {
  const AllStudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    final students = <String, StudentModel>{};

    students[state.student.name] = state.student;

    for (final registration in state.registrations) {
      students[registration.studentName] = StudentModel(
        regNo: registration.regNo,
        name: registration.studentName,
        dob: '',
        phone: registration.phone,
        course: registration.course,
        email: registration.email,
        year: registration.year,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Students',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ...students.values.map(
                (student) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(18),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: lightPurple,
                  child: Icon(
                    Icons.person,
                    color: primaryPurple,
                  ),
                ),
                title: Text(
                  student.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${student.course} • ${student.year}\n${student.email}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   ALL REGISTRATIONS
============================================================ */

class AllRegistrationsPage
    extends StatelessWidget {
  const AllRegistrationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final registrations =
        AppState().registrations;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registrations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: registrations.isEmpty
          ? const Center(
        child: Text(
          'No registrations available.',
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(18),
        children: registrations.map(
              (registration) {
            return Container(
              margin:
              const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    registration.eventName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    registration.studentName,
                  ),
                  Text(
                    registration.festival,
                  ),
                  Text(
                    registration.id,
                    style: const TextStyle(
                      color: primaryPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    registration.attendance
                        ? 'Present'
                        : 'Attendance Pending',
                    style: TextStyle(
                      color: registration.attendance
                          ? Colors.green
                          : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ).toList(),
      ),
    );
  }
}

/* ============================================================
   ADMIN PROFILE
============================================================ */

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  late TextEditingController name;
  late TextEditingController course;
  late TextEditingController phone;
  late TextEditingController email;
  late TextEditingController username;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final state = AppState();
    name = TextEditingController(text: state.currentAdminName);
    course = TextEditingController(text: state.currentAdminCourse);
    phone = TextEditingController(text: state.currentAdminPhone);
    email = TextEditingController(text: state.currentAdminEmail);
    username = TextEditingController(text: state.currentAdminUsername);
  }

  @override
  void dispose() {
    name.dispose();
    course.dispose();
    phone.dispose();
    email.dispose();
    username.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    final state = AppState();
    setState(() => saving = true);
    state.currentAdminName = name.text.trim();
    state.currentAdminCourse = course.text.trim();
    state.currentAdminPhone = phone.text.trim();
    state.currentAdminEmail = email.text.trim();
    state.currentAdminUsername = username.text.trim();
    try {
      await DatabaseService.saveCurrentAdminProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin profile updated successfully.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to save profile: $e')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void logout() {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomePage()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text('Admin Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(radius: 50, backgroundColor: softPurple, child: Icon(Icons.admin_panel_settings, size: 55, color: primaryPurple)),
          const SizedBox(height: 25),
          ProfileEditField(label: 'Name', controller: name, icon: Icons.person_outline),
          ProfileEditField(label: 'Course', controller: course, icon: Icons.school_outlined),
          ProfileEditField(label: 'Email', controller: email, icon: Icons.email_outlined),
          ProfileEditField(label: 'Phone Number', controller: phone, icon: Icons.phone_outlined),
          ProfileEditField(label: 'College Username', controller: username, icon: Icons.badge_outlined),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: saving ? null : save,
              style: ElevatedButton.styleFrom(backgroundColor: primaryPurple, foregroundColor: Colors.black),
              icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.save, color: Colors.black),
              label: Text(saving ? 'Saving...' : 'Save Changes', style: const TextStyle(color: Colors.black)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangeAdminPasswordPage())),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              icon: const Icon(Icons.lock_reset, color: Colors.black),
              label: const Text('Change Password', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: logout,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              icon: const Icon(Icons.logout, color: Colors.black),
              label: const Text('Logout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class ChangeAdminPasswordPage extends StatefulWidget {
  const ChangeAdminPasswordPage({super.key});

  @override
  State<ChangeAdminPasswordPage> createState() =>
      _ChangeAdminPasswordPageState();
}

class _ChangeAdminPasswordPageState extends State<ChangeAdminPasswordPage> {
  final currentPassword = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();
  bool saving = false;
  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  void dispose() {
    currentPassword.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  InputDecoration passwordDecoration(String label, bool obscure, VoidCallback toggle) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black),
      floatingLabelStyle: const TextStyle(color: Colors.black),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white70),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white, width: 2),
      ),
      border: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white70),
      ),
      suffixIcon: IconButton(
        onPressed: toggle,
        icon: Icon(
          obscure ? Icons.visibility_off : Icons.visibility,
          color: Colors.black,
        ),
      ),
    );
  }

  Future<void> changePassword() async {
    final current = currentPassword.text.trim();
    final next = newPassword.text.trim();
    final confirm = confirmPassword.text.trim();

    if (current.isEmpty || next.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all password fields.')),
      );
      return;
    }

    if (next.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password must contain at least 4 characters.')),
      );
      return;
    }

    if (next != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password and confirm password do not match.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final state = AppState();
      final adminDocId = state.currentAdminDocId.isNotEmpty
          ? state.currentAdminDocId
          : 'admin001';
      final adminDoc = await FirebaseFirestore.instance
          .collection('admins')
          .doc(adminDocId)
          .get();

      if (!adminDoc.exists) {
        if (!mounted) return;
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin account was not found.')),
        );
        return;
      }

      final adminData = adminDoc.data();
      if ((adminData?['password'] ?? '').toString() != current) {
        if (!mounted) return;
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Current password is incorrect.')),
        );
        return;
      }

      await adminDoc.reference.update({'password': next});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin password changed successfully.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not change password: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Change Admin Password',
            style: TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Update the password used for the admin login.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: currentPassword,
            obscureText: obscureCurrent,
            style: const TextStyle(color: Colors.black),
            cursorColor: Colors.black,
            decoration: passwordDecoration(
              'Current Password',
              obscureCurrent,
              () => setState(() => obscureCurrent = !obscureCurrent),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: newPassword,
            obscureText: obscureNew,
            style: const TextStyle(color: Colors.black),
            cursorColor: Colors.black,
            decoration: passwordDecoration(
              'New Password',
              obscureNew,
              () => setState(() => obscureNew = !obscureNew),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: confirmPassword,
            obscureText: obscureConfirm,
            style: const TextStyle(color: Colors.black),
            cursorColor: Colors.black,
            decoration: passwordDecoration(
              'Confirm New Password',
              obscureConfirm,
              () => setState(() => obscureConfirm = !obscureConfirm),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: saving ? null : changePassword,
              child: saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(),
                    )
                  : const Text('Change Password'),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================================================
   COMMON WIDGETS
============================================================ */

class SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class PageHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const PageHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SectionTitle(
      title: title,
      subtitle: subtitle,
    );
  }
}

class InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoLine({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 19,
            color: primaryPurple,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DetailBox extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const DetailBox({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyCard({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 45,
            color: primaryPurple,
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class RegistrationMiniCard extends StatelessWidget {
  final RegistrationModel registration;
  final VoidCallback onTap;

  const RegistrationMiniCard({
    super.key,
    required this.registration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.qr_code_2,
                color: primaryPurple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    registration.eventName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    registration.festival,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    registration.id,
                    style: const TextStyle(
                      color: primaryPurple,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 15,
              color: primaryPurple,
            ),
          ],
        ),
      ),
    );
  }
}

class CertificateMiniCard extends StatelessWidget {
  final RegistrationModel registration;
  final VoidCallback onTap;

  const CertificateMiniCard({
    super.key,
    required this.registration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: lightPurple,
              child: Icon(
                Icons.workspace_premium,
                color: primaryPurple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    registration.eventName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    registration.festival,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}

class ManagementFestivalTile
    extends StatelessWidget {
  final Festival festival;
  final VoidCallback onTap;

  const ManagementFestivalTile({
    super.key,
    required this.festival,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final eventCount =
        AppState().eventsForFestival(festival.name).length;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Text(
              festival.emoji,
              style: const TextStyle(fontSize: 35),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    festival.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: darkPurple,
                    ),
                  ),
                  Text(
                    '$eventCount events',
                    style: const TextStyle(
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: primaryPurple,
            ),
          ],
        ),
      ),
    );
  }
}

class ManagementTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const ManagementTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: lightPurple,
              child: Icon(
                icon,
                color: primaryPurple,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInformationTile
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ProfileInformationTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SizedBox(width: 4),
          Icon(
            icon,
            color: primaryPurple,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.edit_outlined,
            size: 18,
            color: Colors.black,
          ),
        ],
      ),
    );
  }
}

