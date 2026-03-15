import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: 'assets/env/env.dev');
  } catch (_) {
    // Keep app booting in case .env is not available yet.
  }

  runApp(const ProviderScope(child: ChatApp()));
}
