import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app_factory.dart';
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/device/scaredy_cat_binding.dart';

Future<void> main() async {
  final binding = ScaredyCatBinding();
  await initializeDateFormatting();
  runApp(ScaredyCatAppFactory.create(StartupInputs.fromPlatform(binding)));
}
