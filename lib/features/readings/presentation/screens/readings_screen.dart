import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../meters/presentation/bloc/meter_bloc.dart';
import '../../../meters/presentation/bloc/meter_state.dart';
import '../bloc/reading_bloc.dart';
import '../bloc/reading_event.dart';
import '../bloc/reading_state.dart';
import 'add_edit_reading_screen.dart';
import '../../../../core/localization/app_localizations.dart';

class ReadingsScreen extends StatefulWidget {
  const ReadingsScreen({super.key});

  @override
  State<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  String? _selectedMeterId;

  InputDecoration _neoDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
      floatingLabelStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Colors.black87, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.tr('meter_readings'),
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 22),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildMeterSelector(),
          ),
          Expanded(child: _buildReadingsList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        heroTag: 'add_reading_fab',
        onPressed: _selectedMeterId == null
            ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.tr('please_select_meter'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.black87,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                );
              }
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditReadingScreen(meterId: _selectedMeterId!),
                  ),
                );
              },
        icon: const Icon(Icons.add),
        label: Text(context.tr('meter_readings'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _buildMeterSelector() {
    return BlocBuilder<MeterBloc, MeterState>(
      builder: (context, state) {
        if (state is MeterLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.black87));
        } else if (state is MeterLoaded) {
          if (state.meters.isEmpty) {
            return Center(
              child: Text(context.tr('no_meters_available'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
            );
          }

          final meterItems = state.meters.map((meter) {
            String label = meter.meterName;
            if (meter.isSubMeter && meter.parentMeterId != null) {
              final parent = state.meters.where((m) => m.meterId == meter.parentMeterId).firstOrNull;
              if (parent != null) {
                label = '$label (${context.tr('sub_meter')}${parent.meterName})';
              }
            }
            return DropdownMenuItem(
              value: meter.meterId,
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            );
          }).toList();

          final hasValidValue = _selectedMeterId != null &&
              state.meters.any((m) => m.meterId == _selectedMeterId);

          return Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButtonFormField<String>(
                decoration: _neoDecoration(context.tr('select_meter')),
                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
                initialValue: hasValidValue ? _selectedMeterId : null,
                items: meterItems,
                onChanged: (value) {
                  setState(() {
                    _selectedMeterId = value;
                  });
                  if (value != null) {
                    context.read<ReadingBloc>().add(LoadReadingsByMeter(value));
                  }
                },
              ),
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildReadingsList() {
    if (_selectedMeterId == null) {
      return Center(
        child: Text(context.tr('select_meter_to_view'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 16)),
      );
    }

    String unit = context.tr('units');
    IconData meterIcon = Icons.speed_outlined;
    Color iconColor = Colors.blue.shade700;

    final meterState = context.read<MeterBloc>().state;
    if (meterState is MeterLoaded) {
      final meter = meterState.meters.where((m) => m.meterId == _selectedMeterId).firstOrNull;
      if (meter != null) {
        if (meter.meterType.toLowerCase() == 'electricity') { unit = 'kWh'; meterIcon = Icons.electrical_services_outlined; iconColor = Colors.orange.shade700; }
        else if (meter.meterType.toLowerCase() == 'gas') { unit = 'm³'; meterIcon = Icons.local_fire_department_outlined; iconColor = Colors.redAccent.shade700; }
        else { unit = 'm³'; meterIcon = Icons.water_drop_outlined; iconColor = Colors.blue.shade700; }
      }
    }

    return BlocBuilder<ReadingBloc, ReadingState>(
      builder: (context, state) {
        if (state is ReadingLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.black87));
        } else if (state is ReadingLoaded) {
          if (state.readings.isEmpty) {
            return Center(child: Text(context.tr('no_readings_recorded'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 16)));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 100, top: 4), // Padding for FAB
            itemCount: state.readings.length,
            itemBuilder: (context, index) {
              final reading = state.readings[index];
              final dateFormatted = DateFormatter.formatMonthYear(DateTime(reading.year, reading.month));

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditReadingScreen(
                        meterId: _selectedMeterId!,
                        reading: reading,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(meterIcon, color: iconColor, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateFormatted,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${reading.consumption.toStringAsFixed(1)} $unit',
                              style: const TextStyle(color: Color(0xFF0C9B6A), fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${context.tr('old')}${reading.oldReading}  →  ${context.tr('new_reading')}${reading.newReading}',
                              style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        style: IconButton.styleFrom(backgroundColor: Colors.red.shade50),
                        icon: Icon(Icons.delete_outline, color: Colors.red.shade700, size: 20),
                        onPressed: () {
                          context.read<ReadingBloc>().add(DeleteReading(reading.readingId));
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        } else if (state is ReadingError) {
          return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
        }
        return const SizedBox();
      },
    );
  }
}
