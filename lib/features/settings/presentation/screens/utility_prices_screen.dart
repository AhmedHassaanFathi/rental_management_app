import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/utility_prices.dart';
import '../bloc/prices_bloc.dart';
import '../bloc/prices_event.dart';
import '../bloc/prices_state.dart';
import '../../../../core/localization/app_localizations.dart';
import '../bloc/settings_cubit.dart';
import '../bloc/settings_state.dart';

class UtilityPricesScreen extends StatefulWidget {
  const UtilityPricesScreen({super.key});

  @override
  State<UtilityPricesScreen> createState() => _UtilityPricesScreenState();
}

class _UtilityPricesScreenState extends State<UtilityPricesScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _elecController;
  late TextEditingController _waterController;
  late TextEditingController _gasController;

  @override
  void initState() {
    super.initState();
    _elecController = TextEditingController();
    _waterController = TextEditingController();
    _gasController = TextEditingController();
  }

  @override
  void dispose() {
    _elecController.dispose();
    _waterController.dispose();
    _gasController.dispose();
    super.dispose();
  }

  void _savePrices() {
    if (_formKey.currentState!.validate()) {
      final elecPrice = double.tryParse(_elecController.text) ?? 0.0;
      final waterPrice = double.tryParse(_waterController.text) ?? 0.0;
      final gasPrice = double.tryParse(_gasController.text) ?? 0.0;

      final updatedPrices = UtilityPrices(
        electricityPrice: elecPrice,
        waterPrice: waterPrice,
        gasPrice: gasPrice,
        updatedAt: DateTime.now(),
      );

      context.read<PricesBloc>().add(UpdatePrices(updatedPrices));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('prices_updated'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('settings')),
      ),
      body: BlocConsumer<PricesBloc, PricesState>(
        listener: (context, state) {
          if (state is PricesLoaded) {
            // Update text controllers when prices are loaded
            if (_elecController.text.isEmpty) {
              _elecController.text = state.prices.electricityPrice.toString();
              _waterController.text = state.prices.waterPrice.toString();
              _gasController.text = state.prices.gasPrice.toString();
            }
          }
        },
        builder: (context, state) {
          if (state is PricesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PricesLoaded) {
            _elecController.text = state.prices.electricityPrice.toString();
            _waterController.text = state.prices.waterPrice.toString();
            _gasController.text = state.prices.gasPrice.toString();
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.tr('general_settings'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    BlocBuilder<SettingsCubit, SettingsState>(
                      builder: (context, settingsState) {
                        return Card(
                          child: Column(
                            children: [
                              SwitchListTile(
                                title: Text(context.tr('dark_mode')),
                                value: settingsState.themeMode == ThemeMode.dark,
                                onChanged: (value) {
                                  context.read<SettingsCubit>().toggleTheme();
                                },
                              ),
                              const Divider(height: 1),
                              ListTile(
                                title: Text(context.tr('language')),
                                trailing: TextButton(
                                  onPressed: () {
                                    context.read<SettingsCubit>().toggleLanguage();
                                  },
                                  child: Text(settingsState.locale.languageCode == 'ar' ? 'English' : 'العربية'),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Text(context.tr('utility_prices'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Text(context.tr('configure_prices')),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _elecController,
                      decoration: InputDecoration(
                        labelText: context.tr('elec_price'),
                        prefixIcon: const Icon(Icons.electrical_services),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => value == null || value.isEmpty ? context.tr('required') : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _waterController,
                      decoration: InputDecoration(
                        labelText: context.tr('water_price'),
                        prefixIcon: const Icon(Icons.water_drop),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => value == null || value.isEmpty ? context.tr('required') : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _gasController,
                      decoration: InputDecoration(
                        labelText: context.tr('gas_price'),
                        prefixIcon: const Icon(Icons.local_fire_department),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => value == null || value.isEmpty ? context.tr('required') : null,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _savePrices,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(context.tr('save_settings')),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
