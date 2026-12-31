import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';

import 'silent_wav_check.dart';

const _sound = JumpScareNotification.iosSound;

// iOS silently falls back to the default sound when the file isn't in the
// Runner bundle, so these are the only guard against hearing it again.
bool _bundles(String pbxproj, String file) =>
    pbxproj.contains('/* $file */ = {isa = PBXFileReference;') &&
    pbxproj.contains('/* $file in Resources */,');

Uint8List _wav(List<int> samples) {
  final data = ByteData(44 + samples.length * 2);
  void tag(int at, String id) {
    for (final (i, code) in id.codeUnits.indexed) {
      data.setUint8(at + i, code);
    }
  }

  tag(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, 8000, Endian.little)
    ..setUint32(28, 16000, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  tag(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (final (i, sample) in samples.indexed) {
    data.setInt16(44 + i * 2, sample, Endian.little);
  }
  return data.buffer.asUint8List();
}

void main() {
  test('AC-1b: the bundled sound is short, PCM and all silent', () {
    final check = SilentWavCheck(File('ios/Runner/$_sound').readAsBytesSync());

    expect(check.isWave, isTrue);
    expect(check.isPcm, isTrue);
    expect(check.hasSamples, isTrue);
    expect(check.isAllZero, isTrue);
    expect(check.duration, lessThan(const Duration(seconds: 30)));
    expect(check.isPlayableSilence, isTrue);
  });

  test('AC-1c: the sound is in the Runner bundle resources', () {
    final pbxproj = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();

    expect(_bundles(pbxproj, _sound), isTrue);
  });

  test('E-1: one non-zero sample fails the silence check', () {
    expect(SilentWavCheck(_wav([0, 0, 0])).isPlayableSilence, isTrue);
    final noisy = SilentWavCheck(_wav([0, 1, 0]));

    expect(noisy.isAllZero, isFalse);
    expect(noisy.isPlayableSilence, isFalse);
  });

  test('E-1: an empty or non-WAV file fails the silence check', () {
    expect(SilentWavCheck(_wav([])).isPlayableSilence, isFalse);
    expect(
      SilentWavCheck(Uint8List.fromList('not a wave file'.codeUnits)).isWave,
      isFalse,
    );
  });

  test('E-2: a project without the Resources entry fails the check', () {
    const reference =
        '/* $_sound */ = {isa = PBXFileReference; path = $_sound; };';

    expect(_bundles('$reference\n/* $_sound in Resources */,', _sound), isTrue);
    expect(_bundles(reference, _sound), isFalse);
    expect(_bundles('/* $_sound in Resources */,', _sound), isFalse);
  });
}
