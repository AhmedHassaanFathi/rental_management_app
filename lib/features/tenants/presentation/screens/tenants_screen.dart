import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/date_formatter.dart';
import '../bloc/tenant_bloc.dart';
import '../bloc/tenant_state.dart';
import '../bloc/tenant_event.dart';
import 'add_edit_tenant_screen.dart';
import 'tenant_details_screen.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../reports/domain/usecases/calculate_tenant_utilities_usecase.dart';

class TenantsScreen extends StatelessWidget {
  final CalculateTenantUtilitiesUseCase calculateTenantUtilitiesUseCase;

  const TenantsScreen({super.key, required this.calculateTenantUtilitiesUseCase});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.tr('tenants'),
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 22),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: BlocBuilder<TenantBloc, TenantState>(
        builder: (context, state) {
          if (state is TenantLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.black87));
          } else if (state is TenantLoaded) {
            if (state.tenants.isEmpty) {
              return Center(child: Text(context.tr('no_tenants'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)));
            }
            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 100, top: 8), // Padding for FAB
              itemCount: state.tenants.length,
              itemBuilder: (context, index) {
                final tenant = state.tenants[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TenantDetailsScreen(
                          tenant: tenant,
                          calculateTenantUtilitiesUseCase: calculateTenantUtilitiesUseCase,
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
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: const Color(0xFFF5F7F6),
                          backgroundImage: const NetworkImage('https://ui-avatars.com/api/?name=Tenant&background=random'),
                          child: Text(
                            tenant.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 20),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tenant.name,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.black87),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${context.tr('rent')}${tenant.currentRent.toStringAsFixed(0)}',
                                style: const TextStyle(color: Color(0xFF0C9B6A), fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${context.tr('since')}${DateFormatter.formatMonthYear(tenant.rentStartDate)}',
                                style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              style: IconButton.styleFrom(backgroundColor: const Color(0xFFF5F7F6)),
                              icon: const Icon(Icons.edit_outlined, color: Colors.black87, size: 20),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddEditTenantScreen(tenant: tenant),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              style: IconButton.styleFrom(backgroundColor: Colors.red.shade50),
                              icon: Icon(Icons.delete_outline, color: Colors.red.shade700, size: 20),
                              onPressed: () {
                                _showDeleteConfirmation(context, tenant.tenantId, tenant.name);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is TenantError) {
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
        heroTag: 'add_tenant_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditTenantScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(context.tr('tenants'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String tenantId, String tenantName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(context.tr('delete_tenant'), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text('${context.tr('delete_tenant_confirm')}$tenantName؟'),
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
              context.read<TenantBloc>().add(DeleteTenant(tenantId));
              Navigator.pop(ctx);
            },
            child: Text(context.tr('delete'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
