import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../services/crm_services.dart';

class CourseFormScreen extends StatefulWidget {
  final Course? course;

  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _levelController = TextEditingController();
  final _categoryController = TextEditingController();
  final CourseService _courseService = CourseService();
  bool _isLoading = false;

  // Predefined options for dropdowns
  final List<String> _levelOptions = [
    'Undergraduate',
    'Postgraduate',
    'Diploma',
    'Certificate',
    'Other',
  ];

  final List<String> _categoryOptions = [
    'Engineering',
    'Business',
    'Arts',
    'Science',
    'Medicine',
    'Law',
    'Education',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _nameController.text = widget.course!.name;
      _descriptionController.text = widget.course!.description ?? '';
      _durationController.text = widget.course!.duration ?? '';
      _levelController.text = widget.course!.level ?? '';
      _categoryController.text = widget.course!.category ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _levelController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final course = Course(
        id: widget.course?.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        duration: _durationController.text.trim().isEmpty
            ? null
            : _durationController.text.trim(),
        level: _levelController.text.trim().isEmpty
            ? null
            : _levelController.text.trim(),
        category: _categoryController.text.trim().isEmpty
            ? null
            : _categoryController.text.trim(),
        createdAt: widget.course?.createdAt,
        updatedAt: DateTime.now(),
      );

      if (widget.course == null) {
        await _courseService.createCourse(course);
      } else {
        await _courseService.updateCourse(course);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.course == null
                ? 'Course added successfully'
                : 'Course updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course == null
            ? 'Add Course'
            : 'Edit Course'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Course Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter course name' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _levelController.text.isEmpty ? null : _levelController.text,
              decoration: const InputDecoration(
                labelText: 'Level',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.trending_up),
              ),
              items: _levelOptions.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(level),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _levelController.text = value ?? '';
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _categoryController.text.isEmpty ? null : _categoryController.text,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _categoryOptions.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _categoryController.text = value ?? '';
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: 'Duration',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.access_time),
                hintText: 'e.g., 2 years, 6 months',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveCourse,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.course == null
                        ? 'Add Course'
                        : 'Update Course'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

