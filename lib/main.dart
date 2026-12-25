/// Entry point. Owns start-up and the default portrait lock.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/party_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Forehead Guess switches to landscape while a round is running.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .ignore();
  runApp(const ProviderScope(child: PartyApp()));
}
