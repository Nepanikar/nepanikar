import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/screens/home/my_records/rescue_package/rescue_package_screen.dart';
import 'package:nepanikar/services/db/bpd/bpd_rescue_item_model.dart';
import 'package:nepanikar/services/db/bpd/bpd_rescue_package_dao.dart';
import 'package:nepanikar/utils/registry.dart';

/// "Uložit do záchranného balíčku" toggle for one exercise, used on the Week 2
/// breathing and mindfulness technique pages. Reflects whether it is already
/// saved, so re-opening a technique does not offer to save it twice.
class RescueSaveButton extends StatefulWidget {
  const RescueSaveButton({super.key, required this.item, this.onToggled});

  final BpdRescueItem item;

  /// Called with the new state right after a toggle, before the confirmation
  /// is shown. A button inside a modal sheet uses it to close that sheet: a
  /// `SnackBar` belongs to the `Scaffold`, which the sheet covers, so the
  /// confirmation and its link would otherwise appear behind it, unseen.
  final ValueChanged<bool>? onToggled;

  @override
  State<RescueSaveButton> createState() => _RescueSaveButtonState();
}

class _RescueSaveButtonState extends State<RescueSaveButton> {
  bool? _isSaved;

  BpdRescuePackageDao get _dao => registry.get<BpdRescuePackageDao>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await _dao.contains(widget.item.id);
    if (mounted) setState(() => _isSaved = saved);
  }

  Future<void> _toggle() async {
    // Captured before the toggle: [onToggled] may close the sheet this button
    // sits in, and the snackbar is then shown from a context that is gone.
    // Both the messenger and the router outlive that route.
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = context.l10n;

    final saved = await _dao.toggle(widget.item);
    if (!mounted) return;
    setState(() => _isSaved = saved);
    widget.onToggled?.call(saved);

    messenger.showSnackBar(
      SnackBar(
        content: Text(saved ? l10n.dbt_rescue_save_toast : l10n.dbt_rescue_remove_toast),
        // Saying where it went is not the same as showing it — pilot users saved
        // exercises and then could not find the package. One tap settles it.
        action: saved
            ? SnackBarAction(
                label: l10n.dbt_rescue_open,
                onPressed: () => router.push(const RescuePackageRoute().location),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDarkMode ? Colors.white : primaryColor;
    final isSaved = _isSaved ?? false;

    return OutlinedButton(
      onPressed: _isSaved == null ? null : _toggle,
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: isSaved ? foreground.withValues(alpha: 0.1) : null,
        minimumSize: const Size(double.infinity, 48),
        side: BorderSide(color: foreground.withValues(alpha: 0.5), width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isSaved ? Icons.check : Icons.medical_services_outlined, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              isSaved ? context.l10n.dbt_rescue_saved : context.l10n.dbt_rescue_save,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
