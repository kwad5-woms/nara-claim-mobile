import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';

final dateFmt = DateFormat('d MMM yyyy', 'id');
final dateTimeFmt = DateFormat('d MMM yyyy, HH:mm', 'id');
final stageTimeFmt = DateFormat('d MMM yyyy · HH:mm', 'id');

const _bold = FontWeight.w700;

/// White rounded card with the design's warm border.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(13),
    this.color,
    this.radius = 16,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

/// Card with a soft-yellow header bar (icon + title), used for form sections.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppColors.soft,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: _bold),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(13), child: child),
      ],
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leadingIcon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.text,
      disabledBackgroundColor: const Color(0xFFD7D7D7),
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: _bold),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        if (icon != null) ...[const SizedBox(width: 8), Icon(icon, size: 18)],
      ],
    ),
  );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.foreground,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? foreground;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      backgroundColor: AppColors.surface,
      foregroundColor: foreground ?? AppColors.text,
      minimumSize: const Size.fromHeight(48),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: _bold),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}

/// Square white back button from the app bar in the design.
class BackSquareButton extends StatelessWidget {
  const BackSquareButton({super.key, this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onPressed ?? () => Navigator.of(context).maybePop(),
      child: const Padding(
        padding: EdgeInsets.all(9),
        child: Icon(Icons.arrow_back, size: 19),
      ),
    ),
  );
}

/// App bar row: optional back button + title, as in "Buat Pengajuan Claim".
class TitleBar extends StatelessWidget {
  const TitleBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.trailing,
  });
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
    child: SizedBox(
      height: 42,
      child: Row(
        children: [
          if (showBack) ...[
            BackSquareButton(onPressed: onBack),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: _bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color = AppColors.accent});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontSize: 10,
      fontWeight: _bold,
      letterSpacing: 1.25,
      color: color,
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.overline,
  });
  final String title;
  final String subtitle;
  final String? overline;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (overline != null) ...[Overline(overline!), const SizedBox(height: 4)],
      Text(
        title,
        style: const TextStyle(fontSize: 26, fontWeight: _bold, height: 1.3),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      ),
    ],
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});
  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      required ? '$text *' : text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

/// Label + text input, used by the Informasi Pribadi and vehicle forms.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.required = false,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool required;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final String? Function(String value)? validator;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: required),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(hintText: hint, counterText: ''),
          validator: (v) {
            final value = (v ?? '').trim();
            if (value.isEmpty) return required ? '$label wajib diisi.' : null;
            return validator?.call(value);
          },
        ),
      ],
    ),
  );
}

class ErrorText extends StatelessWidget {
  const ErrorText(this.text, {super.key});
  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            text!,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
}

/// Read-only "input" box that opens a picker on tap (date, time, dropdown).
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.text,
    required this.onTap,
    this.icon,
    this.trailing,
    this.hasError = false,
  });
  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailing;
  final bool hasError;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(
        color: hasError ? AppColors.errorBorder : AppColors.border,
      ),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 43),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 7),
            ],
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
            if (trailing != null)
              Icon(trailing, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    ),
  );
}

/// Dropdown styled like the design's select inputs.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelOf,
    this.hint = 'Pilih',
    this.errorText,
  });
  final T? value;
  final List<T> items;
  final ValueChanged<T> onChanged;
  final String Function(T)? labelOf;
  final String hint;
  final String? errorText;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    key: ValueKey(value),
    initialValue: value,
    isExpanded: true,
    hint: Text(
      hint,
      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
    ),
    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
    borderRadius: BorderRadius.circular(10),
    dropdownColor: AppColors.surface,
    style: const TextStyle(fontSize: 13, color: AppColors.text),
    decoration: InputDecoration(errorText: errorText),
    items: [
      for (final item in items)
        DropdownMenuItem(
          value: item,
          child: Text(
            labelOf?.call(item) ?? '$item',
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: (v) {
      if (v != null) onChanged(v);
    },
  );
}

({Color bg, Color fg}) statusColors(ClaimStatus status) => switch (status) {
  ClaimStatus.inProgress => (bg: AppColors.soft, fg: AppColors.accent),
  ClaimStatus.revise => (
    bg: const Color(0xFFFDE7D9),
    fg: const Color(0xFFB4501E),
  ),
  ClaimStatus.close => (bg: AppColors.successSoft, fg: AppColors.success),
  ClaimStatus.rejected => (bg: const Color(0xFFF8E1DF), fg: AppColors.error),
};

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final ClaimStatus status;

  @override
  Widget build(BuildContext context) {
    final c = statusColors(status);
    return Pill(text: status.label, bg: c.bg, fg: c.fg);
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
  });
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: _bold, color: fg),
    ),
  );
}

/// Claim summary card used on Beranda and History.
class ClaimCard extends StatelessWidget {
  const ClaimCard({super.key, required this.claim, required this.onTap});
  final Claim claim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    claim.number,
                    style: const TextStyle(fontSize: 13, fontWeight: _bold),
                  ),
                ),
                StatusBadge(claim.status),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                const Icon(
                  Icons.directions_car_outlined,
                  size: 17,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${claim.vehicle.name}  ·  ${claim.vehicle.plate}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: Text(
                    dateFmt.format(claim.submittedAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const Text(
                  'Lihat Detail',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: _bold,
                    color: AppColors.accent,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: AppColors.accent,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Three-step progress indicator of the claim wizard. [current] is 0-based.
class ClaimStepper extends StatelessWidget {
  const ClaimStepper({super.key, required this.current});
  final int current;

  static const _titles = [
    'Laporan\nKejadian',
    'Informasi\nKerusakan',
    'Unggah\nDokumen',
  ];

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _titles.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(child: _step(i)),
        ],
      ],
    ),
  );

  Widget _step(int i) {
    final done = i < current;
    final active = i == current;
    final reached = done || active;
    return Column(
      children: [
        Container(
          height: 3,
          color: reached ? AppColors.primary : AppColors.stepLine,
        ),
        const SizedBox(height: 4),
        Container(
          width: 23,
          height: 23,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? AppColors.primary
                : (done ? AppColors.soft : AppColors.stepIdle),
          ),
          child: done
              ? const Icon(Icons.check, size: 14, color: AppColors.accent)
              : Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: _bold,
                    color: active ? AppColors.text : AppColors.textMuted,
                  ),
                ),
        ),
        const SizedBox(height: 4),
        Text(
          _titles[i],
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            height: 1.27,
            fontWeight: active ? _bold : FontWeight.w500,
            color: active ? AppColors.text : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Bottom action area with a white background and top border.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
    child: SafeArea(top: false, child: child),
  );
}

/// Success notice pinned to the top-right corner of the screen. Disappears
/// after a few seconds; tapping it runs [onTap] (e.g. open the claim detail).
void showTopNotice(
  OverlayState overlay, {
  required String title,
  required String message,
  VoidCallback? onTap,
}) {
  late final OverlayEntry entry;
  Timer? timer;
  void close() {
    timer?.cancel();
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      right: 12,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 250),
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, -12 * (1 - t)),
            child: child,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {
              close();
              onTap?.call();
            },
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.8,
              ),
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: _bold,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          message,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  timer = Timer(const Duration(seconds: 5), close);
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
