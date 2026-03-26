import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/tenant.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../reports/domain/entities/tenant_utility_report.dart';
import '../../../reports/domain/usecases/calculate_tenant_utilities_usecase.dart';
import '../../../meters/presentation/bloc/meter_bloc.dart';
import '../../../meters/presentation/bloc/meter_state.dart';
import '../bloc/tenant_bloc.dart';
import '../bloc/tenant_event.dart';
import '../bloc/tenant_state.dart';

class TenantDetailsScreen extends StatelessWidget {
  final Tenant tenant;
  final CalculateTenantUtilitiesUseCase calculateTenantUtilitiesUseCase;

  const TenantDetailsScreen({super.key, required this.tenant, required this.calculateTenantUtilitiesUseCase});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tenant.name),
      ),
      body: BlocBuilder<TenantBloc, TenantState>(
        builder: (context, state) {
          Tenant currentTenant = tenant;
          if (state is TenantLoaded) {
            final t = state.tenants.where((t) => t.tenantId == tenant.tenantId).firstOrNull;
            if (t != null) currentTenant = t;
          }

          final monthsStayed = DateFormatter.calculateMonthsStayed(currentTenant.rentStartDate, DateTime.now());
          final displayMonths = monthsStayed < 1 ? 1 : monthsStayed;
          final totalRentPaid = displayMonths * currentTenant.currentRent;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionHeader(context, context.tr('personal_info')),
            _buildInfoCard(
              context,
              children: [
                _buildInfoRow(context.tr('name'), currentTenant.name),
                _buildInfoRow(context.tr('phone_number'), currentTenant.phoneNumber),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildSectionHeader(context, context.tr('rent_info')),
            _buildInfoCard(
              context,
              children: [
                _buildInfoRow(context.tr('rent_start_date'), DateFormatter.formatDate(currentTenant.rentStartDate)),
                _buildInfoRow(context.tr('months_stayed'), '$monthsStayed${context.tr('month_s')}'),
                const Divider(),
                _buildInfoRow(context.tr('initial_rent'), '${currentTenant.initialRent.toStringAsFixed(2)} EGP'),
                _buildInfoRow(context.tr('current_rent'), '${currentTenant.currentRent.toStringAsFixed(2)} EGP'),
                if (currentTenant.previousRent > 0) ...[
                  _buildInfoRow(context.tr('previous_rent_label'), '${currentTenant.previousRent.toStringAsFixed(2)} EGP'),
                  _buildInfoRow(context.tr('increase_percentage_display'), '${currentTenant.rentIncreasePercentage}%'),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _showRentIncreaseDialog(context, currentTenant),
                    icon: const Icon(Icons.arrow_upward, size: 16),
                    label: Text(context.tr('apply_rent_increase')),
                  ),
                ),
                const Divider(),
                // Display total estimated rent paid so far
                _buildInfoRow(context.tr('total_rent_paid_est'), '${totalRentPaid.toStringAsFixed(2)} EGP', isBold: true),
              ],
            ),
            const SizedBox(height: 16),

            _buildSectionHeader(context, context.tr('util_consump_title')),
            FutureBuilder<TenantUtilityReport>(
              future: calculateTenantUtilitiesUseCase(currentTenant, DateTime.now().month, DateTime.now().year),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Card(child: Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator())));
                }
                if (snapshot.hasError) {
                  return Card(child: Padding(padding: const EdgeInsets.all(16.0), child: Text('Error: ${snapshot.error}')));
                }
                
                final report = snapshot.data ?? TenantUtilityReport.empty(currentTenant.currentRent);
                return _buildInfoCard(
                  context,
                  children: [
                    _buildInfoRow(context.tr('electricity_usage'), '${report.electricityUsage.toStringAsFixed(1)} kWh'),
                    _buildInfoRow(context.tr('water_usage'), '${report.waterUsage.toStringAsFixed(1)} m³'),
                    _buildInfoRow(context.tr('gas_usage'), '${report.gasUsage.toStringAsFixed(1)} m³'),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            _buildSectionHeader(context, context.tr('monthly_payment_summary')),
            FutureBuilder<TenantUtilityReport>(
              future: calculateTenantUtilitiesUseCase(currentTenant, DateTime.now().month, DateTime.now().year),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Card(child: Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator())));
                }
                if (snapshot.hasError) {
                  return Card(child: Padding(padding: const EdgeInsets.all(16.0), child: Text('Error: ${snapshot.error}')));
                }
                
                final report = snapshot.data ?? TenantUtilityReport.empty(currentTenant.currentRent);
                return _buildInfoCard(
                  context,
                  children: [
                    _buildInfoRow(context.tr('rent_label'), '${report.baseRent.toStringAsFixed(2)} EGP'),
                    _buildInfoRow(context.tr('electricity_label'), '${report.electricityCost.toStringAsFixed(2)} EGP'),
                    _buildInfoRow(context.tr('water_label'), '${report.waterCost.toStringAsFixed(2)} EGP'),
                    _buildInfoRow(context.tr('gas_label'), '${report.gasCost.toStringAsFixed(2)} EGP'),
                    const Divider(),
                    _buildInfoRow(context.tr('total_label'), '${report.totalAmount.toStringAsFixed(2)} EGP', isBold: true),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            _buildSectionHeader(context, context.tr('linked_meters_title')),
            BlocBuilder<MeterBloc, MeterState>(
              builder: (context, state) {
                if (state is MeterLoaded) {
                  // This requires a more complex join if we just use the bloc state,
                  // since meter state just has all meters. Better would be to filter meters 
                  // whose IDs appear in a tenants assignments, but right now the screen is sync.
                  // For simplicity, we can leave this as a placeholder, or fetch assignments.
                  return _buildInfoCard(
                    context,
                    children: [
                      Text(context.tr('no_meters_linked'), style: const TextStyle(color: Colors.grey)),
                    ],
                  );
                }
                return const Card(child: Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator())));
              },
            ),
          ],
        ),
      );
    },
  ),
);
}

  void _showRentIncreaseDialog(BuildContext context, Tenant currentTenant) {
    final TextEditingController percentageController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.tr('apply_rent_increase')),
          content: TextField(
            controller: percentageController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.tr('increase_percentage_label'),
              suffixText: '%',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.tr('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                final percentage = double.tryParse(percentageController.text) ?? 0.0;
                if (percentage > 0) {
                  final increaseValue = currentTenant.currentRent * (percentage / 100);
                  final newRent = currentTenant.currentRent + increaseValue;
                  
                  final updatedTenant = Tenant(
                    tenantId: currentTenant.tenantId,
                    name: currentTenant.name,
                    phoneNumber: currentTenant.phoneNumber,
                    rentStartDate: currentTenant.rentStartDate,
                    initialRent: currentTenant.initialRent,
                    currentRent: newRent,
                    previousRent: currentTenant.currentRent,
                    rentIncreasePercentage: percentage,
                    createdAt: currentTenant.createdAt,
                  );
                  
                  context.read<TenantBloc>().add(UpdateTenant(updatedTenant));
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.tr('rent_increased_success')),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
                Navigator.pop(dialogContext);
              },
              child: Text(context.tr('save_changes')),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
