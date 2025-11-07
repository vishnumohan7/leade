import 'package:flutter/material.dart';
import '../../models/student.dart';
import '../../models/course.dart';
import '../../services/crm_services.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? student;

  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _highestQualificationController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _parentNameController = TextEditingController();
  final _parentContactNumberController = TextEditingController();
  final _courseEnquiredForController = TextEditingController();
  final StudentService _studentService = StudentService();
  final CourseService _courseService = CourseService();
  String? _selectedCourseId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.student != null) {
      _nameController.text = widget.student!.name;
      _highestQualificationController.text = widget.student!.highestQualification;
      _emailController.text = widget.student!.email;
      _phoneNumberController.text = widget.student!.phoneNumber;
      _parentNameController.text = widget.student!.parentName;
      _parentContactNumberController.text = widget.student!.parentContactNumber;
      _courseEnquiredForController.text = widget.student!.courseEnquiredFor;
      // Try to find matching course ID if course name matches
      _loadCourseId();
    }
  }

  Future<void> _loadCourseId() async {
    if (widget.student?.courseEnquiredFor != null) {
      try {
        final courses = await _courseService.getCourses().first;
        final matchingCourse = courses.firstWhere(
          (course) => course.name == widget.student!.courseEnquiredFor,
          orElse: () => courses.isNotEmpty ? courses.first : Course(name: ''),
        );
        if (matchingCourse.id != null) {
          setState(() {
            _selectedCourseId = matchingCourse.id;
          });
        }
      } catch (e) {
        // Ignore errors - will use text field as fallback
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _highestQualificationController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _parentNameController.dispose();
    _parentContactNumberController.dispose();
    _courseEnquiredForController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final student = Student(
        id: widget.student?.id,
        name: _nameController.text.trim(),
        highestQualification: _highestQualificationController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneNumberController.text.trim(),
        parentName: _parentNameController.text.trim(),
        parentContactNumber: _parentContactNumberController.text.trim(),
        courseEnquiredFor: _courseEnquiredForController.text.trim(),
        leadId: widget.student?.leadId,
        createdAt: widget.student?.createdAt,
        updatedAt: DateTime.now(),
      );

      if (widget.student == null) {
        await _studentService.createStudent(student);
      } else {
        await _studentService.updateStudent(student);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.student == null
                ? 'Student added successfully'
                : 'Student updated successfully'),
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
        title: Text(
            widget.student == null ? 'Add Student' : 'Edit Student'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Student Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter student name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _highestQualificationController,
              decoration: const InputDecoration(
                labelText: 'Highest Qualification *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.school),
              ),
              validator: (value) => value?.isEmpty ?? true
                  ? 'Please enter highest qualification'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Please enter email';
                if (!value!.contains('@')) return 'Please enter valid email';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneNumberController,
              decoration: const InputDecoration(
                labelText: 'Phone Number *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter phone number' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _parentNameController,
              decoration: const InputDecoration(
                labelText: 'Parent Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.family_restroom),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter parent name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _parentContactNumberController,
              decoration: const InputDecoration(
                labelText: 'Parent Contact Number *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) => value?.isEmpty ?? true
                  ? 'Please enter parent contact number'
                  : null,
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Course>>(
              stream: _courseService.getCourses(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  return DropdownButtonFormField<String>(
                    value: _selectedCourseId,
                    decoration: const InputDecoration(
                      labelText: 'Course Enquired For *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.book),
                    ),
                    items: snapshot.data!.map((course) {
                      return DropdownMenuItem(
                        value: course.id,
                        child: Text(course.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCourseId = value;
                        if (value != null) {
                          final selectedCourse = snapshot.data!.firstWhere(
                            (course) => course.id == value,
                          );
                          _courseEnquiredForController.text = selectedCourse.name;
                        }
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Please select a course' : null,
                  );
                }
                // Fallback to text field if no courses available
                return TextFormField(
                  controller: _courseEnquiredForController,
                  decoration: const InputDecoration(
                    labelText: 'Course Enquired For *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.book),
                    hintText: 'Enter course name (no courses available)',
                  ),
                  validator: (value) => value?.isEmpty ?? true
                      ? 'Please enter course enquired for'
                      : null,
                );
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveStudent,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(widget.student == null
                        ? 'Add Student'
                        : 'Update Student'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

