import 'dart:convert';

/// One frame of MetricKit's call stack JSON.
Map<String, Object?> iosFrame(
  String name, {
  String uuid = 'A1B2',
  int offset = 4096,
}) => {
  'binaryName': name,
  'binaryUUID': uuid,
  'offsetIntoBinaryTextSegment': offset,
  'sampleCount': 1,
  'address': 7170766264,
};

/// A thread whose [frames] each hold the next one.
Map<String, Object?> iosThread(
  List<Map<String, Object?>> frames, {
  bool isCrashed = true,
}) => {
  'threadAttributed': isCrashed,
  'callStackRootFrames': frames.reversed.fold<List<Object?>>(
    const [],
    (subFrames, frame) => [
      {...frame, if (subFrames.isNotEmpty) 'subFrames': subFrames},
    ],
  ),
};

String iosCallStack(List<Object?> threads) =>
    jsonEncode({'callStacks': threads, 'callStackPerThread': true});
