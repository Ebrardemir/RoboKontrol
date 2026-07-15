import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({
    super.key,
    required this.direction,
    required this.connectionLabel,
    required this.commandText,
    required this.onJoystickStart,
    required this.onJoystickChanged,
    required this.onJoystickReleased,
    required this.onEmergencyStop,
    this.errorMessage,
    this.ackText,
  });

  final String direction;
  final String connectionLabel;
  final String commandText;
  final VoidCallback onJoystickStart;
  final ValueChanged<Offset> onJoystickChanged;
  final VoidCallback onJoystickReleased;
  final VoidCallback onEmergencyStop;
  final String? errorMessage;

  /// Backend'in `cmd_ack` ile bildirdigi, robota uygulanan komut metni (yoksa null).
  final String? ackText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: AppSpacing.brPanel,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.gamepad_rounded),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    context.l10n.controlTitle,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.12),
                borderRadius: AppSpacing.brMd,
              ),
              child: Text(
                context.l10n.controlDirection(direction),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: AppSpacing.brMd,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.controlConnection(connectionLabel),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxs),
                  Text(
                    commandText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (ackText != null) ...[
                    const SizedBox(height: AppSpacing.xxxs),
                    Text(
                      ackText!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.xxxs),
                    Text(
                      errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: Center(
                child: _JoystickPad(
                  onJoystickStart: onJoystickStart,
                  onJoystickChanged: onJoystickChanged,
                  onJoystickReleased: onJoystickReleased,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onEmergencyStop,
                icon: const Icon(Icons.stop_circle_rounded),
                label: Text(context.l10n.controlStop),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JoystickPad extends StatefulWidget {
  const _JoystickPad({
    required this.onJoystickStart,
    required this.onJoystickChanged,
    required this.onJoystickReleased,
  });

  final VoidCallback onJoystickStart;
  final ValueChanged<Offset> onJoystickChanged;
  final VoidCallback onJoystickReleased;

  @override
  State<_JoystickPad> createState() => _JoystickPadState();
}

class _JoystickPadState extends State<_JoystickPad> {
  Offset _offset = Offset.zero;
  double _maxRadius = 42;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.biggest.shortestSide * 0.92).clamp(130.0, 220.0);
        final outer = size;
        final inner = size * 0.76;
        final knob = size * 0.38;
        _maxRadius = (outer - knob) / 2;

        return GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: (_) {
            setState(() => _offset = Offset.zero);
            widget.onJoystickReleased();
          },
          onPanCancel: () {
            setState(() => _offset = Offset.zero);
            widget.onJoystickReleased();
          },
          child: SizedBox(
            width: outer,
            height: outer,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: outer,
                  height: outer,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                ),
                Container(
                  width: inner,
                  height: inner,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
                Transform.translate(
                  offset: _offset,
                  child: Container(
                    width: knob,
                    height: knob,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.heroGradient,
                      boxShadow: AppEffects.elevatedShadow(
                        AppColors.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Icon(Icons.control_camera_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onPanStart(DragStartDetails details) {
    widget.onJoystickStart();
    widget.onJoystickChanged(_normalizeOffset(_offset));
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final next = _offset + details.delta;
    final distance = next.distance;
    final limited = distance > _maxRadius ? (next / distance) * _maxRadius : next;

    setState(() => _offset = limited);
    widget.onJoystickChanged(_normalizeOffset(limited));
  }

  Offset _normalizeOffset(Offset value) {
    if (_maxRadius == 0) {
      return Offset.zero;
    }

    return Offset(
      (value.dx / _maxRadius).clamp(-1.0, 1.0),
      (value.dy / _maxRadius).clamp(-1.0, 1.0),
    );
  }
}
