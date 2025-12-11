import 'package:flutter/material.dart';
import 'package:mylogger/mylogger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MyAppLogger().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyLogger Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoggerDemoPage(),
    );
  }
}

class LoggerDemoPage extends StatelessWidget {
  const LoggerDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('MyLogger Example'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Tap buttons below and check your console for log output:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),

            // Basic logging
            ElevatedButton.icon(
              onPressed: () {
                final log = MyLogger("Example");
                log.d("This is a debug message");
                log.i("This is an info message");
                log.w("This is a warning message");
                log.e("This is an error message");
              },
              icon: const Icon(Icons.bug_report),
              label: const Text('Basic Logging'),
            ),
            const SizedBox(height: 12),

            // Chained logger with + operator
            ElevatedButton.icon(
              onPressed: () {
                final log = MyLogger("Module") + "SubModule" + "Feature";
                log.i("Message from chained logger");
                // Output: [INFO] Module - SubModule - Feature - Message from chained logger
              },
              icon: const Icon(Icons.link),
              label: const Text('Chained Logger (+ operator)'),
            ),
            const SizedBox(height: 12),

            // Error with stacktrace
            ElevatedButton.icon(
              onPressed: () {
                final log = MyLogger("ErrorDemo");
                try {
                  throw Exception("Something went wrong!");
                } catch (e, stackTrace) {
                  log.e(
                    "Caught an exception",
                    error: e,
                    stackTrace: stackTrace,
                  );
                }
              },
              icon: const Icon(Icons.error_outline),
              label: const Text('Error with StackTrace'),
            ),
            const SizedBox(height: 12),

            // Pretty print JSON
            ElevatedButton.icon(
              onPressed: () {
                final data = {
                  "user": "John Doe",
                  "email": "john@example.com",
                  "roles": ["admin", "editor"],
                  "metadata": {"lastLogin": "2025-12-11", "verified": true},
                };
                final prettyJson = prettyPrintJson(data);
                MyLogger("JSON").i("Pretty JSON output:\n$prettyJson");
              },
              icon: const Icon(Icons.data_object),
              label: const Text('Pretty Print JSON'),
            ),
            const SizedBox(height: 12),

            // Using createCustomLogger helper
            ElevatedButton.icon(
              onPressed: () {
                final log = createCustomLogger("CustomLogger");
                log.d("Created via helper function");
              },
              icon: const Icon(Icons.build),
              label: const Text('createCustomLogger Helper'),
            ),

            const Spacer(),
            const Text(
              '💡 Tip: Logs are only visible in debug mode (kReleaseMode = false)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
