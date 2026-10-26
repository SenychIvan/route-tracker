import '../models/route_model.dart';
import '../services/route_storage_service.dart';
import '../services/supabase_route_service.dart';

abstract class RouteRepository {
  Future<void> saveRoute(
    RouteModel route,
  );

  Future<List<RouteModel>> getRoutes();

  Future<void> updateRouteName(
    String routeId,
    String? name,
  );

  Future<void> deleteRoute(
    String routeId,
  );

  Future<void> syncPendingRoutes();

  Future<String?> getSyncStatus(
    String routeId,
  );
}

class RouteRepositoryImpl
    implements RouteRepository {
  RouteRepositoryImpl._();

  static final RouteRepositoryImpl instance =
      RouteRepositoryImpl._();

  final RouteStorageService _localStorage =
      RouteStorageService.instance;

  final SupabaseRouteService _cloudStorage =
      SupabaseRouteService.instance;

  // =========================================================
  // ЗБЕРЕЖЕННЯ МАРШРУТУ
  // =========================================================

  @override
  Future<void> saveRoute(
    RouteModel route,
  ) async {
    await _localStorage.saveRoute(
      route,
      syncStatus: 'pending',
    );

    try {
      await _cloudStorage.saveRoute(
        route,
      );

      await _localStorage.markAsSynced(
        route.id,
      );
    } catch (_) {
      await _localStorage.markAsPending(
        route.id,
      );
    }
  }

  // =========================================================
  // ОТРИМАННЯ МАРШРУТІВ
  // =========================================================

  @override
  Future<List<RouteModel>>
      getRoutes() async {
    return _localStorage.getRoutes();
  }

  // =========================================================
  // ЗМІНА НАЗВИ МАРШРУТУ
  // =========================================================

  @override
  Future<void> updateRouteName(
    String routeId,
    String? name,
  ) async {
    await _localStorage.updateRouteName(
      routeId,
      name,
    );

    try {
      await _cloudStorage.updateRouteName(
        routeId,
        name,
      );

      await _localStorage.markAsSynced(
        routeId,
      );
    } catch (_) {
      await _localStorage.markAsPending(
        routeId,
      );
    }
  }

  // =========================================================
  // ВИДАЛЕННЯ МАРШРУТУ
  // =========================================================

  @override
  Future<void> deleteRoute(
    String routeId,
  ) async {
    final status =
        await _localStorage.getSyncStatus(
      routeId,
    );

    // Якщо маршрут уже є в хмарі,
    // спочатку обов'язково видаляємо його там.
    // Так він не з'явиться знову після syncAll().
    if (status == 'synced') {
      await _cloudStorage.deleteRoute(
        routeId,
      );

      await _localStorage.deleteRoute(
        routeId,
      );

      return;
    }

    // Pending-маршрут може ще не існувати
    // в Supabase. Пробуємо видалити хмарну
    // копію, але відсутність Інтернету
    // не повинна блокувати локальне видалення.
    try {
      await _cloudStorage.deleteRoute(
        routeId,
      );
    } catch (_) {}

    await _localStorage.deleteRoute(
      routeId,
    );
  }

  // =========================================================
  // СИНХРОНІЗАЦІЯ PENDING-МАРШРУТІВ
  // =========================================================

  @override
  Future<void> syncPendingRoutes() async {
    final pendingRoutes =
        await _localStorage
            .getPendingRoutes();

    for (final route in pendingRoutes) {
      try {
        await _cloudStorage.saveRoute(
          route,
        );

        await _localStorage.markAsSynced(
          route.id,
        );
      } catch (_) {
        await _localStorage.markAsPending(
          route.id,
        );
      }
    }
  }

  // =========================================================
  // СТАТУС СИНХРОНІЗАЦІЇ
  // =========================================================

  @override
  Future<String?> getSyncStatus(
    String routeId,
  ) async {
    return _localStorage.getSyncStatus(
      routeId,
    );
  }
}
