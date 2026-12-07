import 'package:material_ui/material_ui.dart';

/// Soft colour fade that is strongest at one screen edge and clear away from
/// it. No backdrop blur is used, which keeps scrolling cheap.
class EdgeBlur extends StatelessWidget {
  const EdgeBlur({super.key, this.fromTop = false});

  final bool fromTop;

  @override
  Widget build(BuildContext context) {
    final tint = Theme.of(context).scaffoldBackgroundColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: fromTop ? Alignment.topCenter : Alignment.bottomCenter,
          end: fromTop ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [
            tint.withValues(alpha: 1.0),
            tint.withValues(alpha: 0.88),
            tint.withValues(alpha: 0.5),
            tint.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.5, 0.8, 1.0],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Centers content and caps its width so lists look good on tablets.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.radius = 20});

  final String name;
  final double radius;

  static const _palettes = [
    [Color(0xFF2F7DB8), Color(0xFF6AB7F0)],
    [Color(0xFF6C4CC4), Color(0xFFA78BFA)],
    [Color(0xFF0E8F7E), Color(0xFF5FD3BF)],
    [Color(0xFFC2562E), Color(0xFFF2A07B)],
    [Color(0xFFB03A68), Color(0xFFF08DB1)],
  ];

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final colors = _palettes[name.hashCode.abs() % _palettes.length];
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.9,
        ),
      ),
    );
  }
}

/// "Cathedral of St Mary" -> "CSM"; a single word is kept as is.
String abbreviate(String name) {
  const skip = {'of', 'the', 'and', '&', 'in', 'for'};
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && !skip.contains(w.toLowerCase()))
      .toList();
  if (words.length < 2) return name.trim();
  return words.map((w) => w[0].toUpperCase()).join();
}

String compact(int n) =>
    n >= 1000 ? '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}k' : '$n';

/// Shows a bottom sheet asking for text; returns the entered text or null.
Future<String?> askForText(
  BuildContext context, {
  required String title,
  required String hint,
  required String action,
}) {
  final controller = TextEditingController();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            maxLines: 5,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: hint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () {
                final t = controller.text.trim();
                Navigator.pop(ctx, t.isEmpty ? null : t);
              },
              child: Text(action),
            ),
          ),
        ],
      ),
    ),
  );
}
