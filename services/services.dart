// services/services.dart
// Service Layer - Business Logic Layer (SRP - Single Responsibility)

import '../models/models.dart';
import '../repositories/repositories.dart';

// Abstract Service Interfaces (DIP - Depend on abstractions)

abstract class OrderService {
  Future<void> createOrder({
    required String customerName,
    required String drinkId,
    String? specialInstructions,
  });
  
  Future<List<Order>> getPendingOrders();
  Future<List<Order>> getAllOrders();
  Future<void> completeOrder(String orderId);
  Future<void> cancelOrder(String orderId);
  Future<List<Order>> searchOrdersByCustomer(String customerName);
}

abstract class DrinkService {
  Future<List<Drink>> getAllDrinks();
  Future<Drink?> getDrinkById(String id);
  Future<void> addNewDrink({
    required String name,
    required DrinkType type,
    required double price,
  });
}

abstract class ReportService {
  Future<SalesReportData> generateSalesReport();
  Future<SalesReportData> generateSalesReportForPeriod(DateTime start, DateTime end);
}

// Concrete Service Implementations

class AhwaOrderService implements OrderService {
  final OrderRepository _orderRepository;
  final DrinkRepository _drinkRepository;

  AhwaOrderService({
    required OrderRepository orderRepository,
    required DrinkRepository drinkRepository,
  })  : _orderRepository = orderRepository,
        _drinkRepository = drinkRepository;

  @override
  Future<void> createOrder({
    required String customerName,
    required String drinkId,
    String? specialInstructions,
  }) async {
    // Business logic validation
    if (customerName.trim().isEmpty) {
      throw ArgumentError('Customer name cannot be empty');
    }

    final drink = await _drinkRepository.getDrinkById(drinkId);
    if (drink == null) {
      throw ArgumentError('Drink with ID $drinkId not found');
    }

    // Generate unique order ID
    final orderId = _generateOrderId();

    final order = Order(
      id: orderId,
      customerName: customerName.trim(),
      drink: drink,
      specialInstructions: specialInstructions?.trim(),
    );

    await _orderRepository.addOrder(order);
  }

  @override
  Future<List<Order>> getPendingOrders() async {
    return await _orderRepository.getOrdersByStatus(OrderStatus.pending);
  }

  @override
  Future<List<Order>> getAllOrders() async {
    return await _orderRepository.getAllOrders();
  }

  @override
  Future<void> completeOrder(String orderId) async {
    final order = await _orderRepository.getOrderById(orderId);
    if (order == null) {
      throw ArgumentError('Order with ID $orderId not found');
    }

    if (!order.isPending) {
      throw StateError('Only pending orders can be completed');
    }

    order.markAsCompleted();
    await _orderRepository.updateOrder(order);
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    final order = await _orderRepository.getOrderById(orderId);
    if (order == null) {
      throw ArgumentError('Order with ID $orderId not found');
    }

    if (order.isCompleted) {
      throw StateError('Cannot cancel a completed order');
    }

    order.markAsCancelled();
    await _orderRepository.updateOrder(order);
  }

  @override
  Future<List<Order>> searchOrdersByCustomer(String customerName) async {
    if (customerName.trim().isEmpty) {
      return [];
    }
    return await _orderRepository.getOrdersByCustomer(customerName);
  }

  String _generateOrderId() {
    return 'ORD_${DateTime.now().millisecondsSinceEpoch}';
  }
}

class AhwaDrinkService implements DrinkService {
  final DrinkRepository _drinkRepository;

  AhwaDrinkService({required DrinkRepository drinkRepository})
      : _drinkRepository = drinkRepository;

  @override
  Future<List<Drink>> getAllDrinks() async {
    return await _drinkRepository.getAllDrinks();
  }

  @override
  Future<Drink?> getDrinkById(String id) async {
    return await _drinkRepository.getDrinkById(id);
  }

  @override
  Future<void> addNewDrink({
    required String name,
    required DrinkType type,
    required double price,
  }) async {
    // Business logic validation
    if (name.trim().isEmpty) {
      throw ArgumentError('Drink name cannot be empty');
    }

    if (price < 0) {
      throw ArgumentError('Price cannot be negative');
    }

    // Generate unique drink ID
    final drinkId = _generateDrinkId();

    final drink = Drink(
      id: drinkId,
      type: type,
      name: name.trim(),
      price: price,
    );

    await _drinkRepository.addDrink(drink);
  }

  String _generateDrinkId() {
    return 'DRINK_${DateTime.now().millisecondsSinceEpoch}';
  }
}

class AhwaReportService implements ReportService {
  final OrderRepository _orderRepository;

  AhwaReportService({required OrderRepository orderRepository})
      : _orderRepository = orderRepository;

  @override
  Future<SalesReportData> generateSalesReport() async {
    final allOrders = await _orderRepository.getAllOrders();
    return _generateReportFromOrders(allOrders);
  }

  @override
  Future<SalesReportData> generateSalesReportForPeriod(
      DateTime start, DateTime end) async {
    final orders = await _orderRepository.getOrdersByDateRange(start, end);
    return _generateReportFromOrders(orders);
  }

  SalesReportData _generateReportFromOrders(List<Order> orders) {
    final Map<DrinkType, int> drinkCounts = {};
    double totalRevenue = 0.0;
    int completedOrders = 0;
    int pendingOrders = 0;
    int cancelledOrders = 0;

    for (final order in orders) {
      // Count drinks
      drinkCounts[order.drink.type] = (drinkCounts[order.drink.type] ?? 0) + 1;

      // Count by status
      switch (order.status) {
        case OrderStatus.completed:
          completedOrders++;
          totalRevenue += order.drink.price; // Only count revenue for completed orders
          break;
        case OrderStatus.pending:
          pendingOrders++;
          break;
        case OrderStatus.cancelled:
          cancelledOrders++;
          break;
      }
    }

    return SalesReportData(
      drinkCounts: drinkCounts,
      totalOrders: orders.length,
      completedOrders: completedOrders,
      pendingOrders: pendingOrders,
      cancelledOrders: cancelledOrders,
      totalRevenue: totalRevenue,
    );
  }
}

// Service Factory (Factory Pattern + DI Container)
class ServiceFactory {
  static OrderService createOrderService({
    OrderRepository? orderRepository,
    DrinkRepository? drinkRepository,
  }) {
    return AhwaOrderService(
      orderRepository: orderRepository ?? InMemoryOrderRepository(),
      drinkRepository: drinkRepository ?? InMemoryDrinkRepository(),
    );
  }

  static DrinkService createDrinkService({
    DrinkRepository? drinkRepository,
  }) {
    return AhwaDrinkService(
      drinkRepository: drinkRepository ?? InMemoryDrinkRepository(),
    );
  }

  static ReportService createReportService({
    OrderRepository? orderRepository,
  }) {
    return AhwaReportService(
      orderRepository: orderRepository ?? InMemoryOrderRepository(),
    );
  }
}
