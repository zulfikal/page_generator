import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';

class ProjectInitializer {
  late final String packageName;

  ProjectInitializer() {
    packageName = _getPackageName();
  }

  void initialize() {
    // Check if we're in a Flutter project
    if (!File('pubspec.yaml').existsSync()) {
      throw Exception(
        'Not in a Flutter project. Please run this command from the project root.',
      );
    }

    // Check if project has already been initialized
    final coresDir = Directory(path.join('lib', 'cores'));
    final baseProviderFile = File(
      path.join('lib', 'cores', 'base.provider.dart'),
    );
    final routesFile = File(path.join('lib', 'cores', 'routes.dart'));
    final pagesDir = Directory(path.join('lib', 'pages'));

    if (coresDir.existsSync() ||
        baseProviderFile.existsSync() ||
        routesFile.existsSync() ||
        pagesDir.existsSync()) {
      throw Exception(
        'Project already initialized. The required structure already exists.\n'
        'Found existing:\n'
        '${coresDir.existsSync() ? '  - lib/cores/\n' : ''}'
        '${baseProviderFile.existsSync() ? '  - lib/cores/base.provider.dart\n' : ''}'
        '${routesFile.existsSync() ? '  - lib/cores/routes.dart\n' : ''}'
        '${pagesDir.existsSync() ? '  - lib/pages/\n' : ''}'
        'If you want to reinitialize, please remove these files/directories first.',
      );
    }

    // Create directory structure
    _createDirectoryStructure();

    // Create base provider file
    _createBaseProviderFile();

    // Create routes file
    _createRoutesFile();

    // Create or update main.dart file
    _createOrUpdateMainFile();

    // ignore: avoid_print
    print('Project initialized successfully!');
    // ignore: avoid_print
    print('');
    // ignore: avoid_print
    print('Created structure:');
    // ignore: avoid_print
    print('  ✓ lib/cores/base.provider.dart');
    // ignore: avoid_print
    print('  ✓ lib/cores/routes.dart');
    // ignore: avoid_print
    print('  ✓ lib/pages/ (empty directory)');
    // ignore: avoid_print
    print('  ✓ lib/main.dart (created/updated with GetX configuration)');
    // ignore: avoid_print
    print('');
    // ignore: avoid_print
    print('Next steps:');
    // ignore: avoid_print
    print('  1. Update the base URL in lib/cores/base.provider.dart');
    // ignore: avoid_print
    print(
      '  2. Update the authorization token logic in lib/cores/base.provider.dart',
    );
    // ignore: avoid_print
    print('  3. Start creating pages with: dart run pages:create <page_name>');
  }

  void _createDirectoryStructure() {
    // Create cores directory
    final coresDir = Directory(path.join('lib', 'cores'));
    coresDir.createSync(recursive: true);

    // Create pages directory
    final pagesDir = Directory(path.join('lib', 'pages'));
    pagesDir.createSync(recursive: true);
  }

  void _createBaseProviderFile() {
    final content = '''import 'package:get/get.dart';

/// Base provider class that handles common HTTP client configuration
/// All API providers should extend this class
class BaseProvider extends GetConnect {
  @override
  void onInit() {
    super.onInit();

    // TODO: Uncomment and configure authentication if needed
    // AuthModel authModel = Get.find<AppService>().authModel.value;

    // Set up global HTTP client configuration
    httpClient.baseUrl = 'replace with your base url';
    httpClient.defaultContentType = 'application/json';

    // Add global request modifier for authentication
    httpClient.addRequestModifier<dynamic>((request) {
      // Add authorization header to all requests
      request.headers['Authorization'] = 'Bearer replace with your token';
      request.headers['Accept'] = 'application/json';
      return request;
    });

    // Add global response modifier to handle 401 unauthorized responses
    httpClient.addResponseModifier((request, response) {
      // Check if response status code is 401 (Unauthorized)
      if (response.statusCode == 401) {
        // TODO: Handle session expired dialog
      }

      if (response.statusCode == 403) {
        // TODO: Handle forbidden response
      }

      // Handle other error responses
      return response;
    });
  }
}
''';

    final file = File(path.join('lib', 'cores', 'base.provider.dart'));
    file.writeAsStringSync(content);
  }

  void _createRoutesFile() {
    final content = '''import 'package:get/route_manager.dart';

List<GetPage> routes = [];
''';

    final file = File(path.join('lib', 'cores', 'routes.dart'));
    file.writeAsStringSync(content);
  }

  void _createOrUpdateMainFile() {
    final content =
        '''import 'package:get/get.dart';
import 'package:$packageName/cores/routes.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      getPages: routes,
    );
  }
}
''';

    final file = File(path.join('lib', 'main.dart'));
    file.writeAsStringSync(content);
  }

  String _getPackageName() {
    try {
      final pubspecFile = File('pubspec.yaml');
      if (!pubspecFile.existsSync()) {
        throw Exception(
          'pubspec.yaml not found. Please run this command from the project root.',
        );
      }

      final pubspecContent = pubspecFile.readAsStringSync();
      final pubspecYaml = loadYaml(pubspecContent) as YamlMap;

      final name = pubspecYaml['name'];
      if (name == null || name.toString().isEmpty) {
        throw Exception(
          'Package name not found in pubspec.yaml. Please ensure your pubspec.yaml has a "name" field.',
        );
      }

      return name.toString();
    } catch (e) {
      throw Exception('Failed to read package name from pubspec.yaml: $e');
    }
  }
}
