import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/app/scaredy_cat_app_factory.dart';
import 'package:scaredy_cat/app/startup_inputs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  runApp(ScaredyCatAppFactory.create(StartupInputs.fromPlatform()));
}
