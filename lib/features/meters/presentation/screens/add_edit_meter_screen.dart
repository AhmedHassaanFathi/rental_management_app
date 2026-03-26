import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/meter.dart';
import '../bloc/meter_bloc.dart';
import '../bloc/meter_event.dart';
import '../bloc/meter_state.dart';
import '../../../tenants/presentation/bloc/tenant_bloc.dart';
import '../../../tenants/presentation/bloc/tenant_state.dart';
import '../../../../core/localization/app_localizations.dart';

class AddEditMeterScreen extends StatefulWidget {
  final Meter? meter; // If null, user is adding. If provided, user is editing.

  const AddEditMeterScreen({super.key, this.meter});

  @override
  State<AddEditMeterScreen> createState() => _AddEditMeterScreenState();
}

class _AddEditMeterScreenState extends State<AddEditMeterScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _accountNumberController;
  String _selectedType = 'water';
  bool _isSubMeter = false;
  String? _parentMeterId;
  String? _selectedTenantId;
  Map<String, double> _sharedPercentages = {};
  String? _selectedSharedTenantId;
  final TextEditingController _sharedPercentageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.meter?.meterName ?? '');
    _accountNumberController = TextEditingController(text: widget.meter?.accountNumber ?? '');
    _selectedType = widget.meter?.meterType.toLowerCase() ?? 'water';
    _isSubMeter = widget.meter?.isSubMeter ?? false;
    _parentMeterId = widget.meter?.parentMeterId;
    _selectedTenantId = widget.meter?.tenantId;
    _sharedPercentages = Map.from(widget.meter?.sharedPercentages ?? {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _accountNumberController.dispose();
    _sharedPercentageController.dispose();
    super.dispose();
  }

  void _saveMeter() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final accountNumber = _accountNumberController.text.trim();

      if (!(_selectedType == 'water' && _selectedTenantId == null)) {
        _sharedPercentages.clear();
      }

      if (widget.meter == null) {
        // Add new meter
        final newMeter = Meter(
          meterId: const Uuid().v4(),
          meterName: name,
          meterType: _selectedType,
          isSubMeter: _isSubMeter,
          parentMeterId: _isSubMeter ? _parentMeterId : null,
          tenantId: _selectedTenantId,
          sharedPercentages: _sharedPercentages,
          createdAt: DateTime.now(),
          accountNumber: accountNumber.isEmpty ? null : accountNumber,
        );
        context.read<MeterBloc>().add(AddMeter(newMeter));
      } else {
        // Edit existing meter
        final updatedMeter = Meter(
          meterId: widget.meter!.meterId,
          meterName: name,
          meterType: _selectedType,
          isSubMeter: _isSubMeter,
          parentMeterId: _isSubMeter ? _parentMeterId : null,
          tenantId: _selectedTenantId,
          sharedPercentages: _sharedPercentages,
          createdAt: widget.meter!.createdAt,
          accountNumber: accountNumber.isEmpty ? null : accountNumber,
        );
        context.read<MeterBloc>().add(UpdateMeter(updatedMeter));
      }

      Navigator.pop(context);
    }
  }

  InputDecoration _neoDecoration(String label, {String? helperText, String? suffixText, bool isDense = false, Color? fillColor}) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      suffixText: suffixText,
      filled: true,
      fillColor: fillColor ?? const Color(0xFFF5F7F6),
      labelStyle: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
      floatingLabelStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.black87, width: 2)),
      contentPadding: isDense ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12) : const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      isDense: isDense,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.meter != null;
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isEditing ? 'تعديل العداد' : 'إضافة عداد',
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
                  DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      decoration: _neoDecoration('نوع العداد'),
                      icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
                      items: const [
                        DropdownMenuItem(value: 'water', child: Text('مياه', style: TextStyle(fontWeight: FontWeight.w600))),
                        DropdownMenuItem(value: 'electricity', child: Text('كهرباء', style: TextStyle(fontWeight: FontWeight.w600))),
                        DropdownMenuItem(value: 'gas', child: Text('غاز', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      onChanged: (value) {
                        setState(() {
                          if (value != null) _selectedType = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    decoration: _neoDecoration('اسم العداد / المعرف'),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
                    validator: (value) => value == null || value.isEmpty ? 'حقل مطلوب' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _accountNumberController,
                    decoration: _neoDecoration('رقم الحساب (اختياري)'),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<TenantBloc, TenantState>(
                    builder: (context, state) {
                      if (state is TenantLoaded) {
                        final tenantItems = state.tenants.map((tenant) {
                          return DropdownMenuItem(
                            value: tenant.tenantId,
                            child: Text(tenant.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          );
                        }).toList();

                        final hasValidValue = _selectedTenantId != null &&
                            state.tenants.any((t) => t.tenantId == _selectedTenantId);

                        return DropdownButtonHideUnderline(
                          child: DropdownButtonFormField<String>(
                            decoration: _neoDecoration('تعيين لمستأجر (اختياري)'),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
                            initialValue: hasValidValue ? _selectedTenantId : null,
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('بدون مستأجر', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                              ),
                              ...tenantItems,
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedTenantId = value;
                              });
                            },
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                  if (_selectedType == 'water' && _selectedTenantId == null) ...[
                     const SizedBox(height: 24),
                     BlocBuilder<TenantBloc, TenantState>(
                       builder: (context, state) {
                         if (state is TenantLoaded && state.tenants.isNotEmpty) {
                           return Container(
                             padding: const EdgeInsets.all(20.0),
                             decoration: BoxDecoration(
                               color: const Color(0xFFF5F7F6), // Light gray background
                               borderRadius: BorderRadius.circular(24),
                             ),
                             child: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Text(
                                   'نسب المستأجرين للعداد المشترك',
                                   style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                     fontWeight: FontWeight.w800,
                                     color: Colors.black87,
                                     fontSize: 15,
                                   ),
                                 ),
                                 const SizedBox(height: 12),
                                 ..._sharedPercentages.entries.map((entry) {
                                   final matchingTenants = state.tenants.where((t) => t.tenantId == entry.key).toList();
                                   final tenantName = matchingTenants.isNotEmpty ? matchingTenants.first.name : 'مستأجر غير معروف';
                                   return Container(
                                     margin: const EdgeInsets.only(bottom: 8),
                                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                     decoration: BoxDecoration(
                                       color: Colors.white,
                                       borderRadius: BorderRadius.circular(16),
                                       boxShadow: [
                                         BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                                       ],
                                     ),
                                     child: Row(
                                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                       children: [
                                         Column(
                                           crossAxisAlignment: CrossAxisAlignment.start,
                                           children: [
                                             Text(tenantName, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87)),
                                             Text('%${entry.value}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0C9B6A))),
                                           ],
                                         ),
                                         IconButton(
                                           icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                           onPressed: () {
                                             setState(() {
                                               _sharedPercentages.remove(entry.key);
                                             });
                                           },
                                         ),
                                       ],
                                     ),
                                   );
                                 }),
                                 if (_sharedPercentages.isNotEmpty) const SizedBox(height: 16),
                                 Builder(
                                   builder: (context) {
                                     final availableTenants = state.tenants.where((t) => !_sharedPercentages.containsKey(t.tenantId)).toList();
                                     
                                     String? sharedTenantId = _selectedSharedTenantId;
                                     if (sharedTenantId != null && !availableTenants.any((t) => t.tenantId == sharedTenantId)) {
                                       sharedTenantId = null;
                                       WidgetsBinding.instance.addPostFrameCallback((_) {
                                         if (mounted) {
                                           setState(() => _selectedSharedTenantId = null);
                                         }
                                       });
                                     }
 
                                     if (availableTenants.isEmpty) {
                                       return const Text('تم إضافة جميع المستأجرين', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54));
                                     }
 
                                     return Row(
                                       crossAxisAlignment: CrossAxisAlignment.start,
                                       children: [
                                         Expanded(
                                           flex: 2,
                                           child: DropdownButtonHideUnderline(
                                             child: DropdownButtonFormField<String>(
                                               isExpanded: true,
                                               decoration: _neoDecoration('اختر', isDense: true, fillColor: Colors.white),
                                               icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
                                               value: sharedTenantId,
                                               items: availableTenants.map((t) => DropdownMenuItem(value: t.tenantId, child: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)))).toList(),
                                               onChanged: (val) {
                                                 setState(() {
                                                   _selectedSharedTenantId = val;
                                                 });
                                               },
                                             ),
                                           ),
                                         ),
                                         const SizedBox(width: 12),
                                         Expanded(
                                           flex: 1,
                                           child: TextFormField(
                                             controller: _sharedPercentageController,
                                             style: const TextStyle(fontWeight: FontWeight.w700),
                                             decoration: _neoDecoration('النسبة', suffixText: '%', isDense: true, fillColor: Colors.white),
                                             keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                           ),
                                         ),
                                         const SizedBox(width: 12),
                                         Container(
                                           height: 48,
                                           width: 48,
                                           decoration: BoxDecoration(
                                             color: Colors.black, // Dark accent
                                             borderRadius: BorderRadius.circular(16),
                                           ),
                                           child: IconButton(
                                             padding: EdgeInsets.zero,
                                             onPressed: () {
                                               if (_selectedSharedTenantId != null && _sharedPercentageController.text.isNotEmpty) {
                                                 final val = double.tryParse(_sharedPercentageController.text) ?? 0.0;
                                                 if (val > 0) {
                                                   setState(() {
                                                     _sharedPercentages[_selectedSharedTenantId!] = val;
                                                     _selectedSharedTenantId = null;
                                                     _sharedPercentageController.clear();
                                                   });
                                                 }
                                               }
                                             },
                                             icon: const Icon(Icons.add, color: Colors.white, size: 24),
                                           ),
                                         ),
                                       ],
                                     );
                                   },
                                 ),
                               ],
                             ),
                           );
                         }
                         return const SizedBox.shrink();
                       },
                     ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7F6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SwitchListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Text(context.tr('is_sub_meter'), style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black87)),
                      subtitle: Text(context.tr('sub_meter_desc'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                      activeColor: Colors.black,
                      activeTrackColor: const Color(0xFFEFFF5E), // Neo yellow!
                      value: _isSubMeter,
                      onChanged: (value) {
                        setState(() {
                          _isSubMeter = value;
                          if (!value) {
                            _parentMeterId = null;
                          }
                        });
                      },
                    ),
                  ),
                  if (_isSubMeter) ...[
                    const SizedBox(height: 20),
                    BlocBuilder<MeterBloc, MeterState>(
                      builder: (context, state) {
                        if (state is MeterLoaded) {
                          // Only show main meters of the same selected type that do not already have a sub-meter
                          final mainMeters = state.meters
                              .where((m) => 
                                !m.isSubMeter && 
                                m.meterType.toLowerCase() == _selectedType.toLowerCase() && 
                                m.meterId != widget.meter?.meterId &&
                                !state.meters.any((sub) => sub.isSubMeter && sub.parentMeterId == m.meterId && sub.meterId != widget.meter?.meterId)
                              )
                              .toList();
  
                          final meterItems = mainMeters.map((meter) {
                            return DropdownMenuItem(
                              value: meter.meterId,
                              child: Text(meter.meterName, style: const TextStyle(fontWeight: FontWeight.w600)),
                            );
                          }).toList();
  
                          final hasValidValue = _parentMeterId != null &&
                              mainMeters.any((m) => m.meterId == _parentMeterId);
  
                          return DropdownButtonHideUnderline(
                            child: DropdownButtonFormField<String>(
                              decoration: _neoDecoration('العداد الرئيسي', helperText: 'اختر العداد الرئيسي الذي يتبع له هذا العداد'),
                              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
                              initialValue: hasValidValue ? _parentMeterId : null,
                              items: meterItems,
                              onChanged: (value) {
                                setState(() {
                                  _parentMeterId = value;
                                });
                              },
                              validator: (value) => _isSubMeter && (value == null || value.isEmpty)
                                  ? 'مطلوب اختيار العداد الرئيسي'
                                  : null,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveMeter,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(isEditing ? 'حفظ التعديلات' : 'إضافة عداد', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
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
