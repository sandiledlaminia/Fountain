import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'src/app_state.dart';
import 'src/backend/backend.dart';
import 'src/backend/firebase_backend.dart';
import 'src/demo_data.dart';
import 'src/root_gate.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final options = DefaultFirebaseOptions.currentPlatform;
  if (options.apiKey == 'REPLACE_ME') {
    runApp(const FountainApp(backend: null));
    return;
  }
  await Firebase.initializeApp(options: options);
  runApp(FountainApp(backend: FirebaseBackend()));
}

/// [backend] is null when Firebase has not been configured yet.
class FountainApp extends StatefulWidget {
  const FountainApp({super.key, required this.backend, this.demo = kDemoData});

  final Backend? backend;
  final bool demo;

  @override
  State<FountainApp> createState() => _FountainAppState();
}

class _FountainAppState extends State<FountainApp> {
  AppState? _state;

  @override
  void initState() {
    super.initState();
    final b = widget.backend;
    if (b != null) _state = AppState(b, demo: widget.demo);
  }

  @override
  void dispose() {
    _state?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    Widget build(String font) => MaterialApp(
      title: 'Fountain',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, fontFamily: font),
      darkTheme: buildTheme(Brightness.dark, fontFamily: font),
      builder: state == null
          ? null
          : (context, child) => AppScope(state: state, child: child!),
      home: state == null ? const SetupRequiredScreen() : const RootGate(),
    );
    if (state == null) return build(defaultFont);
    return ListenableBuilder(
      listenable: state,
      builder: (_, _) => build(state.fontFamily),
    );
  }
}
