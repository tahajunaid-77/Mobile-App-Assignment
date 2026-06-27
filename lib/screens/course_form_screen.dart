import 'package:flutter/material.dart';
import 'package:flutter_app/controllers/course_controller.dart';
import 'package:flutter_app/models/course_model.dart';
import 'package:flutter_app/theme/app_colors.dart';

class CourseFormScreen extends StatefulWidget {
  final CourseController controller;
  final CourseModel? existingCourse;

  const CourseFormScreen({
    super.key,
    required this.controller,
    this.existingCourse,
  });

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  bool get _isEditing => widget.existingCourse != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.existingCourse?.title ?? '',
    );

    _bodyController = TextEditingController(
      text: widget.existingCourse?.body ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    bool success;

    if (_isEditing) {
      success = await widget.controller.editCourse(
        course: widget.existingCourse!,
        title: _titleController.text.trim(),
        description: _bodyController.text.trim(),
      );
    } else {
      success = await widget.controller.addCourse(
        title: _titleController.text.trim(),
        description: _bodyController.text.trim(),
      );
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.controller.errorMessage),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    bool multiline = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: kTextMed),
      prefixIcon: multiline
          ? null
          : Icon(icon, color: kGreen, size: 22),
      filled: true,
      fillColor: kGreenFaint,
      alignLabelWithHint: multiline,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final bool isLoading = _isEditing
            ? widget.controller.isUpdating
            : widget.controller.isAdding;

        return Scaffold(
          backgroundColor: kCream,
          body: CustomScrollView(
            slivers: [
              // ── Green expanding header ─────────────────────────────────────
              SliverAppBar(
                expandedHeight: 168,
                pinned: true,
                backgroundColor: kGreenDark,
                foregroundColor: Colors.white,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isEditing
                            ? [kGreenDark, const Color(0xFF2A7A54)]
                            : [kGreen, kGreenLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 32),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isEditing
                                  ? Icons.edit_note_rounded
                                  : Icons.add_circle_outline_rounded,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isEditing ? 'Edit Course' : 'Add New Course',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  title: Text(
                    _isEditing ? 'Edit Course' : 'New Course',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  collapseMode: CollapseMode.fade,
                ),
              ),

              // ── Form ──────────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Title field
                        const Text(
                          'Course Title',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: kTextDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),

                        TextFormField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.words,
                          enabled: !isLoading,
                          style: const TextStyle(color: kTextDark),
                          decoration: _fieldDecoration(
                            hint: 'e.g. Introduction to Flutter',
                            icon: Icons.book_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Course title is required';
                            }
                            if (value.trim().length < 3) {
                              return 'Title must be at least 3 characters';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Description field
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: kTextDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),

                        TextFormField(
                          controller: _bodyController,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          enabled: !isLoading,
                          style: const TextStyle(color: kTextDark),
                          decoration: _fieldDecoration(
                            hint: 'Describe the course content...',
                            icon: Icons.notes_rounded,
                            multiline: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Description is required';
                            }
                            if (value.trim().length < 10) {
                              return 'Description must be at least 10 characters';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 32),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kAmber,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey.shade200,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            icon: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _isEditing
                                        ? Icons.save_rounded
                                        : Icons.add_rounded,
                                  ),
                            label: Text(
                              isLoading
                                  ? 'Please wait...'
                                  : (_isEditing
                                      ? 'Save Changes'
                                      : 'Add Course'),
                              style: const TextStyle(
                                fontSize: 16,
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
            ],
          ),
        );
      },
    );
  }
}
