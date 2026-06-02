// lib/features/barber_services/presentation/widgets/add_service_sheet.dart

import 'package:barberpro/core/config/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ready-made service templates (suggested price in UZS + duration in minutes).
/// Tapping one fills the form so the barber can tweak the price before saving.
class _ServiceTemplate {
  final String nameKey;
  final int price;
  final int duration;
  const _ServiceTemplate(this.nameKey, this.price, this.duration);
}

const List<_ServiceTemplate> _kTemplates = [
  _ServiceTemplate('svcTpl_haircut', 30000, 30),
  _ServiceTemplate('svcTpl_beard', 20000, 20),
  _ServiceTemplate('svcTpl_haircutBeard', 45000, 50),
  _ServiceTemplate('svcTpl_styling', 25000, 20),
  _ServiceTemplate('svcTpl_kids', 25000, 25),
  _ServiceTemplate('svcTpl_machine', 20000, 15),
  _ServiceTemplate('svcTpl_shave', 25000, 25),
  _ServiceTemplate('svcTpl_coloring', 50000, 40),
];

/// Opens a keyboard-aware bottom sheet for adding a service.
/// [onAdd] is called with the entered name / price / duration on save.
Future<void> showAddServiceSheet(
  BuildContext context, {
  required void Function(String name, int price, int durationMinutes) onAdd,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddServiceSheet(onAdd: onAdd),
  );
}

class _AddServiceSheet extends StatefulWidget {
  final void Function(String name, int price, int durationMinutes) onAdd;
  const _AddServiceSheet({required this.onAdd});

  @override
  State<_AddServiceSheet> createState() => _AddServiceSheetState();
}

class _AddServiceSheetState extends State<_AddServiceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  void _applyTemplate(_ServiceTemplate t) {
    setState(() {
      _nameCtrl.text = t.nameKey.tr();
      _priceCtrl.text = t.price.toString();
      _durationCtrl.text = t.duration.toString();
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.onAdd(
      _nameCtrl.text.trim(),
      int.tryParse(_priceCtrl.text.trim()) ?? 0,
      int.tryParse(_durationCtrl.text.trim()) ?? 30,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: 0.8),
        );

    return Padding(
      // Lifts the sheet above the keyboard — this is the correct place for
      // viewInsets padding (unlike a centred Dialog, which left a black gap).
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  "barberSetup_addService".tr(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),

                // Quick templates
                Text(
                  "barberSetup_quickTemplates".tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _kTemplates.map((t) {
                    return ActionChip(
                      avatar: Icon(Icons.add_rounded, size: 16, color: primary),
                      label: Text(t.nameKey.tr()),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                      backgroundColor:
                          isDark ? AppColors.darkCard : AppColors.lightCard,
                      side: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        width: 0.6,
                      ),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      onPressed: () => _applyTemplate(t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Service name — auto-capitalise the first letter.
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: "barberSetup_serviceName".tr(),
                    prefixIcon: const Icon(Icons.cut_rounded),
                    border: border(isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    enabledBorder:
                        border(isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    focusedBorder: border(primary),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "addService_nameHint".tr() : null,
                ),
                const SizedBox(height: 14),

                // Price
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText:
                        "barberSetup_price".tr(namedArgs: {'sum': 'common_sum'.tr()}),
                    prefixIcon: const Icon(Icons.payments_outlined),
                    border: border(isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    enabledBorder:
                        border(isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    focusedBorder: border(primary),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? "addService_priceHint".tr() : null,
                ),
                const SizedBox(height: 14),

                // Duration
                TextFormField(
                  controller: _durationCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: "barberSetup_duration".tr(),
                    prefixIcon: const Icon(Icons.timer_outlined),
                    suffixText: 'common_minutes'.tr(),
                    border: border(isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    enabledBorder:
                        border(isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    focusedBorder: border(primary),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? "addService_durationHint".tr()
                      : null,
                  onFieldSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text("common_save".tr()),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text("common_cancel".tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
