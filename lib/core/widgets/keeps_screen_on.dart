/// Mix into a game screen's state to keep the phone awake while it is open.
/// Does not own how that is done (see ScreenAwake).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/providers.dart';
import '../services/screen_awake.dart';

mixin KeepsScreenOn<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  late final ScreenAwake _awake = ref.read(screenAwakeProvider);

  @override
  void initState() {
    super.initState();
    _awake.set(on: true).ignore();
  }

  @override
  void dispose() {
    _awake.set(on: false).ignore();
    super.dispose();
  }
}
