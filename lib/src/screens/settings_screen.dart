import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ContentWidth(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Font', style: text.titleMedium),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: state.fontFamily,
              onChanged: (v) {
                if (v != null) state.setFont(v);
              },
              child: Column(
                children: [
                  for (final font in appFonts)
                    RadioListTile<String>(
                      key: ValueKey('font-$font'),
                      value: font,
                      contentPadding: EdgeInsets.zero,
                      title: Text(font, style: TextStyle(fontFamily: font)),
                      subtitle: Text(
                        'The quick brown fox jumps over the lazy dog',
                        style: TextStyle(fontFamily: font),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
