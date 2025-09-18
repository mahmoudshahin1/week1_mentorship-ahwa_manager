// ui/console_ui.dart
// UI Layer - User Interface (Presentation Layer)

import 'dart:io';
import '../models/models.dart';
import '../state_management/app_state.dart';

class ConsoleUI {
  final AhwaAppStateManager _stateManager;

  ConsoleUI({required AhwaAppStateManager stateManager})
      : _stateManager = stateManager {
    // Listen to state changes for error handling
    _stateManager.addListener(_handleStateChanges);
  }

  void _handleStateChanges() {
    // Handle errors from state changes
    if (_stateManager.ordersState.error != null) {
      print('❌ Error: ${_stateManager.ordersState.error}');
      _stateManager.clearOrdersError();
    }

    if (_stateManager.drinksState.error != null) {
      print('❌ Error: ${_stateManager.drinksState.error}');
      _stateManager.clearDrinksError();
    }

    if (_stateManager.reportsState.error != null) {
      print('❌ Error: ${_stateManager.reportsState.error}');
      _stateManager.clearReportsError();
    }
  }

  Future<void> run() async {
    print('🎉 Welcome to Smart Ahwa Manager!');
    print('📱 Initializing application...');

    // Initialize app state
    await _stateManager.initialize();

    print('✅ Application initialized successfully!');

    while (true) {
      _showMainMenu();
      final choice = _getInput('Enter your choice: ');

      switch (choice) {
        case '1':
          await _addOrderFlow();
          break;
        case '2':
          await _viewPendingOrdersFlow();
          break;
        case '3':
          await _manageOrdersFlow();
          break;
        case '4':
          await _generateReportFlow();
          break;
        case '5':
          await _manageDrinksFlow();
          break;
        case '6':
          await _searchOrdersFlow();
          break;
        case '7':
          print('👋 Exiting Smart Ahwa Manager. Goodbye!');
          _stateManager.dispose();
          return;
        default:
          print('❌ Invalid choice. Please try again.');
      }

      print('\n' + '=' * 50 + '\n');
    }
  }

  void _showMainMenu() {
    print('📋 --- Main Menu ---');
    print('1. 📝 Add New Order');
    print('2. 👀 View Pending Orders');
    print('3. ✅ Manage Orders (Complete/Cancel)');
    print('4. 📊 Generate Sales Report');
    print('5. ☕ Manage Drinks');
    print('6. 🔍 Search Orders');
    print('7. 🚪 Exit');
    print('─' * 20);
  }

  Future<void> _addOrderFlow() async {
    print('\n📝 --- Add New Order ---');

    final customerName = _getInput('Enter customer name: ');
    if (customerName.trim().isEmpty) {
      print('❌ Customer name cannot be empty.');
      return;
    }

    // Show available drinks
    final drinks = _stateManager.drinksState.drinks;
    if (drinks.isEmpty) {
      print('❌ No drinks available. Please add drinks first.');
      return;
    }

    print('\n☕ Available Drinks:');
    for (int i = 0; i < drinks.length; i++) {
      print('${i + 1}. ${drinks[i]}');
    }

    final drinkChoice = _getInput('Select drink number (1-${drinks.length}): ');
    final drinkIndex = int.tryParse(drinkChoice);

    if (drinkIndex == null || drinkIndex < 1 || drinkIndex > drinks.length) {
      print('❌ Invalid drink selection.');
      return;
    }

    final selectedDrink = drinks[drinkIndex - 1];
    final specialInstructions = _getInput('Enter special instructions (optional): ');

    print('\n📋 Order Summary:');
    print('Customer: $customerName');
    print('Drink: ${selectedDrink.name}');
    print('Price: ${selectedDrink.price.toStringAsFixed(2)} EGP');
    if (specialInstructions.isNotEmpty) {
      print('Instructions: $specialInstructions');
    }

    final confirm = _getInput('Confirm order? (y/n): ').toLowerCase();
    if (confirm == 'y' || confirm == 'yes') {
      await _stateManager.createOrder(
        customerName: customerName,
        drinkId: selectedDrink.id,
        specialInstructions: specialInstructions.isEmpty ? null : specialInstructions,
      );
      print('✅ Order created successfully!');
    } else {
      print('❌ Order cancelled.');
    }
  }

  Future<void> _viewPendingOrdersFlow() async {
    print('\n👀 --- Pending Orders ---');

    if (_stateManager.ordersState.isLoading) {
      print('⏳ Loading orders...');
      return;
    }

    final pendingOrders = _stateManager.ordersState.pendingOrders;

    if (pendingOrders.isEmpty) {
      print('✨ No pending orders.');
      return;
    }

    for (int i = 0; i < pendingOrders.length; i++) {
      final order = pendingOrders[i];
      print('${i + 1}. ${order}');
      print('   📅 Created: ${_formatDateTime(order.createdAt)}');
      if (order.specialInstructions != null) {
        print('   📝 Instructions: ${order.specialInstructions}');
      }
      print('');
    }

    print('📊 Total pending orders: ${pendingOrders.length}');
  }

  Future<void> _manageOrdersFlow() async {
    print('\n✅ --- Manage Orders ---');

    final pendingOrders = _stateManager.ordersState.pendingOrders;

    if (pendingOrders.isEmpty) {
      print('✨ No pending orders to manage.');
      return;
    }

    // Show pending orders
    await _viewPendingOrdersFlow();

    print('\n🔧 Management Options:');
    print('1. ✅ Complete Order');
    print('2. ❌ Cancel Order');
    print('3. 🔙 Back to Main Menu');

    final choice = _getInput('Enter your choice: ');

    switch (choice) {
      case '1':
        await _completeOrderFlow(pendingOrders);
        break;
      case '2':
        await _cancelOrderFlow(pendingOrders);
        break;
      case '3':
        return;
      default:
        print('❌ Invalid choice.');
    }
  }

  Future<void> _completeOrderFlow(List<Order> pendingOrders) async {
    final orderNumber = _getInput('Enter order number to complete (1-${pendingOrders.length}): ');
    final orderIndex = int.tryParse(orderNumber);

    if (orderIndex == null || orderIndex < 1 || orderIndex > pendingOrders.length) {
      print('❌ Invalid order number.');
      return;
    }

    final orderToComplete = pendingOrders[orderIndex - 1];
    print('\n📋 Order to complete: ${orderToComplete}');

    final confirm = _getInput('Confirm completion? (y/n): ').toLowerCase();
    if (confirm == 'y' || confirm == 'yes') {
      await _stateManager.completeOrder(orderToComplete.id);
      print('✅ Order completed successfully!');
    } else {
      print('❌ Operation cancelled.');
    }
  }

  Future<void> _cancelOrderFlow(List<Order> pendingOrders) async {
    final orderNumber = _getInput('Enter order number to cancel (1-${pendingOrders.length}): ');
    final orderIndex = int.tryParse(orderNumber);

    if (orderIndex == null || orderIndex < 1 || orderIndex > pendingOrders.length) {
      print('❌ Invalid order number.');
      return;
    }

    final orderToCancel = pendingOrders[orderIndex - 1];
    print('\n📋 Order to cancel: ${orderToCancel}');

    final confirm = _getInput('Confirm cancellation? (y/n): ').toLowerCase();
    if (confirm == 'y' || confirm == 'yes') {
      await _stateManager.cancelOrder(orderToCancel.id);
      print('✅ Order cancelled successfully!');
    } else {
      print('❌ Operation cancelled.');
    }
  }

  Future<void> _generateReportFlow() async {
    print('\n📊 --- Sales Report ---');

    print('⏳ Generating sales report...');
    await _stateManager.generateSalesReport();

    if (_stateManager.reportsState.isLoading) {
      print('⏳ Still loading...');
      return;
    }

    final reportData = _stateManager.reportsState.reportData;
    if (reportData == null) {
      print('❌ No report data available.');
      return;
    }

    print('\n📈 --- Sales Report ---');
    print('📅 Generated: ${_formatDateTime(reportData.generatedAt)}');
    print('');

    print('📊 Order Statistics:');
    print('   Total Orders: ${reportData.totalOrders}');
    print('   ✅ Completed: ${reportData.completedOrders}');
    print('   ⏳ Pending: ${reportData.pendingOrders}');
    print('   ❌ Cancelled: ${reportData.cancelledOrders}');
    print('   💰 Total Revenue: ${reportData.totalRevenue.toStringAsFixed(2)} EGP');
    print('');

    if (reportData.drinkCounts.isNotEmpty) {
      print('🏆 Top-Selling Drinks:');
      final topDrinks = reportData.topSellingDrinks;
      for (int i = 0; i < topDrinks.length; i++) {
        final entry = topDrinks[i];
        print('   ${i + 1}. ${entry.key.displayName}: ${entry.value} orders');
      }
    } else {
      print('📝 No drink sales data available.');
    }

    print('─' * 30);
  }

  Future<void> _manageDrinksFlow() async {
    print('\n☕ --- Manage Drinks ---');

    print('1. 👀 View All Drinks');
    print('2. ➕ Add New Drink');
    print('3. 🔙 Back to Main Menu');

    final choice = _getInput('Enter your choice: ');

    switch (choice) {
      case '1':
        await _viewDrinksFlow();
        break;
      case '2':
        await _addDrinkFlow();
        break;
      case '3':
        return;
      default:
        print('❌ Invalid choice.');
    }
  }

  Future<void> _viewDrinksFlow() async {
    print('\n👀 --- All Drinks ---');

    final drinks = _stateManager.drinksState.drinks;

    if (drinks.isEmpty) {
      print('📝 No drinks available.');
      return;
    }

    for (int i = 0; i < drinks.length; i++) {
      final drink = drinks[i];
      print('${i + 1}. ${drink.name} (${drink.type.displayName}) - ${drink.price.toStringAsFixed(2)} EGP');
    }

    print('\n📊 Total drinks: ${drinks.length}');
  }

  Future<void> _addDrinkFlow() async {
    print('\n➕ --- Add New Drink ---');

    final name = _getInput('Enter drink name: ');
    if (name.trim().isEmpty) {
      print('❌ Drink name cannot be empty.');
      return;
    }

    print('\n🏷️ Drink Types:');
    final drinkTypes = DrinkType.values;
    for (int i = 0; i < drinkTypes.length; i++) {
      print('${i + 1}. ${drinkTypes[i].displayName}');
    }

    final typeChoice = _getInput('Select drink type (1-${drinkTypes.length}): ');
    final typeIndex = int.tryParse(typeChoice);

    if (typeIndex == null || typeIndex < 1 || typeIndex > drinkTypes.length) {
      print('❌ Invalid drink type selection.');
      return;
    }

    final selectedType = drinkTypes[typeIndex - 1];

    final priceInput = _getInput('Enter price (EGP): ');
    final price = double.tryParse(priceInput);

    if (price == null || price < 0) {
      print('❌ Invalid price. Please enter a positive number.');
      return;
    }

    print('\n📋 Drink Summary:');
    print('Name: $name');
    print('Type: ${selectedType.displayName}');
    print('Price: ${price.toStringAsFixed(2)} EGP');

    final confirm = _getInput('Confirm adding drink? (y/n): ').toLowerCase();
    if (confirm == 'y' || confirm == 'yes') {
      await _stateManager.addNewDrink(
        name: name,
        type: selectedType,
        price: price,
      );
      print('✅ Drink added successfully!');
    } else {
      print('❌ Operation cancelled.');
    }
  }

  Future<void> _searchOrdersFlow() async {
    print('\n🔍 --- Search Orders ---');

    final customerName = _getInput('Enter customer name to search: ');
    if (customerName.trim().isEmpty) {
      print('❌ Customer name cannot be empty.');
      return;
    }

    print('⏳ Searching orders...');
    final orders = await _stateManager.searchOrdersByCustomer(customerName);

    if (orders.isEmpty) {
      print('📝 No orders found for customer: $customerName');
      return;
    }

    print('\n📋 Orders for "$customerName":');
    for (int i = 0; i < orders.length; i++) {
      final order = orders[i];
      print('${i + 1}. ${order}');
      print('   📅 Created: ${_formatDateTime(order.createdAt)}');
      if (order.specialInstructions != null) {
        print('   📝 Instructions: ${order.specialInstructions}');
      }
      print('');
    }

    print('📊 Total orders found: ${orders.length}');
  }

  String _getInput(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync() ?? '';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void dispose() {
    _stateManager.removeListener(_handleStateChanges);
  }
}
