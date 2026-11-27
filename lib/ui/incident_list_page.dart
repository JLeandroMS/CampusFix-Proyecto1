import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/domain.dart';
import '../services/catalog_service.dart';
import '../services/export_service.dart';
import '../state/incident_state.dart';
import 'common.dart';
import 'incident_form_page.dart';
import 'incident_detail_page.dart';

/// Listado en vivo; reportantes ven propios y técnicos únicamente asignados.
class IncidentListPage extends StatefulWidget {
  final UserProfile user;
  const IncidentListPage({required this.user, super.key});
  @override
  State<IncidentListPage> createState() => _IncidentListPageState();
}

class _IncidentListPageState extends State<IncidentListPage> {
  String? selected;
  bool creating = false;
  @override
  Widget build(BuildContext context) {
    if (creating) {
      return IncidentFormPage(
        user: widget.user,
        onDone: (id) => setState(() {
          creating = false;
          selected = id;
        }),
      );
    }
    if (selected != null) {
      return IncidentDetailPage(
        id: selected!,
        user: widget.user,
        onBack: () => setState(() => selected = null),
      );
    }
    final state = context.watch<IncidentState>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff332555), Color(0xff715baa)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: -8,
                  child: ExcludeSemantics(
                    child: Icon(
                      Icons.layers_outlined,
                      size: 100,
                      color: Colors.white.withValues(alpha: .085),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.account_balance_outlined,
                      color: Color(0xffd7c6fa),
                      size: 30,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Cuidemos nuestro campus',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(switch (widget.user.role) {
                      UserRole.tecnico =>
                        'Tus reportes, trabajos asignados y casos disponibles de prioridad baja o media.',
                      UserRole.administrador =>
                        'Seguimiento de las incidencias de todas las áreas.',
                      UserRole.reportante =>
                        'Consulta el avance de tus reportes.',
                    }, style: const TextStyle(color: Color(0xfff2ebff))),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xff453364),
                      ),
                      onPressed: () => setState(() => creating = true),
                      icon: const Icon(Icons.add),
                      label: const Text('Nueva incidencia'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Panel(
            child: Column(
              children: [
                TextFormField(
                  initialValue: state.search,
                  decoration: const InputDecoration(
                    labelText: 'Buscar por consecutivo o texto',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) {
                    state.search = v;
                    state.refreshFilters();
                  },
                ),
                const SizedBox(height: 16),
                if (MediaQuery.sizeOf(context).width < 600)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: const Icon(Icons.tune),
                    title: const Text('Filtrar reportes'),
                    subtitle:
                        [
                          state.category,
                          state.status,
                          state.priority,
                          state.technician,
                        ].any((v) => v.isNotEmpty)
                        ? const Text('Hay filtros activos')
                        : null,
                    children: [_filters(state)],
                  )
                else
                  _filters(state),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('${state.filtered.length} reportes'),
              OutlinedButton.icon(
                onPressed: state.loading
                    ? null
                    : () => ExportService.incidents(state.filtered),
                icon: const Icon(Icons.download_outlined),
                label: const Text('Exportar JSON'),
              ),
            ],
          ),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (state.error != null) Panel(child: Text(state.error!)),
          if (!state.loading && state.error == null && state.filtered.isEmpty)
            const Panel(
              child: Text(
                'No hay incidencias que coincidan. Cree un reporte o cambie los filtros.',
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1080
                  ? 3
                  : constraints.maxWidth >= 620
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final i in state.filtered)
                    SizedBox(
                      width: width,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => selected = i.id),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        i.code,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  i.title,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.place_outlined, size: 16),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(i.location)),
                                  ],
                                ),
                                const Divider(height: 24),
                                Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusBadge(i.status),
                                    Text(
                                      'Prioridad: ${priorityLabel(i.priority)}',
                                    ),
                                  ],
                                ),
                                Text(
                                  dateLabel(i.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _filters(IncidentState state) => StreamBuilder<List<Category>>(
    stream: context.read<CatalogService>().categories(),
    builder: (context, snapshot) {
      final categories = snapshot.data ?? <Category>[];
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _filter(
            'Categoría',
            state.category,
            {'': 'Todas', for (final c in categories) c.id: c.name},
            (v) {
              state.category = v;
              state.refreshFilters();
            },
          ),
          _filter(
            'Estado',
            state.status,
            {
              '': 'Todos',
              for (final s in IncidentStatus.values) s.name: s.displayLabel,
            },
            (v) {
              state.status = v;
              state.refreshFilters();
            },
          ),
          _filter(
            'Prioridad',
            state.priority,
            const {
              '': 'Todas',
              'baja': 'Baja',
              'media': 'Media',
              'alta': 'Alta',
              'critica': 'Crítica',
            },
            (v) {
              state.priority = v;
              state.refreshFilters();
            },
          ),
          if (widget.user.role == UserRole.administrador)
            StreamBuilder<List<UserProfile>>(
              stream: context.read<CatalogService>().users(),
              builder: (context, s) => _filter(
                'Responsable',
                state.technician,
                {
                  '': 'Todos',
                  for (final u in s.data ?? <UserProfile>[])
                    if (u.role == UserRole.tecnico || u.id == state.technician)
                      u.id: personLabel(u.name, u.id, fallback: u.email),
                },
                (v) {
                  state.technician = v;
                  state.refreshFilters();
                },
              ),
            ),
        ],
      );
    },
  );

  Widget _filter(
    String label,
    String value,
    Map<String, String> entries,
    ValueChanged<String> change,
  ) => SizedBox(
    width: MediaQuery.sizeOf(context).width < 600 ? double.infinity : 210,
    child: DropdownButtonFormField<String>(
      key: ValueKey('$label-$value-${entries.length}'),
      initialValue: entries.containsKey(value) ? value : '',
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: entries.entries
          .map(
            (e) => DropdownMenuItem(
              value: e.key,
              child: Text(e.value, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (v) => change(v ?? ''),
    ),
  );
}
