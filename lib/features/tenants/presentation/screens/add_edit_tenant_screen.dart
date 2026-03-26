import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/tenant.dart';
import '../bloc/tenant_bloc.dart';
import '../bloc/tenant_event.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/localization/app_localizations.dart';

class AddEditTenantScreen extends StatefulWidget {
  final Tenant? tenant; // If null, user is adding. If provided, user is editing.

  const AddEditTenantScreen({super.key, this.tenant});

  @override
  State<AddEditTenantScreen> createState() => _AddEditTenantScreenState();
}

class _AddEditTenantScreenState extends State<AddEditTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _initialRentController;
  late TextEditingController _currentRentController;
  late DateTime _rentStartDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tenant?.name ?? '');
    _phoneController = TextEditingController(text: widget.tenant?.phoneNumber ?? '');
    _initialRentController = TextEditingController(
        text: widget.tenant?.initialRent.toString() ?? '');
    _currentRentController = TextEditingController(
        text: widget.tenant?.currentRent.toString() ?? '');
    _rentStartDate = widget.tenant?.rentStartDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _initialRentController.dispose();
    _currentRentController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _rentStartDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _rentStartDate) {
      setState(() {
        _rentStartDate = picked;
      });
    }
  }

  void _saveTenant() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();
      final initialRent = double.tryParse(_initialRentController.text) ?? 0.0;
      final currentRent = double.tryParse(_currentRentController.text) ?? initialRent;

      if (widget.tenant == null) {
        // Add new tenant
        final newTenant = Tenant(
          tenantId: const Uuid().v4(),
          name: name,
          phoneNumber: phone,
          rentStartDate: _rentStartDate,
          initialRent: initialRent,
          currentRent: currentRent,
          createdAt: DateTime.now(),
        );
        context.read<TenantBloc>().add(AddTenant(newTenant));
      } else {
        // Edit existing tenant
        final updatedTenant = Tenant(
          tenantId: widget.tenant!.tenantId,
          name: name,
          phoneNumber: phone,
          rentStartDate: _rentStartDate,
          initialRent: initialRent,
          currentRent: currentRent,
          createdAt: widget.tenant!.createdAt,
        );
        context.read<TenantBloc>().add(UpdateTenant(updatedTenant));
      }

      Navigator.pop(context);
    }
  }

  InputDecoration _neoDecoration(String label, {String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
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
    final isEditing = widget.tenant != null;
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isEditing ? context.tr('edit_tenant') : context.tr('add_tenant'),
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
                  TextFormField(
                    controller: _nameController,
                    decoration: _neoDecoration(context.tr('tenant_name')),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
                    validator: (value) => value == null || value.isEmpty ? context.tr('required_field') : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    decoration: _neoDecoration(context.tr('phone_number')),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
                    keyboardType: TextInputType.phone,
                    validator: (value) => value == null || value.isEmpty ? context.tr('required_field') : null,
                  ),
                  const SizedBox(height: 16),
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
                              Text(context.tr('rent_start_date'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(DateFormatter.formatDate(_rentStartDate), style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black87, fontSize: 16)),
                            ],
                          ),
                          const Icon(Icons.calendar_month_outlined, color: Colors.black87),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _initialRentController,
                    decoration: _neoDecoration(context.tr('initial_rent')),
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0C9B6A), fontSize: 18), // Green rent
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) => value == null || value.isEmpty ? context.tr('required_field') : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _currentRentController,
                    decoration: _neoDecoration(context.tr('current_rent'), hintText: context.tr('leaves_empty')),
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0C9B6A), fontSize: 18),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveTenant,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(isEditing ? context.tr('save_changes') : context.tr('add_tenant'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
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
