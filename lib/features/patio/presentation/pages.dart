import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../domain/visit.dart';
import 'design.dart';
import 'forms.dart';

String speciesCount(int n) => n == 1 ? '1 especie' : '$n especies';
String readings(int n) => n == 1 ? '1 registro' : '$n registros';
String timeOf(Visit v) {
  final d = v.started.toLocal();
  return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int filter = 0;
  Future<void> create() async {
    final id = await showPage<String>(context, const VisitForm());
    if (id != null && mounted) {
      setState(() => filter = 0);
      await showPage<void>(context, VisitPage(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = Scope.of(context);
    final rows = j.items
        .where((v) => filter == 0 || v.closed == (filter == 2))
        .toList();
    final names = {
      for (final v in j.items)
        for (final p in v.peaks) keyOf(p.species),
    };
    final open = j.items.where((e) => !e.closed).length;
    return Frame(
      'Ala de Patio',
      [
        BannerBird(
          'MI LIBRETA',
          speciesCount(names.length),
          '${j.items.length} salidas  ·  $open en curso',
        ),
        const SizedBox(height: 24),
        const Text('Mis salidas', style: heading),
        small,
        Wrap(
          spacing: 7,
          children: [
            for (final (index, word) in [
              'Todas',
              'En curso',
              'Cerradas',
            ].indexed)
              ChoiceChip(
                label: Text(word),
                showCheckmark: false,
                selected: filter == index,
                onSelected: (_) => setState(() => filter = index),
                selectedColor: pine,
                labelStyle: TextStyle(
                  color: filter == index ? Colors.white : ink,
                ),
                shape: const StadiumBorder(),
              ),
          ],
        ),
        small,
        if (!j.busy && j.error == null && rows.isEmpty)
          Panel(
            Text(
              j.items.isEmpty
                  ? 'Tu libreta está vacía. Crea tu primera salida.'
                  : 'No hay salidas en este filtro.',
              style: hint,
            ),
          ),
        for (final v in rows) ...[
          Panel(
            onTap: j.busy
                ? null
                : () => showPage<void>(context, VisitPage(v.id)),
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: v.closed ? cream : leaf,
                  foregroundColor: pine,
                  child: Icon(habitatIcon(v.habitat)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.closed
                            ? 'CERRADA  ·  ${v.date}  ·  ${timeOf(v)}'
                            : 'EN CURSO  ·  ${v.date}  ·  ${timeOf(v)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: v.closed ? muted : brick,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(v.site, style: titleStyle),
                      Text(
                        '${v.habitat}  ·  ${speciesCount(v.peaks.length)}',
                        style: hint,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: muted),
              ],
            ),
          ),
          small,
        ],
      ],
      actions: [
        IconButton(
          onPressed: j.busy ? null : j.load,
          tooltip: 'Actualizar libreta',
          icon: const Icon(Icons.refresh),
        ),
      ],
      home: true,
      bottom: FilledButton.icon(
        onPressed: j.busy ? null : create,
        label: const Text('Nueva salida'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class VisitPage extends StatelessWidget {
  const VisitPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final j = Scope.of(context);
    final v = j.find(id);
    if (v == null) {
      return const Frame('Mi libreta', [Text('Salida eliminada.')]);
    }
    final peers = j.peers(v);
    final records = v.records.indexed.toList().reversed;
    void add([String? name]) =>
        showPage<void>(context, EntryForm(v, species: name));
    Future<void> toggle() async {
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      if (!v.closed &&
          !await ask(
            context,
            '¿Cerrar esta salida? Podrás reabrirla desde el resumen.',
            'Cerrar',
          )) {
        return;
      }
      if (context.mounted) await j.save(v.copy(closed: !v.closed));
    }

    Future<void> remove(int? i) async {
      final all = i == null;
      if (!await ask(
        context,
        all
            ? '¿Eliminar esta salida y todos sus registros?'
            : '¿Quitar este avistamiento de ${v.records[i].species}?',
        'Eliminar',
      )) {
        return;
      }
      if (!context.mounted) return;
      if (all) {
        if (await j.delete(id) && context.mounted) Navigator.pop(context);
      } else {
        await j.save(v.removeAt(i));
      }
    }

    Future<void> share() async {
      String message;
      try {
        await Clipboard.setData(ClipboardData(text: v.report));
        message = 'Resumen copiado';
      } catch (_) {
        message = 'No se pudo copiar. Revisa los permisos.';
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 92),
          ),
        );
      }
    }

    return Frame(
      v.closed ? 'Resumen' : 'Observación',
      [
        BannerBird(
          v.closed ? 'CERRADA' : 'EN CURSO',
          v.site,
          '${v.habitat} · ${v.date} · ${timeOf(v)}',
        ),
        gap,
        Text(
          '${speciesCount(v.peaks.length)}  ·  ${readings(v.records.length)}',
          style: titleStyle,
        ),
        small,
        const Text('Máximo simultáneo por especie', style: hint),
        small,
        Peaks(v, add: v.closed || j.busy ? null : add),
        if (v.closed) ...[
          gap,
          if (peers.isNotEmpty)
            FilledButton.tonalIcon(
              onPressed: j.busy
                  ? null
                  : () => showPage<void>(context, ComparePage(v, peers)),
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Comparar salidas'),
            )
          else
            const Text(
              'Cierra otra salida en el mismo lugar y ambiente para comparar.',
              style: hint,
            ),
          TextButton.icon(
            onPressed: share,
            icon: const Icon(Icons.copy),
            label: const Text('Copiar resumen'),
          ),
        ],
        if (v.records.isNotEmpty) ...[
          gap,
          const Text('Avistamientos', style: heading),
          small,
          for (final (i, entry) in records) ...[
            Panel(
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.species}  × ${entry.count}',
                          style: titleStyle,
                        ),
                        Text(
                          '#${i + 1}${entry.note.isEmpty ? '' : '  ·  ${entry.note}'}',
                          style: hint,
                        ),
                      ],
                    ),
                  ),
                  if (!v.closed) ...[
                    IconButton(
                      onPressed: j.busy
                          ? null
                          : () =>
                                showPage<void>(context, EntryForm(v, index: i)),
                      tooltip: 'Corregir registro ${i + 1}',
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      onPressed: j.busy ? null : () => remove(i),
                      tooltip: 'Quitar registro ${i + 1}',
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: brick,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            small,
          ],
        ],
        TextButton.icon(
          onPressed: j.busy ? null : () => remove(null),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Eliminar salida'),
          style: TextButton.styleFrom(foregroundColor: brick),
        ),
      ],
      actions: [
        if (!v.closed)
          IconButton(
            onPressed: j.busy
                ? null
                : () => showPage<String>(context, VisitForm(original: v)),
            tooltip: 'Editar lugar',
            icon: const Icon(Icons.tune),
          ),
      ],
      bottom: v.closed
          ? FilledButton.icon(
              onPressed: j.busy ? null : toggle,
              icon: const Icon(Icons.lock_open),
              label: const Text('Reabrir salida'),
            )
          : Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                TextButton(
                  onPressed: j.busy ? null : toggle,
                  child: const Text('Cerrar salida'),
                ),
                FilledButton.icon(
                  onPressed: j.busy ? null : add,
                  icon: const Icon(Icons.add),
                  label: const Text('Avistamiento'),
                ),
              ],
            ),
    );
  }
}

class ComparePage extends StatefulWidget {
  const ComparePage(this.current, this.peers, {super.key});
  final Visit current;
  final List<Visit> peers;
  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    final v = widget.current;
    final peer = widget.peers[selected];
    final rows = compare(v, peer);
    return Frame('Comparar salidas', [
      Text(v.site, style: heading),
      small,
      Text('A  ·  ${v.date}  ·  ${timeOf(v)}  ·  ${v.habitat}', style: hint),
      gap,
      const Text('Elige la salida B', style: titleStyle),
      small,
      Wrap(
        spacing: 7,
        children: [
          for (final (i, o) in widget.peers.indexed)
            ChoiceChip(
              label: Text('${o.date}  ·  ${timeOf(o)}'),
              selected: i == selected,
              onSelected: (_) => setState(() => selected = i),
            ),
        ],
      ),
      gap,
      Panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Máximos por especie', style: titleStyle),
            gap,
            const Row(
              children: [
                Expanded(child: Text('Especie', style: hint)),
                Cell('A'),
                Cell('B'),
              ],
            ),
            for (final r in rows) ...[
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      r.species,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Cell(r.before?.toString() ?? '—'),
                  Cell(r.after?.toString() ?? '—'),
                ],
              ),
            ],
            if (rows.isEmpty) const Text('Ninguna salida tiene registros.'),
          ],
        ),
      ),
      gap,
      Text(
        '${rows.where((e) => e.before != null && e.after != null).length} en común  ·  ${rows.where((e) => e.after == null).length} solo en A  ·  ${rows.where((e) => e.before == null).length} solo en B',
        style: titleStyle,
      ),
      small,
      const Text(
        'Una raya indica que no registraste esa especie. No significa que estuviera ausente. Los máximos no miden cambios de población.',
        style: hint,
      ),
    ]);
  }
}

class Cell extends StatelessWidget {
  const Cell(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 58,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: titleStyle,
      semanticsLabel: text == '—' ? 'Sin registro' : null,
    ),
  );
}
