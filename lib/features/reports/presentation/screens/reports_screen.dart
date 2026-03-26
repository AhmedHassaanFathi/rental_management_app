import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../tenants/presentation/bloc/tenant_bloc.dart';
import '../../../tenants/presentation/bloc/tenant_state.dart';
import '../../../tenants/domain/entities/tenant.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/tenant_utility_report.dart';
import '../../domain/usecases/calculate_tenant_utilities_usecase.dart';

class ReportsScreen extends StatefulWidget {
  final CalculateTenantUtilitiesUseCase calculateTenantUtilitiesUseCase;

  const ReportsScreen({super.key, required this.calculateTenantUtilitiesUseCase});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now();
  String? _selectedTenantId;
  final Map<String, double> _tenantDues = {};

  Future<void> _selectMonthYear(BuildContext context, bool isFrom) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _fromDate : _toDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
          if (_toDate.isBefore(_fromDate)) _toDate = _fromDate;
        } else {
          _toDate = picked;
          if (_fromDate.isAfter(_toDate)) _fromDate = _toDate;
        }
      });
    }
  }

  void _showAddDuesDialog(String tenantId) {
    final currentDues = _tenantDues[tenantId] ?? 0.0;
    final controller = TextEditingController(text: currentDues > 0 ? currentDues.toString() : '');
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(context.tr('add_dues')),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.tr('enter_dues_amount'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(controller.text) ?? 0.0;
                setState(() {
                  _tenantDues[tenantId] = val;
                });
                Navigator.pop(ctx);
              },
              child: Text(context.tr('save')),
            ),
          ],
        );
      },
    );
  }

  Future<TenantUtilityReport> _getAggregatedReport(Tenant tenant) async {
    double baseRent = 0;
    double electricityCost = 0;
    double waterCost = 0;
    double gasCost = 0;
    double electricityUsage = 0;
    double waterUsage = 0;
    double gasUsage = 0;
    double totalAmount = 0;

    DateTime current = DateTime(_fromDate.year, _fromDate.month);
    final end = DateTime(_toDate.year, _toDate.month);

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      final report = await widget.calculateTenantUtilitiesUseCase(tenant, current.month, current.year);
      baseRent += report.baseRent;
      electricityCost += report.electricityCost;
      waterCost += report.waterCost;
      gasCost += report.gasCost;
      electricityUsage += report.electricityUsage;
      waterUsage += report.waterUsage;
      gasUsage += report.gasUsage;
      totalAmount += report.totalAmount;

      current = DateTime(current.year, current.month + 1);
    }
    
    return TenantUtilityReport(
      baseRent: baseRent,
      electricityCost: electricityCost,
      waterCost: waterCost,
      gasCost: gasCost,
      electricityUsage: electricityUsage,
      waterUsage: waterUsage,
      gasUsage: gasUsage,
      totalAmount: totalAmount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5F0E5), // Soft mint green background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.tr('monthly_reports'),
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 22),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.black54),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.tr('export_pdf_soon'))),
              );
            },
            tooltip: context.tr('export_pdf'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(context),
          const SizedBox(height: 8),
          Expanded(child: _buildReportsList()),
        ],
      ),
    );
  }

  bool _isFilterExpanded = false;

  Widget _buildFilterSection(BuildContext context) {
    String tenantName = context.tr('all_tenants');
    if (_selectedTenantId != null) {
      final tenantState = context.read<TenantBloc>().state;
      if (tenantState is TenantLoaded) {
        final t = tenantState.tenants.where((e) => e.tenantId == _selectedTenantId).firstOrNull;
        if (t != null) tenantName = t.name;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: () {
              setState(() {
                _isFilterExpanded = !_isFilterExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFF5F7F6), borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.tune, color: Colors.black87),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tenantName,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${DateFormatter.formatMonthYear(_fromDate)}  →  ${DateFormatter.formatMonthYear(_toDate)}',
                          style: const TextStyle(color: Color(0xFF0C9B6A), fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Icon(_isFilterExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.black54),
                ],
              ),
            ),
          ),
          if (_isFilterExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  const Divider(color: Colors.black12, height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectMonthYear(context, true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F7F6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.tr('from_month'), style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(DateFormatter.formatMonthYear(_fromDate), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectMonthYear(context, false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F7F6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.tr('to_month'), style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(DateFormatter.formatMonthYear(_toDate), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<TenantBloc, TenantState>(
                    builder: (context, state) {
                      if (state is TenantLoaded) {
                        final tenantItems = state.tenants.map((t) => DropdownMenuItem(value: t.tenantId, child: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)))).toList();
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              hint: Text(context.tr('all_tenants'), style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                              value: _selectedTenantId,
                              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
                              items: [
                                DropdownMenuItem(value: null, child: Text(context.tr('all_tenants'), style: const TextStyle(fontWeight: FontWeight.w800))),
                                ...tenantItems,
                              ],
                              onChanged: (val) {
                                setState(() {
                                  _selectedTenantId = val;
                                });
                              },
                            ),
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReportsList() {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, state) {
        if (state is TenantLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.black87));
        } else if (state is TenantLoaded) {
          final filteredTenants = _selectedTenantId == null ? state.tenants : state.tenants.where((t) => t.tenantId == _selectedTenantId).toList();

          if (filteredTenants.isEmpty) {
            return Center(child: Text(context.tr('no_active_tenants'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: filteredTenants.length,
            itemBuilder: (context, index) {
              final tenant = filteredTenants[index];

              return FutureBuilder<TenantUtilityReport>(
                future: _getAggregatedReport(tenant),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      padding: const EdgeInsets.all(40.0),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                      child: const Center(child: CircularProgressIndicator(color: Colors.black87)),
                    );
                  }

                  if (snapshot.hasError) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                      child: Text('Error computing utilities: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                    );
                  }

                  final report = snapshot.data ?? TenantUtilityReport.empty(tenant.currentRent);
                  final dues = _tenantDues[tenant.tenantId] ?? 0.0;
                  final grandTotal = report.totalAmount + dues;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: const Color(0xFFF5F7F6),
                          backgroundImage: const NetworkImage('https://ui-avatars.com/api/?name=Tenant&background=random'),
                          child: const Icon(Icons.person, color: Colors.black54),
                        ),
                        title: Text(tenant.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.black87)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            '+ ${grandTotal.toStringAsFixed(2)} EGP',
                            style: const TextStyle(
                              color: Color(0xFF0C9B6A), // A nice dark green matching the neo theme
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        iconColor: Colors.black87,
                        collapsedIconColor: Colors.black54,
                        childrenPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFFF5E), // Neo-brutalism yellow accent
                              borderRadius: BorderRadius.circular(24),
                            ),
                            width: double.infinity,
                            child: Column(
                              children: [
                                Text(
                                  context.tr('total_amount').toUpperCase(),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.black45, letterSpacing: 1.5),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${grandTotal.toStringAsFixed(2)} EGP',
                                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: -1.0),
                                ),
                                if (dues > 0) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    '+ ${dues.toStringAsFixed(2)} EGP ${context.tr('dues')}',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black54),
                                  ),
                                ]
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildReportRow(context.tr('base_rent'), '${report.baseRent.toStringAsFixed(2)} EGP', icon: Icons.home_outlined),
                          _buildReportRow('${context.tr('electricity_label')} (${report.electricityUsage.toStringAsFixed(1)} kWh)', '${report.electricityCost.toStringAsFixed(2)} EGP', icon: Icons.electrical_services_outlined),
                          _buildReportRow('${context.tr('water_label')} (${report.waterUsage.toStringAsFixed(1)} m³)', '${report.waterCost.toStringAsFixed(2)} EGP', icon: Icons.water_drop_outlined),
                          _buildReportRow('${context.tr('gas_label')} (${report.gasUsage.toStringAsFixed(1)} m³)', '${report.gasCost.toStringAsFixed(2)} EGP', icon: Icons.local_fire_department_outlined),
                          if (dues > 0) ...[
                            _buildReportRow(context.tr('dues'), '${dues.toStringAsFixed(2)} EGP', icon: Icons.error_outline),
                          ],
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    backgroundColor: const Color(0xFFF5F7F6),
                                    foregroundColor: Colors.black87,
                                    padding: const EdgeInsets.symmetric(vertical: 18),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  ),
                                  onPressed: () => _showAddDuesDialog(tenant.tenantId),
                                  icon: const Icon(Icons.add_circle_outline, size: 20),
                                  label: Text(context.tr('add_dues'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.black, // Dark button for contrast
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 18),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  ),
                                  onPressed: () {
                                     ScaffoldMessenger.of(context).showSnackBar(
                                       SnackBar(content: Text('${context.tr('sending_invoice')}${tenant.name}')),
                                     );
                                  },
                                  icon: const Icon(Icons.send, size: 20),
                                  label: Text(context.tr('send_invoice'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        } else if (state is TenantError) {
          return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildReportRow(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7F6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, size: 18, color: Colors.black87),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
