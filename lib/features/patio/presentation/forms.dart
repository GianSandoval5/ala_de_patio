import 'package:material_ui/material_ui.dart';
import '../domain/visit.dart';
import 'design.dart';

class VisitForm extends StatefulWidget {
  const VisitForm({super.key, this.original});
  final Visit? original;
  @override
  State<VisitForm> createState() => _VisitFormState();
}

class _VisitFormState extends State<VisitForm> {
  late final name = TextEditingController(text: widget.original?.site);
  late String habitat = widget.original?.habitat ?? habitats.first;
  Visit? draft;
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final j = Scope.of(context);
    try {
      final original = widget.original ?? draft;
      final v = original == null
          ? j.draft(name.text, habitat)
          : original.copy(site: name.text, habitat: habitat);
      draft = v;
      if (await j.save(v) && mounted) Navigator.pop(context, v.id);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = Scope.of(context);
    final places = {for (final v in j.items) v.site: v.habitat};
    return Frame(
      widget.original == null ? 'Nueva salida' : 'Editar lugar',
      [
        const BannerBird(
          'PUNTO FIJO',
          '¿Dónde estás?',
          'Usa un alias, sin coordenadas.',
        ),
        gap,
        TextField(
          controller: name,
          enabled: !j.busy,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 48,
          decoration: InputDecoration(
            labelText: 'Lugar',
            hintText: 'Ej. Patio del sol',
            errorText: error,
          ),
          onChanged: (_) => setState(() => error = null),
        ),
        if (places.isNotEmpty) ...[
          const Text('Repetir un punto', style: hint),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in places.entries.take(5))
                ActionChip(
                  label: Text(entry.key),
                  onPressed: j.busy
                      ? null
                      : () => setState(() {
                          name.text = entry.key;
                          habitat = entry.value;
                          error = null;
                        }),
                ),
            ],
          ),
          gap,
        ],
        const Text('Ambiente', style: titleStyle),
        small,
        Wrap(
          spacing: 8,
          children: [
            for (final h in habitats)
              ChoiceChip(
                label: Text(h),
                selected: habitat == h,
                onSelected: j.busy ? null : (_) => setState(() => habitat = h),
              ),
          ],
        ),
        gap,
        const Text(
          'Usa el mismo lugar y ambiente en tus próximas salidas para poder compararlas.',
          style: hint,
        ),
      ],
      bottom: FilledButton(
        onPressed: j.busy ? null : submit,
        child: Text(
          widget.original == null ? 'Empezar salida' : 'Guardar lugar',
        ),
      ),
    );
  }
}

class EntryForm extends StatefulWidget {
  const EntryForm(this.visit, {this.index, this.species, super.key});
  final Visit visit;
  final int? index;
  final String? species;
  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  Sighting? get old =>
      widget.index == null ? null : widget.visit.records[widget.index!];
  late final name = TextEditingController(text: old?.species ?? widget.species);
  late final count = TextEditingController(text: (old?.count ?? 1).toString());
  late final note = TextEditingController(text: old?.note);
  String? error;
  @override
  void dispose() {
    name.dispose();
    count.dispose();
    note.dispose();
    super.dispose();
  }

  int get n => int.tryParse(count.text) ?? 0;
  void step(int delta) => setState(() {
    count.text = (n + delta).clamp(1, 999).toString();
    error = null;
  });
  Future<void> submit() async {
    final j = Scope.of(context);
    try {
      final draft = widget.visit.record(
        Sighting(name.text, n, note.text),
        index: widget.index,
      );
      if (await j.save(draft) && mounted) Navigator.pop(context);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = Scope.of(context).busy;
    final options = {
      ...widget.visit.peaks.map((v) => v.species),
      ...suggestions,
    }.take(8);
    return Frame(
      old == null ? 'Avistamiento' : 'Corregir registro',
      [
        const Text('¿Qué ave viste?', style: heading),
        gap,
        TextField(
          controller: name,
          enabled: !busy,
          decoration: const InputDecoration(labelText: 'Especie o alias'),
          maxLength: 48,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() => error = null),
        ),
        Wrap(
          spacing: 7,
          children: [
            for (final s in options)
              ChoiceChip(
                label: Text(s),
                selected: keyOf(name.text) == keyOf(s),
                onSelected: busy
                    ? null
                    : (_) => setState(() {
                        name.text = s;
                        error = null;
                      }),
              ),
          ],
        ),
        gap,
        const Text('Aves juntas', style: titleStyle),
        small,
        const Text(
          'Cuenta solo las que ves al mismo tiempo. Si antes viste dos y ahora ves tres, escribe tres.',
          style: hint,
        ),
        gap,
        Panel(
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: 'Restar un ave',
                onPressed: busy || n <= 1 ? null : () => step(-1),
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  enabled: !busy,
                  controller: count,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: heading,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad',
                    counterText: '',
                  ),
                  onTap: () => count.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: count.text.length,
                  ),
                  onChanged: (_) => setState(() => error = null),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Sumar un ave',
                onPressed: busy || n >= 999 ? null : () => step(1),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        gap,
        TextField(
          controller: note,
          enabled: !busy,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
          maxLength: 140,
          decoration: const InputDecoration(labelText: 'Nota opcional'),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(error!, style: const TextStyle(color: brick)),
            ),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(
              old == null ? 'Guardar avistamiento' : 'Guardar corrección',
            ),
          ),
        ],
      ),
    );
  }
}
