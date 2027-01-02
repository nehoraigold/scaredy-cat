import 'package:flutter_test/flutter_test.dart';

import 'layer.dart';
import 'source_file.dart';
import 'temp_project.dart';

/// Declares a setting: StoredChoice, or a class that extends it directly or
/// through another preference.
final _settingClass = RegExp(
  r'class\s+(StoredChoice\b|\w+\s+extends\s+(StoredChoice|\w+Preference)\b)',
);

/// Every file under [libRoot] that declares a setting.
Set<String> _settingsIn(String libRoot) => {
  for (final file in SourceFile.allUnder(libRoot))
    if (file.source.contains(_settingClass)) file.libPath,
};

/// Every application file under [libRoot] that imports a setting without
/// being one.
List<String> _offendersIn(String libRoot) {
  final settings = _settingsIn(libRoot);
  final settingUris = {
    for (final path in settings) Uri.parse('package:${Layer.package}/$path'),
  };
  return [
    for (final file in SourceFile.allUnder(libRoot))
      if (file.layer == Layer.application &&
          !settings.contains(file.libPath) &&
          file.imports.any(settingUris.contains))
        file.libPath,
  ];
}

const _settingsFolder = 'application/settings';
const _storedChoice = '$_settingsFolder/stored_choice.dart';
const _skipAmount = '$_settingsFolder/skip_amount_preference.dart';
const _forwardSkip = '$_settingsFolder/forward_skip_preference.dart';
const _dismissal = 'application/warnings/offer_dismissal.dart';

String _import(String libPath) =>
    "import 'package:${Layer.package}/$libPath';\n";

/// A project with one setting of each kind and nothing that breaks the rule.
TempProject _projectWithSettings() {
  final project = TempProject();
  addTearDown(project.delete);
  return project
    ..write(
      'lib/$_storedChoice',
      'abstract class StoredChoice<T extends Object> extends ChangeNotifier {}',
    )
    ..write(
      'lib/$_skipAmount',
      '${_import(_storedChoice)}'
          'abstract base class SkipAmountPreference '
          'extends StoredChoice<String> {}',
    )
    ..write(
      'lib/$_forwardSkip',
      '${_import(_skipAmount)}'
          'final class ForwardSkipPreference extends SkipAmountPreference {}',
    )
    ..write(
      'lib/$_dismissal',
      '${_import(_storedChoice)}'
          'final class OfferDismissal extends StoredChoice<bool> {}',
    );
}

void main() {
  test('#573 AC-1: no application class imports a setting', () {
    expect(_offendersIn('lib'), isEmpty);
  });

  test('#573 AC-2: an application class that imports any kind of setting '
      'fails', () {
    final project = _projectWithSettings()
      ..importing('application/device/direct.dart', [
        'package:${Layer.package}/$_skipAmount',
      ])
      ..importing('application/device/indirect.dart', [
        'package:${Layer.package}/$_forwardSkip',
      ])
      ..importing('application/device/base.dart', [
        'package:${Layer.package}/$_storedChoice',
      ])
      ..importing('application/device/other_name.dart', [
        'package:${Layer.package}/$_dismissal',
      ])
      ..importing('application/device/relative.dart', [
        '../settings/skip_amount_preference.dart',
      ]);

    expect(
      _offendersIn(project.libRoot),
      unorderedEquals([
        'application/device/direct.dart',
        'application/device/indirect.dart',
        'application/device/base.dart',
        'application/device/other_name.dart',
        'application/device/relative.dart',
      ]),
    );
  });

  test('#573 AC-3: settings, interfaces, wiring and UI pass', () {
    const interface = 'application/warnings/result_recorder.dart';
    final project = _projectWithSettings()
      ..write('lib/$interface', 'abstract interface class ResultRecorder {}')
      ..importing('application/warnings/controller.dart', [
        'package:${Layer.package}/$interface',
      ])
      ..importing('composition_root/providers.dart', [
        'package:${Layer.package}/$_forwardSkip',
      ])
      ..importing('ui/settings/skip_row.dart', [
        'package:${Layer.package}/$_forwardSkip',
      ]);

    expect(_offendersIn(project.libRoot), isEmpty);
  });

  test('#573 AC-4: a setting whose extends is on the next line counts', () {
    const longName = '$_settingsFolder/long_preference.dart';
    final project = _projectWithSettings()
      ..write(
        'lib/$longName',
        'final class AVeryLongNamePreference\n'
            '    extends StoredChoice<bool> {}',
      )
      ..importing('application/device/keeper.dart', [
        'package:${Layer.package}/$longName',
      ]);

    expect(_offendersIn(project.libRoot), ['application/device/keeper.dart']);
  });

  test('#573 AC-5: the real settings are detected', () {
    expect(
      _settingsIn('lib'),
      containsAll([
        'application/settings/stored_choice.dart',
        'application/settings/crash_reports_preference.dart',
        'application/playback/forward_skip_preference.dart',
        'application/warnings/warning_test_offer_dismissal.dart',
      ]),
    );
  });
}
