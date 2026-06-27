import 'package:flutter/material.dart';
import 'package:flutter_app/controllers/course_controller.dart';
import 'package:flutter_app/models/course_model.dart';
import 'package:flutter_app/screens/course_form_screen.dart';
import 'package:flutter_app/theme/app_colors.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final CourseController _controller = CourseController();

  @override
  void initState() {
    super.initState();
    _controller.fetchCourses();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    await _controller.fetchCourses();
  }

  // ── Delete with confirmation ───────────────────────────────────────────────

  Future<void> _deleteCourse(CourseModel course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Remove Course',
          style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Delete "${course.title}"?\nThis action cannot be undone.',
          style: const TextStyle(color: kTextMed),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: kTextMed)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await _controller.removeCourse(course.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Course removed successfully' : _controller.errorMessage,
        ),
        backgroundColor: success ? const Color(0xFF27AE60) : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Navigate to Add / Edit form ───────────────────────────────────────────

  Future<void> _openForm({CourseModel? course}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(
          controller: _controller,
          existingCourse: course,
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            course == null ? 'Course added!' : 'Course updated!',
          ),
          backgroundColor: const Color(0xFF27AE60),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: kCream,
          appBar: AppBar(
            backgroundColor: kGreen,
            foregroundColor: Colors.white,
            title: const Text(
              'My Courses',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            elevation: 0,
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: _loadCourses,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openForm(),
            backgroundColor: kAmber,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add_rounded),
          ),
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
    // Loading state
    if (_controller.state == CourseState.loading &&
        _controller.courses.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: kGreen),
            SizedBox(height: 16),
            Text('Loading courses...', style: TextStyle(color: kTextMed)),
          ],
        ),
      );
    }

    // Error state with no cached data
    if (_controller.state == CourseState.error &&
        _controller.courses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_off_rounded,
                  size: 52,
                  color: Colors.red.shade300,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _controller.errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kTextMed),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadCourses,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: _controller.searchCourses,
            style: const TextStyle(color: kTextDark),
            decoration: InputDecoration(
              hintText: 'Search courses...',
              hintStyle: const TextStyle(color: kTextMed),
              prefixIcon: const Icon(Icons.search_rounded, color: kGreen),
              filled: true,
              fillColor: kGreenFaint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kGreen, width: 1.5),
              ),
            ),
          ),
        ),

        // Offline banner
        if (_controller.isOfflineMode)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: kAmberFaint,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kAmber.withOpacity(0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.wifi_off_rounded, color: kAmber, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Offline — showing cached courses',
                    style: TextStyle(
                      color: kAmber,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Loading bar during refresh
        if (_controller.state == CourseState.loading &&
            _controller.courses.isNotEmpty)
          LinearProgressIndicator(
            color: kGreen,
            backgroundColor: kGreenFaint,
          ),

        // Error while cached data is visible
        if (_controller.state == CourseState.error &&
            _controller.courses.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _controller.errorMessage,
              style: TextStyle(color: Colors.red.shade600, fontSize: 13),
            ),
          ),

        // Empty state
        if (_controller.state == CourseState.empty)
          const Expanded(
            child: Center(
              child: Text(
                'No courses found.',
                style: TextStyle(fontSize: 16, color: kTextMed),
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              color: kGreen,
              onRefresh: _loadCourses,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                itemCount: _controller.filteredCourses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final course = _controller.filteredCourses[index];

                  return _CourseCard(
                    course: course,
                    onEdit: () => _openForm(course: course),
                    onDelete: () => _deleteCourse(course),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

// ── Course Card ───────────────────────────────────────────────────────────────

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row with amber left accent and ID chip
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 14, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left accent bar
                Container(
                  width: 4,
                  height: 40,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: const BoxDecoration(
                    color: kAmber,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(4),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    course.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: kTextDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // ID chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: kGreenFaint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '#${course.id ?? '-'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: kGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Description
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              course.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: kTextMed,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),

          // Divider + action buttons
          const Divider(height: 1, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: kGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade400,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
