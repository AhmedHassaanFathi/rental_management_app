import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/meter_bloc.dart';
import '../bloc/meter_state.dart';
import '../bloc/meter_event.dart';
import 'add_edit_meter_screen.dart';
import '../../../../core/localization/app_localizations.dart';

class MetersScreen extends StatelessWidget {
  const MetersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.tr('meters'),
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 22),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: BlocBuilder<MeterBloc, MeterState>(
        builder: (context, state) {
          if (state is MeterLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.black87));
          } else if (state is MeterLoaded) {
            if (state.meters.isEmpty) {
              return Center(child: Text(context.tr('no_meters'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)));
            }
            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 100, top: 8), // Padding for FAB
              itemCount: state.meters.length,
              itemBuilder: (context, index) {
                final meter = state.meters[index];
                IconData typeIcon;
                Color typColor;
                
                switch (meter.meterType.toLowerCase()) {
                  case 'electricity':
                    typeIcon = Icons.electrical_services_outlined;
                    typColor = Colors.orange.shade700;
                    break;
                  case 'gas':
                    typeIcon = Icons.local_fire_department_outlined;
                    typColor = Colors.redAccent.shade700;
                    break;
                  case 'water':
                  default:
                    typeIcon = Icons.water_drop_outlined;
                    typColor = Colors.blue.shade700;
                    break;
                }

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.black.withOpacity(0.03), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: typColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(typeIcon, color: typColor, size: 30),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meter.meterName,
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black87),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F7F6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        meter.meterType == 'water' ? 'مياه' : (meter.meterType == 'electricity' ? 'كهرباء' : 'غاز'),
                                        style: TextStyle(color: typColor, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ),
                                    if (meter.isSubMeter)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.amber.shade200),
                                        ),
                                        child: Text(
                                          'عداد فرعي',
                                          style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFFF5F7F6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.edit_outlined, color: Colors.black87, size: 20),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => AddEditMeterScreen(meter: meter)),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.red.shade50,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: Icon(Icons.delete_outline, color: Colors.red.shade700, size: 20),
                                onPressed: () {
                                  _showDeleteConfirmation(context, meter.meterId, meter.meterName);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (meter.accountNumber != null && meter.accountNumber!.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Divider(height: 1, color: Color(0xFFF0F4F2), thickness: 1.5),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F0E5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.account_balance_wallet_outlined, size: 16, color: Color(0xFF0C9B6A)),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'رقم الحساب:',
                              style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                meter.accountNumber!,
                                textAlign: TextAlign.end,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          } else if (state is MeterError) {
            return Center(child: Text('Error: \${state.message}', style: const TextStyle(color: Colors.red)));
          }
          return Center(child: Text(context.tr('initialize_start')));
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        heroTag: 'add_meter_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditMeterScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(context.tr('meters'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String meterId, String meterName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(context.tr('delete_meter'), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text('${context.tr('delete_meter_confirm')}$meterName؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            onPressed: () {
              context.read<MeterBloc>().add(DeleteMeter(meterId));
              Navigator.pop(ctx);
            },
            child: Text(context.tr('delete'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
