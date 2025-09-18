// repositories/repositories.dart
// Repository Layer - Data Access Layer (DIP - Abstractions)

import '../models/models.dart';

// Abstract Repository Interfaces (DIP - High-level modules depend on abstractions)

abstract class DrinkRepository {
  Future<List<Drink>> getAllDrinks();
  Future<Drink?> getDrinkById(String id);
  Future<void> addDrink(Drink drink);
  Future<void> updateDrink(Drink drink);
  Future<void> deleteDrink(String id);
}

abstract class OrderRepository {
  Future<List<Order>> getAllOrders();
  Future<List<Order>> getOrdersByStatus(OrderStatus status);
  Future<Order?> getOrderById(String id);
  Future<void> addOrder(Order order);
  Future<void> updateOrder(Order order);
  Future<void> deleteOrder(String id);
  
  // Specialized queries
  Future<List<Order>> getOrdersByCustomer(String customerName);
  Future<List<Order>> getOrdersByDateRange(DateTime start, DateTime end);
}

// Concrete Repository Implementations (DIP - Low-level modules)

class InMemoryDrinkRepository implements DrinkRepository {
  final Map<String, Drink> _drinks = {};

  InMemoryDrinkRepository() {
    _initializeDefaultDrinks();
  }

  void _initializeDefaultDrinks() {
    final defaultDrinks = [
      Drink(id: '1', type: DrinkType.shai, name: 'Shai', price: 10.0),
      Drink(id: '2', type: DrinkType.turkishCoffee, name: 'Turkish Coffee', price: 15.0),
      Drink(id: '3', type: DrinkType.hibiscusTea, name: 'Hibiscus Tea', price: 12.0),
      Drink(id: '4', type: DrinkType.other, name: 'Espresso', price: 18.0),
      Drink(id: '5', type: DrinkType.other, name: 'Latte', price: 20.0),
    ];

    for (final drink in defaultDrinks) {
      _drinks[drink.id] = drink;
    }
  }

  @override
  Future<List<Drink>> getAllDrinks() async {
    return _drinks.values.toList();
  }

  @override
  Future<Drink?> getDrinkById(String id) async {
    return _drinks[id];
  }

  @override
  Future<void> addDrink(Drink drink) async {
    if (_drinks.containsKey(drink.id)) {
      throw ArgumentError('Drink with ID ${drink.id} already exists');
    }
    _drinks[drink.id] = drink;
  }

  @override
  Future<void> updateDrink(Drink drink) async {
    if (!_drinks.containsKey(drink.id)) {
      throw ArgumentError('Drink with ID ${drink.id} not found');
    }
    _drinks[drink.id] = drink;
  }

  @override
  Future<void> deleteDrink(String id) async {
    if (!_drinks.containsKey(id)) {
      throw ArgumentError('Drink with ID $id not found');
    }
    _drinks.remove(id);
  }
}

class InMemoryOrderRepository implements OrderRepository {
  final Map<String, Order> _orders = {};

  @override
  Future<List<Order>> getAllOrders() async {
    return _orders.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Most recent first
  }

  @override
  Future<List<Order>> getOrdersByStatus(OrderStatus status) async {
    return _orders.values
        .where((order) => order.status == status)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Order?> getOrderById(String id) async {
    return _orders[id];
  }

  @override
  Future<void> addOrder(Order order) async {
    if (_orders.containsKey(order.id)) {
      throw ArgumentError('Order with ID ${order.id} already exists');
    }
    _orders[order.id] = order;
  }

  @override
  Future<void> updateOrder(Order order) async {
    if (!_orders.containsKey(order.id)) {
      throw ArgumentError('Order with ID ${order.id} not found');
    }
    _orders[order.id] = order;
  }

  @override
  Future<void> deleteOrder(String id) async {
    if (!_orders.containsKey(id)) {
      throw ArgumentError('Order with ID $id not found');
    }
    _orders.remove(id);
  }

  @override
  Future<List<Order>> getOrdersByCustomer(String customerName) async {
    return _orders.values
        .where((order) => order.customerName.toLowerCase().contains(customerName.toLowerCase()))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<Order>> getOrdersByDateRange(DateTime start, DateTime end) async {
    return _orders.values
        .where((order) => 
            order.createdAt.isAfter(start) && 
            order.createdAt.isBefore(end))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

// Alternative implementations can be easily added (OCP - Open for extension)
// For example: FirestoreOrderRepository, SQLiteOrderRepository, etc.

class MockOrderRepository implements OrderRepository {
  // Mock implementation for testing
  @override
  Future<List<Order>> getAllOrders() async => [];

  @override
  Future<List<Order>> getOrdersByStatus(OrderStatus status) async => [];

  @override
  Future<Order?> getOrderById(String id) async => null;

  @override
  Future<void> addOrder(Order order) async {
    // Mock implementation - do nothing
  }

  @override
  Future<void> updateOrder(Order order) async {
    // Mock implementation - do nothing
  }

  @override
  Future<void> deleteOrder(String id) async {
    // Mock implementation - do nothing
  }

  @override
  Future<List<Order>> getOrdersByCustomer(String customerName) async => [];

  @override
  Future<List<Order>> getOrdersByDateRange(DateTime start, DateTime end) async => [];
}
