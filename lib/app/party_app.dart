/// The root widget. Owns the app title, theme and route table wiring.
/// Does not own any state.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'constants.dart';
import 'routes.dart';
import 'theme.dart';

class PartyApp extends StatelessWidget {
  const PartyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: Routes.home,
      routes: Routes.table,
      // Light status bar icons, including on screens with no app bar.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: child!,
      ),
    );
  }
}
