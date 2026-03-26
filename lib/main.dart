import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';

import 'features/tenants/data/datasources/tenant_remote_data_source.dart';
import 'features/tenants/data/repositories/tenant_repository_impl.dart';
import 'features/tenants/presentation/bloc/tenant_bloc.dart';
import 'features/tenants/presentation/bloc/tenant_event.dart';

import 'features/meters/data/datasources/meter_remote_data_source.dart';
import 'features/meters/data/repositories/meter_repository_impl.dart';
import 'features/meters/presentation/bloc/meter_bloc.dart';
import 'features/meters/presentation/bloc/meter_event.dart';

import 'features/readings/data/datasources/meter_reading_remote_data_source.dart';
import 'features/readings/data/repositories/meter_reading_repository_impl.dart';
import 'features/readings/presentation/bloc/reading_bloc.dart';

import 'features/settings/data/datasources/utility_prices_remote_data_source.dart';
import 'features/settings/data/repositories/utility_prices_repository_impl.dart';
import 'features/settings/presentation/bloc/prices_bloc.dart';
import 'features/settings/presentation/bloc/prices_event.dart';

import 'features/settings/presentation/bloc/settings_cubit.dart';
import 'features/settings/presentation/bloc/settings_state.dart';
import 'core/localization/app_localizations.dart';
import 'features/dashboard/presentation/screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init failed or already initialized: $e');
  }

  runApp(const RentalManagementApp());
}

class RentalManagementApp extends StatelessWidget {
  const RentalManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TenantBloc(
            repository: TenantRepositoryImpl(
              remoteDataSource: TenantRemoteDataSourceImpl(
                firestore: firestore,
              ),
            ),
          )..add(LoadTenants()),
        ),
        BlocProvider(
          create: (_) => MeterBloc(
            repository: MeterRepositoryImpl(
              remoteDataSource: MeterRemoteDataSourceImpl(firestore: firestore),
            ),
          )..add(LoadMeters()),
        ),
        BlocProvider(
          create: (_) => ReadingBloc(
            repository: MeterReadingRepositoryImpl(
              remoteDataSource: MeterReadingRemoteDataSourceImpl(
                firestore: firestore,
              ),
            ),
          ),
        ),
        BlocProvider(
          create: (_) => PricesBloc(
            repository: UtilityPricesRepositoryImpl(
              remoteDataSource: UtilityPricesRemoteDataSourceImpl(
                firestore: firestore,
              ),
            ),
          )..add(LoadPrices()),
        ),
        BlocProvider(
          create: (_) => SettingsCubit(),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          return MaterialApp(
            title: 'Rental Management',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsState.themeMode, 
            debugShowCheckedModeBanner: false,
            locale: settingsState.locale,
            supportedLocales: const [
              Locale('ar', 'EG'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: AppConstants.routeDashboard,
            routes: {
              AppConstants.routeDashboard: (context) =>
                  const MainNavigationScreen(),
            },
          );
        },
      ),
    );
  }
}
