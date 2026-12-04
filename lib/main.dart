import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/local_database.dart';
import 'features/authentication/data/local_auth_repository.dart';
import 'features/events/presentation/event_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.instance.database;
  final user = await LocalAuthRepository().restoreSession();
  runApp(ProviderScope(
    overrides: [currentUserProvider.overrideWith((ref) => user)],
    child: const DegashApp(),
  ));
}
