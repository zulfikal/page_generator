# Pages - Flutter Page Generator

A command-line tool for Flutter that automatically generates boilerplate code for new pages using the GetX state management pattern. This package helps you quickly scaffold pages with a clean architecture following the Provider-Controller-Binding-Screen pattern.

## Features

- **Rapid Page Generation**: Create a complete page structure with a single command
- **GetX Pattern Support**: Automatically generates Provider, Controller, Binding, and Screen files
- **Nested Page Support**: Organize pages in folders with slash notation
- **Clean Architecture**: Enforces separation of concerns with distinct layers
- **Type-Safe**: Generated code is fully typed and ready to use
- **Validation**: Built-in naming convention validation

## Getting Started

### Prerequisites

- Flutter SDK installed
- A Flutter project using [GetX](https://pub.dev/packages/get) for state management
- Your project should have a `BaseProvider` class

### Installation

Add this package to your `pubspec.yaml` under `dev_dependencies`:

```yaml
dev_dependencies:
  pages:
    git:
      url: https://github.com/zulfikal/page_generator.git
```

Then run:

```bash
flutter pub get
```

## Usage

### Basic Command

Run the command from your Flutter project root:

```bash
dart run pages:create <page_name>
```

Or using Flutter pub:

```bash
flutter pub run pages:create <page_name>
```

### Examples

#### Simple Page

```bash
dart run pages:create login
```

This creates:
```
lib/pages/login/
├── login.provider.dart
├── login.controller.dart
├── login.binding.dart
└── login.screen.dart
```

#### Nested Pages

```bash
dart run pages:create /auth/login
```

This creates:
```
lib/pages/auth/login/
├── login.provider.dart
├── login.controller.dart
├── login.binding.dart
└── login.screen.dart
```

#### Deeply Nested Pages

```bash
dart run pages:create /dashboard/admin/settings
```

This creates:
```
lib/pages/dashboard/admin/settings/
├── settings.provider.dart
├── settings.controller.dart
├── settings.binding.dart
└── settings.screen.dart
```

### Generated Files

Each command generates four files:

#### 1. Provider (`*.provider.dart`)
Handles data access and business logic:
```dart
import 'package:scaffolding/cores/base.provider.dart';

class LoginProvider extends BaseProvider {}
```

#### 2. Controller (`*.controller.dart`)
Manages state and UI logic:
```dart
import 'package:get/get.dart';
import 'package:scaffolding/pages/login/login.provider.dart';

class LoginController extends GetxController {
  final LoginProvider provider;

  LoginController({required this.provider});
}
```

#### 3. Binding (`*.binding.dart`)
Handles dependency injection:
```dart
import 'package:get/instance_manager.dart';
import 'package:scaffolding/pages/login/login.controller.dart';
import 'package:scaffolding/pages/login/login.provider.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginProvider());
    Get.put(LoginController(provider: Get.find<LoginProvider>()));
  }
}
```

#### 4. Screen (`*.screen.dart`)
The UI widget:
```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scaffolding/pages/login/login.controller.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: const Center(child: Text('Login Screen')),
    );
  }
}
```

### Integrating the Generated Page

After generating a page, follow these steps:

#### 1. Add the Route

Add the page route to your `lib/cores/routes.dart` file:

```dart
GetPage(
  name: '/login',
  binding: LoginBinding(),
  page: () => const LoginScreen(),
),
```

#### 2. Navigate to the Page

Use GetX navigation:

```dart
Get.toNamed('/login');
```

## Naming Conventions

### Valid Names

Page names and folder paths must follow these rules:
- Lowercase letters only
- Can include underscores and numbers
- Must start with a letter or underscore
- Pattern: `^[a-z_][a-z0-9_]*$`

**Valid examples:**
- `login`
- `user_profile`
- `settings_2`
- `/auth/reset_password`

**Invalid examples:**
- `Login` (uppercase)
- `user-profile` (hyphens not allowed)
- `2settings` (cannot start with number)
- `user profile` (spaces not allowed)

### Generated Class Names

The tool automatically converts snake_case names to PascalCase:
- `login` → `LoginController`, `LoginScreen`, etc.
- `user_profile` → `UserProfileController`, `UserProfileScreen`, etc.

## Configuration Requirements

Your Flutter project must have:

1. **GetX Package**: Add to `pubspec.yaml`
   ```yaml
   dependencies:
     get: ^4.6.5
   ```

2. **BaseProvider Class**: Create at `lib/cores/base.provider.dart`
   ```dart
   class BaseProvider {}
   ```

3. **Package Name**: The generator assumes your package is named `scaffolding`. If using a different name, you'll need to update the import statements in generated files.

## Command Options

### Help

Display usage information:

```bash
dart run pages:create --help
```

or

```bash
dart run pages:create -h
```

## Error Handling

The tool will display helpful error messages for common issues:

- **Not in Flutter project**: Run from project root where `pubspec.yaml` exists
- **Page already exists**: Cannot overwrite existing pages
- **Invalid naming**: Use lowercase with underscores only
- **Empty page name**: Page name cannot be empty

## Architecture Pattern

This generator enforces a clean architecture with clear separation of concerns:

```
┌─────────────┐
│   Screen    │  ← UI Layer (Flutter widgets)
│  (GetView)  │
└──────┬──────┘
       │
┌──────▼──────────┐
│   Controller    │  ← State Management Layer
│ (GetxController)│
└──────┬──────────┘
       │
┌──────▼──────┐
│  Provider   │  ← Data/Business Logic Layer
│(BaseProvider)│
└─────────────┘
```

The **Binding** class manages dependency injection for all layers.

## Tips

1. **Organize by Feature**: Use nested paths to group related pages
   ```bash
   dart run pages:create /auth/login
   dart run pages:create /auth/register
   dart run pages:create /auth/forgot_password
   ```

2. **Consistent Naming**: Follow Flutter/Dart naming conventions for better code readability

3. **Custom BaseProvider**: Implement common functionality in `BaseProvider` that all providers can inherit

4. **Route Organization**: Consider grouping routes by feature in your routes file

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Additional Resources

- [GetX Documentation](https://pub.dev/packages/get)
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Package Development](https://dart.dev/guides/libraries/create-packages)
