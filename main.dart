// main.dart
// Application Entry Point - Dependency Injection & App Initialization

import 'models/models.dart';
import 'repositories/repositories.dart';
import 'services/services.dart';
import 'state_management/app_state.dart';
import 'ui/console_ui.dart';

void main() async {
  print('🚀 Starting Smart Ahwa Manager...');

  // Dependency Injection Setup (DIP - Dependency Inversion Principle)
  // We can easily swap implementations here without changing the rest of the code

  // 1. Create Repository instances (Data Layer)
  final DrinkRepository drinkRepository = InMemoryDrinkRepository();
  final OrderRepository orderRepository = InMemoryOrderRepository();

  // 2. Create Service instances (Business Logic Layer)
  // Services depend on Repository abstractions, not concrete implementations
  final OrderService orderService = AhwaOrderService(
    orderRepository: orderRepository,
    drinkRepository: drinkRepository,
  );

  final DrinkService drinkService = AhwaDrinkService(
    drinkRepository: drinkRepository,
  );

  final ReportService reportService = AhwaReportService(
    orderRepository: orderRepository,
  );

  // 3. Create State Manager (State Management Layer)
  // State Manager depends on Service abstractions
  final AhwaAppStateManager stateManager = AhwaAppStateManager(
    orderService: orderService,
    drinkService: drinkService,
    reportService: reportService,
  );

  // 4. Create UI (Presentation Layer)
  // UI depends on State Manager
  final ConsoleUI ui = ConsoleUI(stateManager: stateManager);

  try {
    // 5. Run the application
    await ui.run();
  } catch (e) {
    print('💥 Application error: $e');
  } finally {
    // 6. Clean up resources
    ui.dispose();
    print('🧹 Application resources cleaned up.');
  }
}

// Alternative main function for testing with mock repositories
void mainWithMocks() async {
  print('🧪 Starting Smart Ahwa Manager with Mock Data...');

  // Use mock repositories for testing
  final DrinkRepository drinkRepository =
      InMemoryDrinkRepository(); // Could be MockDrinkRepository
  final OrderRepository orderRepository =
      MockOrderRepository(); // Mock implementation

  final OrderService orderService = AhwaOrderService(
    orderRepository: orderRepository,
    drinkRepository: drinkRepository,
  );

  final DrinkService drinkService = AhwaDrinkService(
    drinkRepository: drinkRepository,
  );

  final ReportService reportService = AhwaReportService(
    orderRepository: orderRepository,
  );

  final AhwaAppStateManager stateManager = AhwaAppStateManager(
    orderService: orderService,
    drinkService: drinkService,
    reportService: reportService,
  );

  final ConsoleUI ui = ConsoleUI(stateManager: stateManager);

  try {
    await ui.run();
  } catch (e) {
    print('💥 Application error: $e');
  } finally {
    ui.dispose();
    print('🧹 Application resources cleaned up.');
  }
}

// Factory function for creating the app with different configurations
AhwaAppStateManager createApp({
  DrinkRepository? drinkRepository,
  OrderRepository? orderRepository,
}) {
  // Use provided repositories or create default ones
  final drinkRepo = drinkRepository ?? InMemoryDrinkRepository();
  final orderRepo = orderRepository ?? InMemoryOrderRepository();

  // Create services
  final orderService = AhwaOrderService(
    orderRepository: orderRepo,
    drinkRepository: drinkRepo,
  );

  final drinkService = AhwaDrinkService(
    drinkRepository: drinkRepo,
  );

  final reportService = AhwaReportService(
    orderRepository: orderRepo,
  );

  // Create and return state manager
  return AhwaAppStateManager(
    orderService: orderService,
    drinkService: drinkService,
    reportService: reportService,
  );
}

/*
Architecture Summary:

📁 Project Structure:
├── models/          - Data models (Drink, Order, etc.)
├── repositories/    - Data access layer (abstractions + implementations)
├── services/        - Business logic layer
├── state_management/- Application state management
├── ui/             - User interface layer
└── main.dart       - Application entry point & DI setup

🏗️ Architecture Principles Applied:

1. **Layered Architecture**: Clear separation between Data, Business Logic, State Management, and UI layers

2. **Dependency Inversion Principle (DIP)**: 
   - High-level modules (Services, State Manager) depend on abstractions (Repository interfaces)
   - Low-level modules (Repository implementations) depend on abstractions
   - Dependencies are injected from the top (main.dart)

3. **Single Responsibility Principle (SRP)**:
   - Each class has one reason to change
   - Models: Data representation
   - Repositories: Data access
   - Services: Business logic
   - State Manager: State management
   - UI: User interaction

4. **Open-Closed Principle (OCP)**:
   - Easy to add new Repository implementations (e.g., FirestoreOrderRepository)
   - Easy to add new Service implementations
   - Easy to add new UI implementations (e.g., Flutter UI)

5. **Interface Segregation Principle (ISP)**:
   - Repository interfaces are focused and specific
   - Service interfaces are role-specific

6. **Liskov Substitution Principle (LSP)**:
   - Any Repository implementation can be substituted without breaking the system
   - Any Service implementation can be substituted

🔄 Data Flow:
UI → State Manager → Services → Repositories → Data Storage

🧪 Testing Benefits:
- Easy to mock repositories for unit testing
- Easy to test services in isolation
- Easy to test state management logic
- Clear boundaries between layers

🚀 Extensibility:
- Add new drink types: Extend DrinkType enum
- Add new storage: Implement new Repository
- Add new business rules: Extend Services
- Add new UI: Implement new UI layer (Flutter, Web, etc.)
*/
