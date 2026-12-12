import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/supabase.dart';
import 'features/auth/demo_access.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  await AppLanguage.instance.load();
  await initSupabase();
  // Showcase site only: `?demo=<role>` signs in with a demo account. Other builds skip this.
  await DemoAccess.signInFromAddress();
  runApp(const BaytarApp());
}
