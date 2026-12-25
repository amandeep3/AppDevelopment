/// Owns the mapping from route names to screens.
/// Does not own navigation decisions; screens make those.
library;

import 'package:material_ui/material_ui.dart';

import '../features/charades/charades_setup_screen.dart';
import '../features/forehead/forehead_setup_screen.dart';
import '../features/home/home_screen.dart';
import '../features/imposter/imposter_setup_screen.dart';
import '../features/roster/roster_screen.dart';

abstract final class Routes {
  static const String home = '/';
  static const String roster = '/roster';
  static const String charades = '/charades';
  static const String forehead = '/forehead';
  static const String imposter = '/imposter';

  static final Map<String, WidgetBuilder> table = {
    home: (_) => const HomeScreen(),
    roster: (_) => const RosterScreen(),
    charades: (_) => const CharadesSetupScreen(),
    forehead: (_) => const ForeheadSetupScreen(),
    imposter: (_) => const ImposterSetupScreen(),
  };
}
