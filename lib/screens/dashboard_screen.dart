import 'package:flutter/material.dart';
import 'package:flutter_app/controllers/auth_controller.dart';
import 'package:flutter_app/models/subject_model.dart';
import 'package:flutter_app/models/user_model.dart';
import 'package:flutter_app/screens/courses_screen.dart';
import 'package:flutter_app/screens/detail_screen.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/theme/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  final UserModel user;

  const DashboardScreen({
    super.key,
    required this.user,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthController _authController = AuthController();
  int _selectedIndex = 0;

  final List<SubjectModel> subjects = [
    SubjectModel(
      name: 'Mobile App Development',
      description:
          'This course covers mobile application development concepts using Flutter. Students learn UI design, navigation, state management, forms, validation, and app deployment basics.',
      schedule: 'Mon & Wed, 10:00 AM - 11:30 AM',
      instructor: 'Ms. Roshana Mughal',
      room: 'Lab 2',
    ),
    SubjectModel(
      name: 'Software Re-engineering',
      description:
          'This course focuses on analyzing, improving, restructuring, and maintaining existing software systems. It includes reverse engineering, refactoring, and software quality improvement.',
      schedule: 'Tue & Thu, 12:00 PM - 1:30 PM',
      instructor: 'Ms. Anusha',
      room: 'Room 204',
    ),
    SubjectModel(
      name: 'Management Information Systems',
      description:
          'This course introduces the role of information systems in organizations. It covers decision support systems, enterprise systems, business processes, and management reporting.',
      schedule: 'Friday, 9:00 AM - 12:00 PM',
      instructor: 'Mr. Conrad D silva',
      room: 'Room 108',
    ),
  ];

  Future<void> _logout(BuildContext context) async {
    await _authController.logout();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: _selectedIndex == 0
          ? Column(
              children: [
                _buildHeader(),
                Expanded(child: _buildHome()),
              ],
            )
          : const CoursesScreen(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Custom gradient header (replaces AppBar) ────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kGreenDark, kGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 22),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Initials avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white38, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    widget.user.firstName.isNotEmpty
                        ? widget.user.firstName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back,',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    Text(
                      widget.user.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.user.email,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Logout',
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Home tab ───────────────────────────────────────────────────────────────

  Widget _buildHome() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Course Manager banner ───────────────────────────────────────
            InkWell(
              onTap: () => setState(() => _selectedIndex = 1),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFBF6B10), kAmber],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.cloud_sync_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Course Manager',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Add, edit & delete courses via API',
                            style: TextStyle(
                              color: Colors.white80,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white70,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                const Text(
                  'My Subjects',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kTextDark,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kGreenFaint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${subjects.length} enrolled',
                    style: const TextStyle(
                      fontSize: 12,
                      color: kGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Subject list ───────────────────────────────────────────────
            Expanded(
              child: ListView.separated(
                itemCount: subjects.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final subject = subjects[index];
                  return _SubjectCard(
                    subject: subject,
                    index: index,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(subject: subject),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Bottom navigation ──────────────────────────────────────────────────────

  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      backgroundColor: Colors.white,
      indicatorColor: kGreenFaint,
      onDestinationSelected: (i) => setState(() => _selectedIndex = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_rounded, color: kTextMed),
          selectedIcon: Icon(Icons.home_rounded, color: kGreen),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.library_books_rounded, color: kTextMed),
          selectedIcon: Icon(Icons.library_books_rounded, color: kGreen),
          label: 'Courses',
        ),
      ],
    );
  }
}

// ── Subject card ─────────────────────────────────────────────────────────────

class _SubjectCard extends StatelessWidget {
  final SubjectModel subject;
  final int index;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.subject,
    required this.index,
    required this.onTap,
  });

  static const List<Color> _accents = [
    kAmber,
    kGreen,
    Color(0xFF8B5CF6),
  ];

  @override
  Widget build(BuildContext context) {
    final accent = _accents[index % _accents.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left accent bar
            Container(
              width: 5,
              height: 82,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            // Icon
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.book_rounded, color: accent, size: 22),
              ),
            ),
            // Text content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: kTextDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 13,
                          color: kTextMed,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          subject.instructor,
                          style:
                              const TextStyle(fontSize: 12, color: kTextMed),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: kTextMed,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            subject.schedule,
                            style: const TextStyle(
                              fontSize: 11,
                              color: kTextMed,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Icon(
                Icons.chevron_right_rounded,
                color: accent,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
