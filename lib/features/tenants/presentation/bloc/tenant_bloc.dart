import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../tenants/domain/entities/tenant.dart';
import '../../../tenants/domain/repositories/tenant_repository.dart';
import 'tenant_event.dart';
import 'tenant_state.dart';

class TenantBloc extends Bloc<TenantEvent, TenantState> {
  final TenantRepository repository;
  StreamSubscription? _tenantsSubscription;

  TenantBloc({required this.repository}) : super(TenantInitial()) {
    on<LoadTenants>(_onLoadTenants);
    on<AddTenant>(_onAddTenant);
    on<UpdateTenant>(_onUpdateTenant);
    on<DeleteTenant>(_onDeleteTenant);
    on<_TenantsUpdated>((event, emit) => emit(TenantLoaded(event.tenants)));
    on<_TenantsError>((event, emit) => emit(TenantError(event.error)));
  }

  void _onLoadTenants(LoadTenants event, Emitter<TenantState> emit) async {
    emit(TenantLoading());
    try {
      await _tenantsSubscription?.cancel();
      _tenantsSubscription = repository.getTenants().listen(
        (tenants) {
          add(_TenantsUpdated(tenants));
        },
        onError: (error) {
          add(_TenantsError(error.toString()));
        },
      );
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  void _onAddTenant(AddTenant event, Emitter<TenantState> emit) async {
    try {
      await repository.addTenant(event.tenant);
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  void _onUpdateTenant(UpdateTenant event, Emitter<TenantState> emit) async {
    try {
      await repository.updateTenant(event.tenant);
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  void _onDeleteTenant(DeleteTenant event, Emitter<TenantState> emit) async {
    try {
      await repository.deleteTenant(event.tenantId);
    } catch (e) {
      emit(TenantError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _tenantsSubscription?.cancel();
    return super.close();
  }
}

// Internal events for stream handling
class _TenantsUpdated extends TenantEvent {
  final List<Tenant> tenants;
  const _TenantsUpdated(this.tenants);
}

class _TenantsError extends TenantEvent {
  final String error;
  const _TenantsError(this.error);
}
