import 'package:material_ui/material_ui.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.compact});

  static const lockupKey = Key('brand-lockup');
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, compact ? 3 : 7, 16, compact ? 5 : 10),
        child: Center(
          child: Row(
            key: lockupKey,
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/branding/emblem.png',
                width: compact ? 36 : 45,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 11),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/branding/wordmark.png',
                      width: compact ? 123 : 146,
                      filterQuality: FilterQuality.high,
                      semanticLabel: 'PADBooking',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Position Allocation & Digital Booking',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        height: 1.1,
                        fontSize: compact ? 8.5 : 9,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
