import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/generated/assets.gen.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/app/theme/fonts.dart';
import 'package:nepanikar/widgets/material_wrapper.dart';

class NepanikarDatePicker extends StatelessWidget {
  // const NepanikarDatePicker({super.key, this.initialDate, required this.onPick});
  const NepanikarDatePicker({
    super.key,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    required this.onPick,
  });

  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime> onPick;

  Future<DateTime?> _showDatePicker(BuildContext context) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(now.year + 5),
      builder: (Theme.of(context).brightness == Brightness.dark)
          ? (BuildContext context, Widget? child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(
                    context,
                  ).colorScheme.copyWith(primary: NepanikarColors.primaryColorShade(context, 0.8)),
                ),
                child: child!,
              );
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final dateToDisplay = initialDate ?? DateTime.now();
    return MaterialWrapper(
      color: NepanikarColors.primaryColorShade(context, 0.65),
      onTap: () async {
        final pickedDate = await _showDatePicker(context);
        if (pickedDate != null) {
          onPick.call(pickedDate);
        }
      },
      child: Semantics(
        button: true,
        child: SizedBox(
          height: kMinInteractiveDimension,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    DateFormat.yMd(locale.languageCode).format(dateToDisplay),
                    style: NepanikarFonts.bodyRoman.copyWith(color: NepanikarColors.dark),
                  ),
                  const Spacer(),
                  ExcludeSemantics(child: Assets.icons.calendar.svg()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
