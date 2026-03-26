import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../tenants/presentation/bloc/tenant_bloc.dart';
import '../../../tenants/presentation/bloc/tenant_state.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../reports/domain/entities/tenant_utility_report.dart';
import '../../../reports/domain/usecases/calculate_tenant_utilities_usecase.dart';

class DashboardScreen extends StatelessWidget {
  final CalculateTenantUtilitiesUseCase calculateTenantUtilitiesUseCase;

  const DashboardScreen({super.key, required this.calculateTenantUtilitiesUseCase});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('dashboard')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('overview'),
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            BlocBuilder<TenantBloc, TenantState>(
              builder: (context, state) {
                if (state is TenantLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TenantLoaded) {
                  final activeTenants = state.tenants.length;
                  
                  return FutureBuilder<List<TenantUtilityReport>>(
                    future: Future.wait(
                      state.tenants.map(
                        (tenant) => calculateTenantUtilitiesUseCase(tenant, DateTime.now().month, DateTime.now().year)
                      )
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      final reports = snapshot.data ?? [];
                      
                      double totalRentAndUtilities = 0;
                      double totalElectricityUsage = 0;
                      double totalWaterUsage = 0;
                      double totalGasUsage = 0;
                      
                      for (var report in reports) {
                        totalRentAndUtilities += report.totalAmount;
                        totalElectricityUsage += report.electricityUsage;
                        totalWaterUsage += report.waterUsage;
                        totalGasUsage += report.gasUsage;
                      }

                      return Column(
                         crossAxisAlignment: CrossAxisAlignment.stretch,
                         children: [
                           Row(
                             children: [
                               Expanded(
                                 child: _buildSummaryCard(
                                   context,
                                   title: context.tr('active_tenants'),
                                   value: activeTenants.toString(),
                                   icon: Icons.people,
                                   color: Colors.blue,
                                 ),
                               ),
                               const SizedBox(width: 16),
                               Expanded(
                                 child: _buildSummaryCard(
                                   context,
                                   title: context.tr('monthly_rent'),
                                   value: '${totalRentAndUtilities.toStringAsFixed(0)} EGP',
                                   icon: Icons.attach_money,
                                   color: Colors.green,
                                 ),
                               ),
                             ],
                           ),
                           const SizedBox(height: 16),
                           Text(
                             context.tr('utility_consumption'),
                             style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                           ),
                           const SizedBox(height: 16),
                           _buildSummaryCard(
                             context,
                             title: context.tr('total_electricity'),
                             value: '${totalElectricityUsage.toStringAsFixed(1)} kWh',
                             icon: Icons.electrical_services,
                             color: Colors.orange,
                           ),
                           const SizedBox(height: 16),
                           _buildSummaryCard(
                             context,
                             title: context.tr('total_water'),
                             value: '${totalWaterUsage.toStringAsFixed(1)} m³',
                             icon: Icons.water_drop,
                             color: Colors.blueAccent,
                           ),
                           const SizedBox(height: 16),
                           _buildSummaryCard(
                             context,
                             title: context.tr('total_gas'),
                             value: '${totalGasUsage.toStringAsFixed(1)} m³',
                             icon: Icons.local_fire_department,
                             color: Colors.redAccent,
                           ),
                         ],
                      );
                    }
                  );
                } else if (state is TenantError) {
                  return Text('Error loading tenants: ${state.message}');
                }
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
