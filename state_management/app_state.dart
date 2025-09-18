// state_management/app_state.dart
// State Management Layer - Application State Management

import '../models/models.dart';
import '../services/services.dart';

// State classes for different parts of the application

class OrdersState {
  final List<Order> orders;
  final List<Order> pendingOrders;
  final bool isLoading;
  final String? error;

  const OrdersState({
    this.orders = const [],
    this.pendingOrders = const [],
    this.isLoading = false,
    this.error,
  });

  OrdersState copyWith({
    List<Order>? orders,
    List<Order>? pendingOrders,
    bool? isLoading,
    String? error,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      pendingOrders: pendingOrders ?? this.pendingOrders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DrinksState {
  final List<Drink> drinks;
  final bool isLoading;
  final String? error;

  const DrinksState({
    this.drinks = const [],
    this.isLoading = false,
    this.error,
  });

  DrinksState copyWith({
    List<Drink>? drinks,
    bool? isLoading,
    String? error,
  }) {
    return DrinksState(
      drinks: drinks ?? this.drinks,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ReportsState {
  final SalesReportData? reportData;
  final bool isLoading;
  final String? error;

  const ReportsState({
    this.reportData,
    this.isLoading = false,
    this.error,
  });

  ReportsState copyWith({
    SalesReportData? reportData,
    bool? isLoading,
    String? error,
  }) {
    return ReportsState(
      reportData: reportData ?? this.reportData,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Main Application State Manager
class AhwaAppStateManager {
  // Private state variables
  OrdersState _ordersState = const OrdersState();
  DrinksState _drinksState = const DrinksState();
  ReportsState _reportsState = const ReportsState();

  // Services (Dependency Injection)
  final OrderService _orderService;
  final DrinkService _drinkService;
  final ReportService _reportService;

  // State change listeners (Observer Pattern)
  final List<void Function()> _listeners = [];

  AhwaAppStateManager({
    required OrderService orderService,
    required DrinkService drinkService,
    required ReportService reportService,
  })  : _orderService = orderService,
        _drinkService = drinkService,
        _reportService = reportService;

  // Getters for state (Encapsulation)
  OrdersState get ordersState => _ordersState;
  DrinksState get drinksState => _drinksState;
  ReportsState get reportsState => _reportsState;

  // State change notification
  void addListener(void Function() listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function() listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  // Orders State Management
  Future<void> loadOrders() async {
    _ordersState = _ordersState.copyWith(isLoading: true, error: null);
    _notifyListeners();

    try {
      final orders = await _orderService.getAllOrders();
      final pendingOrders = await _orderService.getPendingOrders();

      _ordersState = _ordersState.copyWith(
        orders: orders,
        pendingOrders: pendingOrders,
        isLoading: false,
      );
    } catch (e) {
      _ordersState = _ordersState.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }

    _notifyListeners();
  }

  Future<void> createOrder({
    required String customerName,
    required String drinkId,
    String? specialInstructions,
  }) async {
    try {
      await _orderService.createOrder(
        customerName: customerName,
        drinkId: drinkId,
        specialInstructions: specialInstructions,
      );

      // Reload orders after creating new one
      await loadOrders();
    } catch (e) {
      _ordersState = _ordersState.copyWith(error: e.toString());
      _notifyListeners();
    }
  }

  Future<void> completeOrder(String orderId) async {
    try {
      await _orderService.completeOrder(orderId);
      await loadOrders(); // Reload to reflect changes
    } catch (e) {
      _ordersState = _ordersState.copyWith(error: e.toString());
      _notifyListeners();
    }
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      await _orderService.cancelOrder(orderId);
      await loadOrders(); // Reload to reflect changes
    } catch (e) {
      _ordersState = _ordersState.copyWith(error: e.toString());
      _notifyListeners();
    }
  }

  Future<List<Order>> searchOrdersByCustomer(String customerName) async {
    try {
      return await _orderService.searchOrdersByCustomer(customerName);
    } catch (e) {
      _ordersState = _ordersState.copyWith(error: e.toString());
      _notifyListeners();
      return [];
    }
  }

  // Drinks State Management
  Future<void> loadDrinks() async {
    _drinksState = _drinksState.copyWith(isLoading: true, error: null);
    _notifyListeners();

    try {
      final drinks = await _drinkService.getAllDrinks();

      _drinksState = _drinksState.copyWith(
        drinks: drinks,
        isLoading: false,
      );
    } catch (e) {
      _drinksState = _drinksState.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }

    _notifyListeners();
  }

  Future<void> addNewDrink({
    required String name,
    required DrinkType type,
    required double price,
  }) async {
    try {
      await _drinkService.addNewDrink(
        name: name,
        type: type,
        price: price,
      );

      // Reload drinks after adding new one
      await loadDrinks();
    } catch (e) {
      _drinksState = _drinksState.copyWith(error: e.toString());
      _notifyListeners();
    }
  }

  // Reports State Management
  Future<void> generateSalesReport() async {
    _reportsState = _reportsState.copyWith(isLoading: true, error: null);
    _notifyListeners();

    try {
      final reportData = await _reportService.generateSalesReport();

      _reportsState = _reportsState.copyWith(
        reportData: reportData,
        isLoading: false,
      );
    } catch (e) {
      _reportsState = _reportsState.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }

    _notifyListeners();
  }

  Future<void> generateSalesReportForPeriod(DateTime start, DateTime end) async {
    _reportsState = _reportsState.copyWith(isLoading: true, error: null);
    _notifyListeners();

    try {
      final reportData = await _reportService.generateSalesReportForPeriod(start, end);

      _reportsState = _reportsState.copyWith(
        reportData: reportData,
        isLoading: false,
      );
    } catch (e) {
      _reportsState = _reportsState.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }

    _notifyListeners();
  }

  // Clear error states
  void clearOrdersError() {
    _ordersState = _ordersState.copyWith(error: null);
    _notifyListeners();
  }

  void clearDrinksError() {
    _drinksState = _drinksState.copyWith(error: null);
    _notifyListeners();
  }

  void clearReportsError() {
    _reportsState = _reportsState.copyWith(error: null);
    _notifyListeners();
  }

  // Initialize app state
  Future<void> initialize() async {
    await Future.wait([
      loadDrinks(),
      loadOrders(),
    ]);
  }

  // Dispose resources
  void dispose() {
    _listeners.clear();
  }
}
