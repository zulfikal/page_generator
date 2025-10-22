import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';

class PageGenerator {
  final String pageName;
  final String folderPath;
  late final String pascalName;
  late final String pageDir;
  late final String importPath;
  late final String packageName;

  PageGenerator(this.pageName, {this.folderPath = ''}) {
    pascalName = _toPascalCase(pageName);
    packageName = _getPackageName();

    // Build the directory path
    if (folderPath.isEmpty) {
      pageDir = path.join('lib', 'pages', pageName);
      importPath = 'pages/$pageName';
    } else {
      pageDir = path.join('lib', 'pages', folderPath, pageName);
      importPath = 'pages/$folderPath/$pageName';
    }
  }

  void generate() {
    // Check if we're in a Flutter project
    if (!File('pubspec.yaml').existsSync()) {
      throw Exception(
        'Not in a Flutter project. Please run this command from the project root.',
      );
    }

    // Create the page directory
    final dir = Directory(pageDir);
    if (dir.existsSync()) {
      throw Exception('Page "$pageName" already exists at $pageDir');
    }

    dir.createSync(recursive: true);

    // Generate all files
    _createProviderFile();
    _createControllerFile();
    _createBindingFile();
    _createScreenFile();

    // ignore: avoid_print
    print('Created files:');
    // ignore: avoid_print
    print('  ✓ $pageDir/$pageName.provider.dart');
    // ignore: avoid_print
    print('  ✓ $pageDir/$pageName.controller.dart');
    // ignore: avoid_print
    print('  ✓ $pageDir/$pageName.binding.dart');
    // ignore: avoid_print
    print('  ✓ $pageDir/$pageName.screen.dart');
  }

  void _createProviderFile() {
    final content =
        '''import 'package:$packageName/cores/base.provider.dart';

class ${pascalName}Provider extends BaseProvider {}
''';
    _writeFile('$pageName.provider.dart', content);
  }

  void _createControllerFile() {
    final content =
        '''import 'package:get/get.dart';
import 'package:$packageName/$importPath/$pageName.provider.dart';

class ${pascalName}Controller extends GetxController {
  final ${pascalName}Provider provider;

  ${pascalName}Controller({required this.provider});
}
''';
    _writeFile('$pageName.controller.dart', content);
  }

  void _createBindingFile() {
    final content =
        '''import 'package:get/instance_manager.dart';
import 'package:$packageName/$importPath/$pageName.controller.dart';
import 'package:$packageName/$importPath/$pageName.provider.dart';

class ${pascalName}Binding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ${pascalName}Provider());
    Get.put(${pascalName}Controller(provider: Get.find<${pascalName}Provider>()));
  }
}
''';
    _writeFile('$pageName.binding.dart', content);
  }

  void _createScreenFile() {
    final content =
        '''import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:$packageName/$importPath/$pageName.controller.dart';

class ${pascalName}Screen extends GetView<${pascalName}Controller> {
  const ${pascalName}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('$pascalName')),
      body: const Center(child: Text('$pascalName Screen')),
    );
  }
}
''';
    _writeFile('$pageName.screen.dart', content);
  }

  void _writeFile(String fileName, String content) {
    final file = File(path.join(pageDir, fileName));
    file.writeAsStringSync(content);
  }

  String _toPascalCase(String input) {
    return input
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join('');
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
