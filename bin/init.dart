#!/usr/bin/env dart

import 'dart:io';
import 'package:args/args.dart';
import 'package:pages/project_initializer.dart';

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage help');

  try {
    final results = parser.parse(arguments);

    if (results['help'] as bool) {
      print('Usage: flutter pub run pages:init');
      print('   or: dart run pages:init');
      print('');
      print('Initializes your Flutter project with the required structure:');
      print('  - lib/cores/base.provider.dart (base API provider class)');
      print('  - lib/cores/routes.dart (GetX routes configuration)');
      print('  - lib/pages/ (empty directory for generated pages)');
      print('');
      print(
        'This command should be run once at the beginning of your project.',
      );
      print('');
      print('Options:');
      print(parser.usage);
      exit(0);
    }

    print('Initializing project structure...');
    print('');

    final initializer = ProjectInitializer();
    initializer.initialize();
  } catch (e) {
    print('Error: $e');
    exit(1);
  }
}
