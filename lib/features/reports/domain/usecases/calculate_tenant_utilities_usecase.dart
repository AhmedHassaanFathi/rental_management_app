import '../../../../core/constants/app_constants.dart';
import '../../../meters/domain/repositories/meter_repository.dart';
import '../../../readings/domain/repositories/meter_reading_repository.dart';
import '../../../settings/domain/repositories/utility_prices_repository.dart';
import '../../../tenants/domain/entities/tenant.dart';
import '../../../tenants/domain/repositories/tenant_repository.dart';
import '../entities/tenant_utility_report.dart';

class CalculateTenantUtilitiesUseCase {
  final MeterRepository meterRepository;
  final MeterReadingRepository readingRepository;
  final UtilityPricesRepository pricesRepository;
  final TenantRepository tenantRepository;

  CalculateTenantUtilitiesUseCase({
    required this.meterRepository,
    required this.readingRepository,
    required this.pricesRepository,
    required this.tenantRepository,
  });

  Future<TenantUtilityReport> call(Tenant tenant, int month, int year) async {
    // 1. Get prices
    final pricesStream = pricesRepository.getPrices();
    final prices = await pricesStream.first;

    // 2. Get meters directly assigned to this tenant
    final allMetersStream = meterRepository.getMeters();
    final allMeters = await allMetersStream.first;
    final tenantMeters = allMeters.where((m) => m.tenantId == tenant.tenantId).toList();

    // 2b. Get shared water meters
    final sharedWaterMeters = allMeters.where((m) => 
        m.meterType == AppConstants.meterTypeWater && m.tenantId == null).toList();

    if (tenantMeters.isEmpty && sharedWaterMeters.isEmpty) {
      return TenantUtilityReport.empty(tenant.currentRent);
    }

    double electricityCost = 0;
    double waterCost = 0;
    double gasCost = 0;
    
    double electricityUsage = 0;
    double waterUsage = 0;
    double gasUsage = 0;

    // 3. For each meter assigned to the tenant, get its reading for the specified month
    for (var meter in tenantMeters) {

      // Ensure we get all readings for the month, we might have multiple if not careful, 
      // but usually 1 per meter per month.
      final readingsStream = readingRepository.getReadingsByMonthAndYear(month, year);
      final monthReadings = await readingsStream.first;
      
      // Find reading for THIS specific meter
      final meterReading = monthReadings.where((r) => r.meterId == meter.meterId).firstOrNull;
      
      if (meterReading != null) {
        // Start with the full consumption of this meter
        double tenantConsumptionShare = meterReading.consumption;
        
        // If this meter is NOT a sub-meter itself, it might be a parent to a sub-meter.
        // We must subtract the consumption of its sub-meter so the main tenant isn't overcharged.
        if (!meter.isSubMeter) {
          final subMeter = allMeters.where((m) => m.isSubMeter && m.parentMeterId == meter.meterId).firstOrNull;
          
          if (subMeter != null) {
            final subMeterReading = monthReadings.where((r) => r.meterId == subMeter.meterId).firstOrNull;
            if (subMeterReading != null) {
              if (meter.meterType == AppConstants.meterTypeElectricity) {
                double mainConsumption = meterReading.consumption;
                double subConsumption = subMeterReading.consumption;
                double adjustment = mainConsumption * 0.02;
                double finalSub = subConsumption + adjustment;
                tenantConsumptionShare = mainConsumption - finalSub;
              } else {
                tenantConsumptionShare -= subMeterReading.consumption;
              }
            }
          }
          
          if (tenantConsumptionShare < 0) {
            throw Exception('استهلاك العداد الرئيسي (${meter.meterName}) أقل من استهلاك العداد الفرعي المربوط به.');
          }

          // Add to usage and cost based on meter type
          if (meter.meterType == AppConstants.meterTypeElectricity) {
            double meterCost = tenantConsumptionShare * prices.electricityPrice;
            electricityUsage += tenantConsumptionShare;
            electricityCost += meterCost;
          } else if (meter.meterType == AppConstants.meterTypeWater) {
            waterUsage += tenantConsumptionShare;
            waterCost += tenantConsumptionShare * prices.waterPrice;
          } else if (meter.meterType == AppConstants.meterTypeGas) {
            gasUsage += tenantConsumptionShare;
            gasCost += tenantConsumptionShare * prices.gasPrice;
          }
        } else {
          // THIS IS A SUB-METER
          if (meter.meterType == AppConstants.meterTypeElectricity) {
            if (meter.parentMeterId != null) {
              final parentMeterReading = monthReadings.where((r) => r.meterId == meter.parentMeterId).firstOrNull;
              if (parentMeterReading != null) {
                double mainConsumption = parentMeterReading.consumption;
                double adjustment = mainConsumption * 0.02;
                tenantConsumptionShare += adjustment;
              }
            }
            double meterCost = tenantConsumptionShare * prices.electricityPrice;
            electricityUsage += tenantConsumptionShare;
            electricityCost += meterCost;
          } else if (meter.meterType == AppConstants.meterTypeWater) {
            waterUsage += tenantConsumptionShare;
            waterCost += tenantConsumptionShare * prices.waterPrice;
          } else if (meter.meterType == AppConstants.meterTypeGas) {
            gasUsage += tenantConsumptionShare;
            gasCost += tenantConsumptionShare * prices.gasPrice;
          }
        }
      }
    }

    // 4. For each shared water meter, add the proportional consumption
    if (sharedWaterMeters.isNotEmpty) {
      final readingsStream = readingRepository.getReadingsByMonthAndYear(month, year);
      final monthReadings = await readingsStream.first;
      
      for (var sharedMeter in sharedWaterMeters) {
        double tenantPercentage = sharedMeter.sharedPercentages[tenant.tenantId] ?? 0.0;
        if (tenantPercentage > 0) {
          final meterReading = monthReadings.where((r) => r.meterId == sharedMeter.meterId).firstOrNull;
          if (meterReading != null) {
            double sharedConsumption = meterReading.consumption * (tenantPercentage / 100.0);
            waterUsage += sharedConsumption;
            waterCost += sharedConsumption * prices.waterPrice;
          }
        }
      }
    }

    final totalAmount = tenant.currentRent + electricityCost + waterCost + gasCost;

    return TenantUtilityReport(
      baseRent: tenant.currentRent,
      electricityCost: electricityCost,
      waterCost: waterCost,
      gasCost: gasCost,
      electricityUsage: electricityUsage,
      waterUsage: waterUsage,
      gasUsage: gasUsage,
      totalAmount: totalAmount,
    );
  }
}
