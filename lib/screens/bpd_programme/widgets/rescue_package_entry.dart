import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/screens/home/my_records/rescue_package/rescue_package_screen.dart';

/// Named way into the rescue package from the programme's own screens.
///
/// Pilot users reported saving exercises and then not finding them: the only
/// general way in was an unlabelled app-bar icon inside a week, two taps away
/// from a list titled like the screen it was opened from. This card carries the
/// package's own name, so it can be recognised from the programme's home.
class RescuePackageEntryCard extends StatelessWidget {
  const RescuePackageEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    final foreground = isDarkMode ? Colors.white : primaryColor;

    return InkWell(
      onTap: () => const RescuePackageRoute().push<void>(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.white.withValues(alpha: 0.07) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: foreground.withValues(alpha: 0.25), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.medical_services_outlined, size: 24, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.dbt_rescue_package,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : NepanikarColors.dark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.dbt_rescue_intro,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: isDarkMode
                          ? Colors.white70
                          : NepanikarColors.dark.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 22, color: foreground),
          ],
        ),
      ),
    );
  }
}
