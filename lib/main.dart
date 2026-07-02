import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/local/app_database.dart';
import 'data/repositories/drift_todo_repository.dart';
import 'domain/repositories/todo_repository.dart';
import 'presentation/pages/todo_page.dart';
import 'presentation/providers/todo_provider.dart';

import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   runApp(
//     MultiProvider(
//       providers: [
//         Provider<AppDatabase>(
//           create: (_) => AppDatabase(),
//           dispose: (_, database) {
//             database.close();
//           },
//         ),
//         Provider<TodoRepository>(
//           create: (context) {
//             return DriftTodoRepository(
//               context.read<AppDatabase>(),
//             );
//           },
//         ),
//         ChangeNotifierProvider(
//           create: (context) {
//             return TodoProvider(
//               context.read<TodoRepository>(),
//             );
//           },
//         ),
//       ],
//       child: const TodoApp(),
//     ),
//   );
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isDesktop = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  if (isDesktop) {
    await windowManager.ensureInitialized();

    const windowOptions = WindowOptions(
      size: Size(1000, 720),
      minimumSize: Size(380, 600),
      center: true,
      title: 'Todo Drift',
    );

    await windowManager.waitUntilReadyToShow(
      windowOptions,
          () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>(
          create: (_) => AppDatabase(),
          dispose: (_, database) {
            database.close();
          },
        ),
        Provider<TodoRepository>(
          create: (context) {
            return DriftTodoRepository(
              context.read<AppDatabase>(),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            return TodoProvider(
              context.read<TodoRepository>(),
            );
          },
        ),
      ],
      child: const TodoApp(),
    ),
  );
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo Drift',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}
