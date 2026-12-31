import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/ui/formatting/build_info/build_info_lines.dart';
import 'package:scaredy_cat/ui/formatting/build_info/developer_info_labels.dart';

void main() {
  test('AC-9: the version with its build number, without, or Unknown', () {
    expect(
      DeveloperInfoLabels.version(
        const BuildInfo(versionName: '0.0.1', buildNumber: 1),
      ),
      '0.0.1 (1)',
    );
    expect(
      DeveloperInfoLabels.version(const BuildInfo(versionName: '0.0.1')),
      '0.0.1',
    );
    expect(DeveloperInfoLabels.version(BuildInfo.unknown), 'Unknown');
    expect(
      DeveloperInfoLabels.version(const BuildInfo(buildNumber: 1)),
      'Unknown',
    );
  });

  test('AC-9: versionAndBuild is null only for an unknown name', () {
    expect(BuildInfoLines.versionAndBuild(BuildInfo.unknown), isNull);
    expect(
      BuildInfoLines.versionAndBuild(const BuildInfo(buildNumber: 3)),
      isNull,
    );
  });

  test('AC-10: build mode and data source labels', () {
    expect(DeveloperInfoLabels.buildMode(BuildMode.dev), 'Dev');
    expect(DeveloperInfoLabels.buildMode(BuildMode.release), 'Release');
    expect(
      DeveloperInfoLabels.dataSource(const MovieDataSource.bundled()),
      'Bundled',
    );
    expect(
      DeveloperInfoLabels.dataSource(
        const MovieDataSource.backend('api.example.com'),
      ),
      'api.example.com',
    );
  });

  test('AC-11: About\'s version line is unchanged by the extraction', () {
    String firstLine(BuildInfo info) => BuildInfoLines.of(info).split('\n')[0];

    expect(
      firstLine(const BuildInfo(versionName: '0.0.1', buildNumber: 1)),
      'Version 0.0.1 (1)',
    );
    expect(firstLine(const BuildInfo(versionName: '0.0.1')), 'Version 0.0.1');
    expect(firstLine(const BuildInfo(buildNumber: 1)), 'Version unknown');
    expect(firstLine(BuildInfo.unknown), 'Version unknown');
  });
}
