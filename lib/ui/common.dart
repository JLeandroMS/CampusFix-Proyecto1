import 'package:flutter/material.dart';

import '../models/domain.dart';

String? requiredText(String? value, int min, int max) {
  final text = value?.trim() ?? '';
  return text.length < min || text.length > max
      ? 'Ingrese de $min a $max caracteres.'
      : null;
}

String? validatePersonName(String? value) {
  final lengthError = requiredText(value, 3, 80);
  if (lengthError != null) return lengthError;
  final valid = RegExp(r"^[\p{L}][\p{L}\p{M} .’'-]*$", unicode: true);
  return valid.hasMatch(value!.trim())
      ? null
      : 'Escriba su nombre sin números ni símbolos especiales.';
}

String personLabel(
  String name,
  String id, {
  String fallback = 'Nombre pendiente',
}) => name.trim() != id && validatePersonName(name) == null
    ? name.trim()
    : fallback;

String dateLabel(dynamic timestamp) {
  final DateTime? date = timestamp is DateTime
      ? timestamp
      : timestamp?.toDate() as DateTime?;
  if (date == null) return 'Sincronizando…';
  final d = date.toLocal();
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

void message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class StatusBadge extends StatelessWidget {
  final IncidentStatus status;
  const StatusBadge(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (status) {
      IncidentStatus.resuelta || IncidentStatus.cerrada => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.check_circle_outline,
      ),
      IncidentStatus.rechazada || IncidentStatus.cancelada => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.block,
      ),
      IncidentStatus.asignada || IncidentStatus.enAtencion => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        Icons.build_outlined,
      ),
      _ => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
        Icons.schedule,
      ),
    };
    return Chip(
      side: BorderSide.none,
      backgroundColor: background,
      avatar: Icon(icon, size: 16, color: foreground),
      label: Text(
        status.displayLabel,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Panel adaptable reutilizado en dashboard, formularios y detalle.
class Panel extends StatelessWidget {
  final Widget child;
  const Panel({required this.child, super.key});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: Padding(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 24),
      child: child,
    ),
  );
}
