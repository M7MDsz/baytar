import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/session.dart';
import '../l10n/l10n.dart';
import 'features.dart';
import 'router.dart';
import 'theme.dart';

class BaytarApp extends StatefulWidget {
  const BaytarApp({super.key});

  @override
  State<BaytarApp> createState() => _BaytarAppState();
}

class _BaytarAppState extends State<BaytarApp> {
  @override
  void initState() {
    super.initState();
    final session = Session.instance;
    session.onSignedIn.addAll(features.map((f) => f.onSignedIn).nonNulls);
    appRouter = buildRouter(features);
    session.start();
  }

  @override
  Widget build(BuildContext context) => AppLanguageScope(
        builder: (context, locale) => MaterialApp.router(
          onGenerateTitle: (_) => l10n.common.appName,
          debugShowCheckedModeBanner: false,
          // Arabic first: the app is right-to-left unless the user chose English (left-to-right).
          locale: locale,
          supportedLocales: AppLanguage.supported,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildTheme(),
          routerConfig: appRouter,
        ),
      );
}
