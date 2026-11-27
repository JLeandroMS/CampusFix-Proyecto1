import 'domain.dart';

/// Reglas de negocio puras, compartidas por estado/UI y pruebas unitarias.
/// Firestore vuelve a validarlas: ocultar botones NO es autorización.
class IncidentPolicy {
  static List<IncidentStatus> allowed(Incident i, UserProfile u) {
    final s = i.status;
    final result = <IncidentStatus>[];
    final admin = u.role == UserRole.administrador;
    final staff = admin || u.role == UserRole.tecnico;
    final pending = [
      IncidentStatus.reportada,
      IncidentStatus.enRevision,
      IncidentStatus.reabierta,
    ].contains(s);
    final ordinary = ['baja', 'media'].contains(i.priority);
    final mine = i.technicianId == u.id;
    if (staff && pending && i.technicianId == null && (admin || ordinary)) {
      result.add(IncidentStatus.enAtencion);
      result.add(IncidentStatus.asignada);
    }
    if (staff && mine && s == IncidentStatus.asignada) {
      result.add(IncidentStatus.enAtencion);
    }
    if (staff && mine && s == IncidentStatus.enAtencion) {
      result.add(IncidentStatus.resuelta);
    }
    if ([IncidentStatus.asignada, IncidentStatus.enAtencion].contains(s) &&
        (admin || (staff && mine && ordinary))) {
      result.add(IncidentStatus.asignada);
    }
    if (admin && pending) result.add(IncidentStatus.rechazada);
    if (admin && s == IncidentStatus.resuelta) {
      result.add(IncidentStatus.cerrada);
    }
    if (admin &&
        [IncidentStatus.resuelta, IncidentStatus.cerrada].contains(s)) {
      result.add(IncidentStatus.reabierta);
    }
    if (i.creatorId == u.id &&
        [IncidentStatus.reportada, IncidentStatus.enRevision].contains(s)) {
      result.add(IncidentStatus.cancelada);
    }
    return result;
  }

  /// Toda transición deja motivo; resolución exige una solución significativa.
  static void validate(
    Incident i,
    UserProfile u,
    IncidentStatus target,
    String note,
  ) {
    if (!allowed(i, u).contains(target)) {
      throw StateError('Transición no autorizada.');
    }
    if (note.trim().length < 3 || note.trim().length > 2000) {
      throw ArgumentError(
        'Escriba un motivo o solución de 3 a 2000 caracteres.',
      );
    }
  }
}
