import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/mock/session_persistence.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [
        sessionPersistenceProvider.overrideWithValue(
          PreferencesSessionPersistence(),
        ),
      ],
      child: const AquaPasarApp(),
    ),
  );
}
