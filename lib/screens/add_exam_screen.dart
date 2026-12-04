import 'package:flutter/material.dart';
import '../models/exam_model.dart';

class AddExamScreen extends StatefulWidget {
  final Exam? existingExam;

  const AddExamScreen({
    super.key,
    this.existingExam,
  });

  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _venueController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
void initState() {
  super.initState();

  final exam = widget.existingExam;

  if (exam != null) {
    _codeController.text = exam.subjectCode;
    _nameController.text = exam.subjectName;
    _venueController.text = exam.venue;
    selectedDate = exam.examDate;
    selectedTime = TimeOfDay.fromDateTime(exam.examDate);
  }
}

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime ??TimeOfDay.now(),
    );

    if (time != null && mounted) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  void saveExam() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select exam date and time'),
        ),
      );
      return;
    }

    final examDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    final exam = Exam(
      id: widget.existingExam?.id,
      subjectCode: _codeController.text.trim(),
      subjectName: _nameController.text.trim(),
      examDate: examDateTime,
      venue: _venueController.text.trim(),
    );

    Navigator.pop(context, exam);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _venueController.dispose();
    super.dispose();
  }

  Widget buildInput(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
  widget.existingExam == null
      ? 'Add Examination'
      : 'Edit Examination',
      ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Plan Your Examination',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF17324D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter your examination details below.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 25),

              buildInput(
                'Subject Code',
                Icons.book_outlined,
                _codeController,
              ),

              const SizedBox(height: 16),

              buildInput(
                'Subject Name',
                Icons.school_outlined,
                _nameController,
              ),

              const SizedBox(height: 16),

              buildInput(
                'Examination Venue',
                Icons.location_on_outlined,
                _venueController,
              ),

              const SizedBox(height: 16),

              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: Text(
                    selectedDate == null
                        ? 'Select Examination Date'
                        : '${selectedDate!.day}/'
                          '${selectedDate!.month}/'
                          '${selectedDate!.year}',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: pickDate,
                ),
              ),

              const SizedBox(height: 8),

              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text(
                    selectedTime == null
                        ? 'Select Examination Time'
                        : selectedTime!.format(context),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: pickTime,
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: saveExam,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Examination'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF244E68),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}