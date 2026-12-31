import 'package:flutter_test/flutter_test.dart';

import 'architecture_check.dart';
import 'layer.dart';
import 'temp_project.dart';

const _own = 'package:${Layer.package}';
const _check = ArchitectureCheck();

/// Packages that neither domain nor application may import.
const _outerPackages = [
  'package:material_ui/material_ui.dart',
  'package:http/http.dart',
  'package:flutter_local_notifications/flutter_local_notifications.dart',
  'package:timezone/timezone.dart',
];

/// The `ui/` folders that hold only subfolders.
const _dividedUiFolders = ['ui/components', 'ui/navigation', 'ui/formatting'];

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  /// The problems of one file importing [uri], planted at [libPath].
  List<String> problemsOf(String libPath, String uri) {
    final file = project.importing(libPath, [uri]);
    return [..._check.layerProblems(file), ..._check.packageProblems(file)];
  }

  void expectFails(String libPath, String uri) {
    final problems = problemsOf(libPath, uri);
    expect(problems, hasLength(1), reason: '$libPath importing $uri');
    expect(problems.single, contains(libPath));
    expect(problems.single, contains(uri));
  }

  void expectPasses(String libPath, String uri) =>
      expect(problemsOf(libPath, uri), isEmpty, reason: '$libPath → $uri');

  test('AC-5: a domain file may not import Flutter or http', () {
    expectFails('domain/a.dart', 'package:flutter/foundation.dart');
    expectFails('domain/a.dart', 'package:material_ui/material_ui.dart');
    expectFails('domain/a.dart', 'package:http/http.dart');
    expectPasses('domain/a.dart', 'dart:async');
  });

  test('AC-6: a domain file may not import any other layer', () {
    for (final folder in ['data', 'application', 'ui', 'composition_root']) {
      expectFails('domain/a.dart', '$_own/$folder/x.dart');
    }
    expectPasses('domain/a.dart', '$_own/domain/x.dart');
  });

  test('AC-7: application may import domain, not data, ui or '
      'composition_root', () {
    for (final folder in ['data', 'ui', 'composition_root']) {
      expectFails('application/a.dart', '$_own/$folder/x.dart');
    }
    expectPasses('application/a.dart', '$_own/domain/x.dart');
  });

  test('AC-8: ui may import application and domain, not data or '
      'composition_root', () {
    for (final folder in ['data', 'composition_root']) {
      expectFails('ui/a.dart', '$_own/$folder/x.dart');
    }
    expectPasses('ui/a.dart', '$_own/application/x.dart');
    expectPasses('ui/a.dart', '$_own/domain/x.dart');
  });

  test('AC-9: data may import domain, not application, ui or '
      'composition_root', () {
    for (final folder in ['application', 'ui', 'composition_root']) {
      expectFails('data/a.dart', '$_own/$folder/x.dart');
    }
    expectPasses('data/a.dart', '$_own/domain/x.dart');
  });

  test('AC-10, #457 AC-4: main.dart and composition_root/ may import every '
      'layer', () {
    // A file outside every layer has no rules, so it would pass too.
    expect(Layer.ofPath('composition_root/a.dart'), Layer.compositionRoot);
    for (final folder in [
      'domain',
      'data',
      'application',
      'ui',
      'composition_root',
    ]) {
      expectPasses('main.dart', '$_own/$folder/x.dart');
      expectPasses('composition_root/a.dart', '$_own/$folder/x.dart');
    }
    expectPasses('main.dart', 'package:http/http.dart');
  });

  test('AC-11: relative imports and exports are enforced too', () {
    final relative = problemsOf('ui/screens/a.dart', '../../data/x.dart');
    expect(relative.single, contains('$_own/data/x.dart'));
    project.write('lib/domain/b.dart', "export '../ui/x.dart';\n");

    final problems = project.problems();
    expect(problems, hasLength(2));
    final exportProblem = allOf(
      contains('domain/b.dart'),
      contains('$_own/ui/x.dart'),
    );
    expect(problems, contains(exportProblem));
  });

  test('#457 AC-6: a file in a data topic folder follows the data rules', () {
    const nested = 'data/movies/a.dart';
    for (final folder in ['application', 'ui', 'composition_root']) {
      expectFails(nested, '$_own/$folder/x.dart');
    }
    expectFails(nested, 'package:material_ui/material_ui.dart');
    final relative = problemsOf(nested, '../../ui/x.dart');
    expect(relative.single, contains('$_own/ui/x.dart'));
    expectPasses(nested, '$_own/domain/x.dart');
  });

  test('#457 AC-6: other layers may not import from a data topic folder', () {
    for (final folder in ['domain', 'application', 'ui']) {
      expectFails('$folder/a.dart', '$_own/data/movies/x.dart');
    }
  });

  test('#458 AC-4: a file in a domain topic folder follows the domain '
      'rules', () {
    const nested = 'domain/movies/a.dart';
    for (final folder in ['data', 'application', 'ui', 'composition_root']) {
      expectFails(nested, '$_own/$folder/x.dart');
    }
    expectFails(nested, 'package:flutter/foundation.dart');
    for (final package in _outerPackages) {
      expectFails(nested, package);
    }
    final relative = problemsOf(nested, '../../ui/x.dart');
    expect(relative.single, contains('$_own/ui/x.dart'));
    expectPasses(nested, 'dart:async');
    expectPasses(nested, '$_own/domain/playback/x.dart');
  });

  test('#458 AC-5: a file in an application topic folder follows the '
      'application rules', () {
    const nested = 'application/movies/a.dart';
    for (final folder in ['data', 'ui', 'composition_root']) {
      expectFails(nested, '$_own/$folder/x.dart');
    }
    expectFails(nested, 'package:flutter/widgets.dart');
    expectFails(nested, 'package:flutter/services.dart');
    for (final package in _outerPackages) {
      expectFails(nested, package);
    }
    final relative = problemsOf(nested, '../../ui/x.dart');
    expect(relative.single, contains('$_own/ui/x.dart'));
    expectPasses(nested, 'package:flutter/foundation.dart');
    expectPasses(nested, '$_own/domain/movies/x.dart');
  });

  test('#458 AC-6: imports from a topic folder follow the layer rules', () {
    for (final folder in ['domain', 'data']) {
      expectFails('$folder/a.dart', '$_own/application/movies/x.dart');
    }
    expectPasses('ui/a.dart', '$_own/application/movies/x.dart');
    for (final folder in ['application', 'data']) {
      expectPasses('$folder/a.dart', '$_own/domain/movies/x.dart');
    }
  });

  for (final folder in _dividedUiFolders) {
    final nested = '$folder/movies/a.dart';

    test('#455 AC-2: a file in a $folder/ subfolder may not import data or '
        'composition_root', () {
      expectFails(nested, '$_own/data/movies/x.dart');
      expectFails(nested, '$_own/composition_root/x.dart');
      final relative = problemsOf(nested, '../../../data/x.dart');
      expect(
        relative.single,
        allOf(contains(nested), contains('$_own/data/x.dart')),
      );
    });

    test('#455 AC-3: a file in a $folder/ subfolder may import application '
        'and domain', () {
      expectPasses(nested, '$_own/application/movies/x.dart');
      expectPasses(nested, '$_own/domain/movies/x.dart');
    });
  }

  test('AC-36 (#141): application imports at most flutter/foundation', () {
    expectPasses('application/a.dart', 'package:flutter/foundation.dart');
    expectFails('application/a.dart', 'package:flutter/widgets.dart');
    expectFails('application/a.dart', 'package:flutter/services.dart');
    expectFails('application/a.dart', 'package:material_ui/material_ui.dart');
  });

  test('AC-36 (#141): data wraps Flutter libraries, never material', () {
    expectPasses('data/a.dart', 'package:flutter/services.dart');
    expectPasses('data/a.dart', 'package:flutter/widgets.dart');
    expectFails('data/a.dart', 'package:material_ui/material_ui.dart');
    expectFails('data/a.dart', 'package:flutter/material.dart');
  });

  test('AC-36 (#141): only data and composition_root/ use the notification '
      'plugin', () {
    const plugin =
        'package:flutter_local_notifications/'
        'flutter_local_notifications.dart';
    const timezone = 'package:timezone/timezone.dart';
    for (final folder in ['domain', 'application', 'ui']) {
      expectFails('$folder/a.dart', plugin);
      expectFails('$folder/a.dart', timezone);
    }
    expectPasses('data/a.dart', plugin);
    expectPasses('composition_root/a.dart', plugin);
  });

  test('AC-12: single- and double-quoted directives are both parsed', () {
    project.write(
      'lib/ui/a.dart',
      "import \"$_own/data/x.dart\";\nimport '$_own/data/y.dart';\n",
    );

    expect(project.problems(), hasLength(2));
  });
}
