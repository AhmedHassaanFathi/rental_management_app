import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/meter_reading.dart';
import '../bloc/reading_bloc.dart';
import '../bloc/reading_event.dart';
import '../bloc/reading_state.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/localization/app_localizations.dart';

class AddEditReadingScreen extends StatefulWidget {
  final String meterId;
  final MeterReading? reading;

  const AddEditReadingScreen({super.key, required this.meterId, this.reading});

  @override
  State<AddEditReadingScreen> createState() => _AddEditReadingScreenState();
}

class _AddEditReadingScreenState extends State<AddEditReadingScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _oldReadingController;
  late TextEditingController _newReadingController;
  late DateTime _readingDate;

  @override
  void initState() {
    super.initState();
    _oldReadingController = TextEditingController(text: widget.reading?.oldReading.toString() ?? '');
    _newReadingController = TextEditingController(text: widget.reading?.newReading.toString() ?? '');
    if (widget.reading != null) {
      _readingDate = DateTime(widget.reading!.year, widget.reading!.month);
    } else {
      _readingDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _oldReadingController.dispose();
    _newReadingController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _readingDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked != _readingDate) {
      setState(() {
        _readingDate = picked;
      });
    }
  }

  void _saveReading() {
    if (_formKey.currentState!.validate()) {
      final oldReading = double.tryParse(_oldReadingController.text) ?? 0.0;
      final newReading = double.tryParse(_newReadingController.text) ?? 0.0;
      final consumption = newReading - oldReading;

      if (consumption < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('new_less_than_old'))),
        );
        return;
      }

      if (widget.reading == null) {
        final readingState = context.read<ReadingBloc>().state;
        if (readingState is ReadingLoaded) {
          final isDuplicate = readingState.readings.any((r) => r.month == _readingDate.month && r.year == _readingDate.year);
          if (isDuplicate) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('duplicate_reading')), backgroundColor: Colors.red),
            );
            return;
          }
        }

        final newMeterReading = MeterReading(
          readingId: const Uuid().v4(),
          meterId: widget.meterId,
          oldReading: oldReading,
          newReading: newReading,
          consumption: consumption,
          month: _readingDate.month,
          year: _readingDate.year,
          createdAt: DateTime.now(),
        );
        context.read<ReadingBloc>().add(AddReading(newMeterReading));
      } else {
        final readingState = context.read<ReadingBloc>().state;
        if (readingState is ReadingLoaded) {
          final isDuplicate = readingState.readings.any((r) => r.readingId != widget.reading!.readingId && r.month == _readingDate.month && r.year == _readingDate.year);
          if (isDuplicate) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('duplicate_reading')), backgroundColor: Colors.red),
            );
            return;
          }
        }

        final updatedReading = MeterReading(
          readingId: widget.reading!.readingId,
          meterId: widget.meterId,
          oldReading: oldReading,
          newReading: newReading,
          consumption: consumption,
          month: _readingDate.month,
          year: _readingDate.year,
          createdAt: widget.reading!.createdAt,
        );
        context.read<ReadingBloc>().add(UpdateReading(updatedReading));
      }

      Navigator.pop(context);
    }
  }

  InputDecoration _neoDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF5F7F6),
      labelStyle: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
      floatingLabelStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.black87, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.reading != null;
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isEditing ? context.tr('edit_reading') : context.tr('record_reading'),
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 22),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: () => _selectDate(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr('reading_month_year'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(DateFormatter.formatMonthYear(_readingDate), style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, fontSize: 16)),
                            ],
                          ),
                          const Icon(Icons.calendar_month_outlined, color: Colors.black87),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _oldReadingController,
                    decoration: _neoDecoration(context.tr('old_reading')),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: Colors.black87),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value == null || value.isEmpty ? context.tr('required_field') : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _newReadingController,
                    decoration: _neoDecoration(context.tr('new_reading_label')),
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF0C9B6A)), // Green text for new
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value == null || value.isEmpty ? context.tr('required_field') : null,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveReading,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(isEditing ? context.tr('save_changes') : context.tr('record_reading'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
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
