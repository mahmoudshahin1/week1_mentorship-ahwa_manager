// models/models.dart
// Data Models - Pure data classes with encapsulation

enum DrinkType {
  shai,
  turkishCoffee,
  hibiscusTea,
  other,
}

extension DrinkTypeExtension on DrinkType {
  String get displayName {
    switch (this) {
      case DrinkType.shai:
        return 'Shai';
      case DrinkType.turkishCoffee:
        return 'Turkish Coffee';
      case DrinkType.hibiscusTea:
        return 'Hibiscus Tea';
      case DrinkType.other:
        return 'Other';
    }
  }
}

class Drink {
  final String _id;
  final DrinkType _type;
  final String _name;
  final double _price;

  Drink({
    required String id,
    required DrinkType type,
    required String name,
    required double price,
  })  : _id = id,
        _type = type,
        _name = name,
        _price = price {
    if (price < 0) {
      throw ArgumentError('Price cannot be negative');
    }
    if (name.isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }
  }

  // Getters (Encapsulation)
  String get id => _id;
  DrinkType get type => _type;
  String get name => _name;
  double get price => _price;

  @override
  String toString() => '$_name (${_price.toStringAsFixed(2)} EGP)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Drink && runtimeType == other.runtimeType && _id == other._id;

  @override
  int get hashCode => _id.hashCode;
}

enum OrderStatus {
  pending,
  completed,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Order {
  final String _id;
  final String _customerName;
  final Drink _drink;
  final String? _specialInstructions;
  final DateTime _createdAt;
  OrderStatus _status; // Private field for controlled modification

  Order({
    required String id,
    required String customerName,
    required Drink drink,
    String? specialInstructions,
    OrderStatus status = OrderStatus.pending,
    DateTime? createdAt,
  })  : _id = id,
        _customerName = customerName,
        _drink = drink,
        _specialInstructions = specialInstructions,
        _status = status,
        _createdAt = createdAt ?? DateTime.now() {
    if (customerName.trim().isEmpty) {
      throw ArgumentError('Customer name cannot be empty');
    }
  }

  // Getters (Encapsulation)
  String get id => _id;
  String get customerName => _customerName;
  Drink get drink => _drink;
  String? get specialInstructions => _specialInstructions;
  OrderStatus get status => _status;
  DateTime get createdAt => _createdAt;

  // Controlled modification methods
  void markAsCompleted() {
    if (_status == OrderStatus.cancelled) {
      throw StateError('Cannot complete a cancelled order');
    }
    _status = OrderStatus.completed;
  }

  void markAsCancelled() {
    if (_status == OrderStatus.completed) {
      throw StateError('Cannot cancel a completed order');
    }
    _status = OrderStatus.cancelled;
  }

  bool get isPending => _status == OrderStatus.pending;
  bool get isCompleted => _status == OrderStatus.completed;
  bool get isCancelled => _status == OrderStatus.cancelled;

  @override
  String toString() {
    return 'Order #$_id: $_customerName - ${_drink.name}'
        '${_specialInstructions != null ? ' (${_specialInstructions})' : ''}'
        ' - ${_status.displayName}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Order && runtimeType == other.runtimeType && _id == other._id;

  @override
  int get hashCode => _id.hashCode;
}

// Value object for sales report data
class SalesReportData {
  final Map<DrinkType, int> drinkCounts;
  final int totalOrders;
  final int completedOrders;
  final int pendingOrders;
  final int cancelledOrders;
  final double totalRevenue;
  final DateTime generatedAt;

  SalesReportData({
    required this.drinkCounts,
    required this.totalOrders,
    required this.completedOrders,
    required this.pendingOrders,
    required this.cancelledOrders,
    required this.totalRevenue,
    DateTime? generatedAt,
  }) : generatedAt = generatedAt ?? DateTime.now();

  List<MapEntry<DrinkType, int>> get topSellingDrinks {
    final sortedDrinks = drinkCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedDrinks;
  }
}
