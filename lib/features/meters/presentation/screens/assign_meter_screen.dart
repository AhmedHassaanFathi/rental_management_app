import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/meter.dart';
import '../../domain/entities/meter_tenant.dart';
import '../bloc/meter_bloc.dart';
import '../bloc/meter_event.dart';
import '../../../tenants/presentation/bloc/tenant_bloc.dart';
import '../../../tenants/presentation/bloc/tenant_state.dart';

class AssignMeterScreen extends StatefulWidget {
  final Meter meter;
  final List<MeterTenant> existingAssignments;

  const AssignMeterScreen({super.key, required this.meter, required this.existingAssignments});

  @override
  State<AssignMeterScreen> createState() => _AssignMeterScreenState();
}

class _AssignMeterScreenState extends State<AssignMeterScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedTenantId;
  late TextEditingController _percentageController;

  @override
  void initState() {
    super.initState();
    _percentageController = TextEditingController(text: '100');
  }

  @override
  void dispose() {
    _percentageController.dispose();
    super.dispose();
  }

  void _assignMeter() {
    if (_formKey.currentState!.validate() && _selectedTenantId != null) {
      final percentage = double.tryParse(_percentageController.text) ?? 100.0;
      
      final newAssignment = MeterTenant(
        id: const Uuid().v4(),
        meterId: widget.meter.meterId,
        tenantId: _selectedTenantId!,
        percentage: percentage,
      );

      context.read<MeterBloc>().add(AssignMeterToTenant(newAssignment));
      Navigator.pop(context);
    } else if (_selectedTenantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a tenant')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Assign "${widget.meter.meterName}"'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Select a tenant to link this meter to. Specify the percentage of consumption they are responsible for (e.g. 50 for shared, 100 for dedicated).'),
              const SizedBox(height: 24),
              
              BlocBuilder<TenantBloc, TenantState>(
                builder: (context, state) {
                  if (state is TenantLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is TenantLoaded) {
                    if (state.tenants.isEmpty) {
                      return const Text('No tenants available.');
                    }

                    // Filter out tenants who are already assigned to this meter if they have 100%?
                    // For simplicity, just show all active tenants.
                    final tenantItems = state.tenants.map((tenant) {
                      return DropdownMenuItem(
                        value: tenant.tenantId,
                        child: Text(tenant.name),
                      );
                    }).toList();

                    return DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Select Tenant'),
                      initialValue: _selectedTenantId,
                      items: tenantItems,
                      onChanged: (value) {
                        setState(() {
                          _selectedTenantId = value;
                        });
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _percentageController,
                decoration: const InputDecoration(labelText: 'Percentage Share (%)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  final val = double.tryParse(value);
                  if (val == null || val <= 0 || val > 100) return 'Must be between 0 and 100';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: _assignMeter,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Assign Sub-Meter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
