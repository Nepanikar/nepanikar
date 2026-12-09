import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/helpers/color_helpers.dart';

class HealthCard extends StatelessWidget {
  const HealthCard({super.key, required this.content, this.onTap});

  final Widget content;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: NepanikarColors.cardShadow(context),
      ),
      child: Material(
        color: longTileColorBasedOnDarkMode(context),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: content,
          ),
        ),
      ),
    );
  }
}
