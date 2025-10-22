#!/usr/bin/env dart

import 'dart:io';
import 'package:args/args.dart';
import 'package:pages/page_generator.dart';

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage help');

  try {
    final results = parser.parse(arguments);

    if (results['help'] as bool || arguments.isEmpty) {
      print('Usage: flutter pub run pages:create <page_name>');
      print('   or: dart run pages:create <page_name>');
      print('');
      print('Examples:');
      print('  flutter pub run pages:create login');
      print('  Creates: lib/pages/login/');
      print('');
      print('  flutter pub run pages:create /auth/login');
      print('  Creates: lib/pages/auth/login/');
      print('');
      print('  flutter pub run pages:create /dashboard/admin/settings');
      print('  Creates: lib/pages/dashboard/admin/settings/');
      print('');
      print('This will create:');
      print('  - <folder>/<page_name>.provider.dart');
      print('  - <folder>/<page_name>.controller.dart');
      print('  - <folder>/<page_name>.binding.dart');
      print('  - <folder>/<page_name>.screen.dart');
      print('');
      print('Options:');
      print(parser.usage);
      exit(0);
    }

    final input = results.rest.first;

    if (input.isEmpty) {
      print('Error: Page name cannot be empty');
      exit(1);
    }

    // Parse the input to extract folder path and page name
    String folderPath = '';
    String pageName = input;

    if (input.startsWith('/')) {
      // Remove leading slash and split by /
      final parts = input.substring(1).split('/');
      if (parts.isEmpty || parts.last.isEmpty) {
        print('Error: Invalid path format');
        exit(1);
      }

      pageName = parts.last;
      if (parts.length > 1) {
        folderPath = parts.sublist(0, parts.length - 1).join('/');
      }
    }

    // Validate page name (should be lowercase with optional underscores)
    if (!RegExp(r'^[a-z_][a-z0-9_]*$').hasMatch(pageName)) {
      print('Error: Page name should be lowercase with underscores only');
      print('Example: login, user_profile, my_page');
      exit(1);
    }

    // Validate folder path parts if present
    if (folderPath.isNotEmpty) {
      final folderParts = folderPath.split('/');
      for (final part in folderParts) {
        if (!RegExp(r'^[a-z_][a-z0-9_]*$').hasMatch(part)) {
          print(
            'Error: Folder name "$part" should be lowercase with underscores only',
          );
          exit(1);
        }
      }
    }

    final displayPath = folderPath.isEmpty ? pageName : '$folderPath/$pageName';
    print('Generating page: $displayPath');

    final generator = PageGenerator(pageName, folderPath: folderPath);
    generator.generate();

    print('');
    print('✓ Page generated successfully!');
    print('');
  } catch (e) {
    print('Error: $e');
    exit(1);
  }
}
