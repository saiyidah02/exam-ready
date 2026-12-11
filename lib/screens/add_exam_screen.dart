import 'package:flutter/material.dart';

import '../services/localization_service.dart';
import '../models/exam_model.dart';

class AddExamScreen extends StatefulWidget {
  final Exam? existingExam;
  final List<Exam> existingExams;

  const AddExamScreen({
    super.key,
    this.existingExam,
    this.existingExams = const [],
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
      initialTime: selectedTime ?? TimeOfDay.now(),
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
        SnackBar(
          content: Text(
            context.tr(
              'Please select exam date and time',
              'Sila pilih tarikh dan masa peperiksaan',
            ),
          ),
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

    final duplicate = widget.existingExams.any(
      (exam) =>
          exam.id != widget.existingExam?.id &&
          exam.subjectCode.trim().toLowerCase() ==
              _codeController.text.trim().toLowerCase() &&
          exam.examDate == examDateTime,
    );
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'An examination for this subject and time already exists.',
              'Peperiksaan untuk subjek dan masa ini sudah wujud.',
            ),
          ),
        ),
      );
      return;
    }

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
        fillColor: Theme.of(context).cardTheme.color,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return context.tr('Please enter $label', 'Sila masukkan $label');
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
              ? context.tr('Add Examination', 'Tambah Peperiksaan')
              : context.tr('Edit Examination', 'Edit Peperiksaan'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Plan Your Examination', 'Rancang Peperiksaan Anda'),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr(
                  'Enter your examination details below.',
                  'Masukkan maklumat peperiksaan anda di bawah.',
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 25),

              buildInput(
                context.tr('Subject Code', 'Kod Subjek'),
                Icons.book_outlined,
                _codeController,
              ),

              const SizedBox(height: 16),

              buildInput(
                context.tr('Subject Name', 'Nama Subjek'),
                Icons.school_outlined,
                _nameController,
              ),

              const SizedBox(height: 16),

              buildInput(
                context.tr('Examination Venue', 'Tempat Peperiksaan'),
                Icons.location_on_outlined,
                _venueController,
              ),

              const SizedBox(height: 16),

              Card(
                color: Theme.of(context).cardTheme.color,
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: Text(
                    selectedDate == null
                        ? context.tr(
                            'Select Examination Date',
                            'Pilih Tarikh Peperiksaan',
                          )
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
                color: Theme.of(context).cardTheme.color,
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text(
                    selectedTime == null
                        ? context.tr(
                            'Select Examination Time',
                            'Pilih Masa Peperiksaan',
                          )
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
                  label: Text(
                    context.tr('Save Examination', 'Simpan Peperiksaan'),
                  ),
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
