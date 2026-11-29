import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/dependencies.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StartupApp());
}

class StartupApp extends StatefulWidget {
  const StartupApp({super.key});

  @override
  State<StartupApp> createState() => _StartupAppState();
}

class _StartupAppState extends State<StartupApp> {
  late Future<Dependencies> _dependencies;

  @override
  void initState() {
    super.initState();
    _dependencies = Dependencies.create();
  }

  void _retry() {
    setState(() {
      _dependencies = Dependencies.create();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Dependencies>(
      future: _dependencies,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return DriverTrackerApp(dependencies: snapshot.data!);
        }

        return MaterialApp(
          title: 'Driver Tracker',
          theme: ThemeData(colorSchemeSeed: Colors.indigo),
          home: Scaffold(
            appBar: AppBar(title: const Text('Driver Tracker')),
            body: Center(
              child: snapshot.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'App initialization failed.',
                            style: TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 12),
                          SelectableText('${snapshot.error}'),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _retry,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Preparing Driver Tracker...'),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
