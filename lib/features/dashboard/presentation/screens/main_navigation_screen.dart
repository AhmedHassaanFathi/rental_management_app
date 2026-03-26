import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import '../../../tenants/presentation/screens/tenants_screen.dart';
import '../../../meters/presentation/screens/meters_screen.dart';
import '../../../readings/presentation/screens/readings_screen.dart';
import '../../../settings/presentation/screens/utility_prices_screen.dart';
import '../../../reports/presentation/screens/reports_screen.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../reports/domain/usecases/calculate_tenant_utilities_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../meters/presentation/bloc/meter_bloc.dart';
import '../../../readings/presentation/bloc/reading_bloc.dart';
import '../../../settings/presentation/bloc/prices_bloc.dart';
import '../../../tenants/presentation/bloc/tenant_bloc.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    // We instantiate the usecase here so it can be passed to Screens that need it.
    // In a real app with get_it, we would just use getIt<CalculateTenantUtilitiesUseCase>()
    final calculateUseCase = CalculateTenantUtilitiesUseCase(
      meterRepository: context.read<MeterBloc>().repository,
      readingRepository: context.read<ReadingBloc>().repository,
      pricesRepository: context.read<PricesBloc>().repository,
      tenantRepository: context.read<TenantBloc>().repository,
    );

    final List<Widget> screens = [
      DashboardScreen(calculateTenantUtilitiesUseCase: calculateUseCase),
      TenantsScreen(calculateTenantUtilitiesUseCase: calculateUseCase),
      const MetersScreen(),
      const ReadingsScreen(),
      ReportsScreen(calculateTenantUtilitiesUseCase: calculateUseCase),
      const UtilityPricesScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: context.tr('dashboard'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people),
            label: context.tr('tenants'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.electric_meter),
            label: context.tr('meters'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long),
            label: context.tr('readings'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart),
            label: context.tr('reports'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: context.tr('settings'),
          ),
        ],
      ),
    );
  }
}
