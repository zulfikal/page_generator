# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Flutter/Dart CLI package that generates boilerplate code for Flutter pages using the GetX state management pattern. The package is designed to be used as a command-line tool to scaffold new pages in a Flutter project.

**Package name**: `pages`
**Executables**:
- `init` - Initializes project structure
- `create` - Generates new pages

## Architecture

### Code Generation Pattern

The package follows a specific architectural pattern for generated pages:

1. **Provider** (`*.provider.dart`): Extends `BaseProvider` - handles data access/business logic layer
2. **Controller** (`*.controller.dart`): Extends GetX's `GetxController` - manages state and UI logic, depends on Provider
3. **Binding** (`*.binding.dart`): Extends GetX's `Bindings` - handles dependency injection setup
4. **Screen** (`*.screen.dart`): Extends GetX's `GetView` - the UI widget

### Dependency Flow

```
Screen (GetView) → Controller (GetxController) → Provider (BaseProvider)
         ↑                                              ↑
         └──────── Binding (dependency injection) ──────┘
```

### Generated File Structure

When generating a page, files are created in `lib/pages/[optional_path]/[page_name]/`:
- Pages can be nested using forward-slash notation (e.g., `/auth/login` creates `lib/pages/auth/login/`)
- All four files are placed in the same directory
- Import paths automatically use the package name from the host project's `pubspec.yaml`

### Key Components

- **[bin/init.dart](bin/init.dart)**: CLI entry point for project initialization
- **[lib/project_initializer.dart](lib/project_initializer.dart)**: Creates initial project structure (cores/ and pages/ directories)
- **[bin/create.dart](bin/create.dart)**: CLI entry point for page generation with argument parsing and validation
- **[lib/page_generator.dart](lib/page_generator.dart)**: Core generator logic that creates the four file templates

## Common Commands

### Initializing a New Project

Before creating pages, initialize your project structure:

```bash
# Run from within a Flutter project that has this package as a dependency
dart run pages:init

# Or using Flutter pub
flutter pub run pages:init
```

This creates:
- `lib/cores/base.provider.dart` - Base API provider class extending GetX's GetConnect
- `lib/cores/routes.dart` - GetX routes configuration file
- `lib/pages/` - Empty directory for generated pages

### Creating Pages

After initialization, create pages using the create command:

```bash
# Run from within a Flutter project that has this package as a dependency
dart run pages:create <page_name>

# Or using Flutter pub
flutter pub run pages:create <page_name>
```

### Examples

```bash
# Simple page (creates lib/pages/login/)
dart run pages:create login

# Nested page (creates lib/pages/auth/login/)
dart run pages:create /auth/login

# Deeply nested (creates lib/pages/dashboard/admin/settings/)
dart run pages:create /dashboard/admin/settings
```

### Development Commands

```bash
# Install dependencies
dart pub get

# Run tests
dart test

# Analyze code
dart analyze

# Check formatting
dart format --output=none --set-exit-if-changed .

# Format code
dart format .
```

## Important Constraints

### Naming Conventions

- **Page names**: Must be lowercase with underscores only (snake_case)
- **Folder paths**: Each segment must follow the same lowercase underscore convention
- **Validation regex**: `^[a-z_][a-z0-9_]*$`
- **Generated classes**: Automatically converted to PascalCase

### Host Project Assumptions

The generated code assumes the target Flutter project:
1. Uses the GetX state management library
2. Has a valid package name defined in `pubspec.yaml` (automatically detected and used in imports)
3. Has a `BaseProvider` class at `package:<your_package_name>/cores/base.provider.dart`
4. Has a routes file at `lib/cores/routes.dart` where routes should be registered

### File Generation Rules

- The CLI must be run from the Flutter project root (checks for `pubspec.yaml`)
- Will not overwrite existing pages - throws an error if the directory exists
- Creates all four files atomically (provider, controller, binding, screen)

## Code Modification Guidelines

When modifying the generator:

1. **Template changes**: Update the string templates in `PageGenerator` methods (`_createProviderFile`, `_createControllerFile`, `_createBindingFile`, `_createScreenFile`)
2. **Path logic**: Be careful with `path.join()` usage - it handles cross-platform path separators
3. **Import path generation**: The `importPath` property constructs the package-relative import path
4. **Validation**: Input validation happens in [bin/create.dart](bin/create.dart) before passing to the generator

## Testing

Currently the test file [test/pages_test.dart](test/pages_test.dart) is empty. When adding tests, consider:

- Testing the `PageGenerator` class with various folder paths
- Validating the naming convention regex patterns
- Verifying generated file contents
- Testing error cases (existing directories, invalid names, non-Flutter projects)
