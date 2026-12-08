part of 'main.dart';

class SavedOutfit {
  SavedOutfit(this.garments);
  final Map<GarmentKind, Garment> garments;
}

class ClosetHomeScreen extends StatefulWidget {
  const ClosetHomeScreen({super.key});
  @override
  State<ClosetHomeScreen> createState() => _ClosetHomeScreenState();
}

class _ClosetHomeScreenState extends State<ClosetHomeScreen> {
  late final Map<GarmentKind, List<Garment>> wardrobe = {
    for (final entry in seedWardrobe.entries)
      entry.key: List<Garment>.of(entry.value),
  };
  final outfits = <SavedOutfit>[];
  final deletedGarmentIds = <String>{};
  final store = ClosetStore();
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  String _id(Garment garment) =>
      garment.storageId ??
      garment.localPath ??
      [garment.kind.name, garment.name].join(':');

  Future<void> _restore() async {
    late final ClosetSnapshot snapshot;
    try {
      snapshot = await store.load();
    } catch (_) {
      return;
    }
    deletedGarmentIds.addAll(snapshot.deletedGarments);
    for (final items in wardrobe.values) {
      items.removeWhere((garment) => deletedGarmentIds.contains(_id(garment)));
      for (var index = 0; index < items.length; index++) {
        final garment = items[index];
        final id = _id(garment);
        final renamed = snapshot.renamedGarments[id];
        if (renamed != null) {
          items[index] = garment.copyWith(name: renamed, storageId: id);
        }
      }
    }
    for (final record in snapshot.garments) {
      final path = record['path'];
      final category = record['category'];
      if (path == null || category == null) continue;
      final file = File(path);
      if (!await file.exists()) continue;
      final kind = GarmentKind.values
          .where((value) => value.name == category)
          .firstOrNull;
      if (kind == null) continue;
      wardrobe[kind]!.add(
        Garment(
          record['name'] ?? '',
          kind,
          Colors.transparent,
          imageBytes: await file.readAsBytes(),
          localPath: path,
        ),
      );
    }
    final byId = {
      for (final items in wardrobe.values)
        for (final garment in items) _id(garment): garment,
    };
    for (final record in snapshot.outfits) {
      final restored = <GarmentKind, Garment>{};
      for (final kind in GarmentKind.values) {
        final garment = byId[record[kind.name]];
        if (garment != null) restored[kind] = garment;
      }
      if (restored.length == GarmentKind.values.length) {
        outfits.add(SavedOutfit(restored));
      }
    }
    if (mounted) setState(() {});
  }

  void _persist() {
    unawaited(
      store.save(
        garments: [
          for (final garment in wardrobe.values.expand((items) => items))
            if (garment.localPath != null)
              {
                'name': garment.name,
                'category': garment.kind.name,
                'path': garment.localPath!,
              },
        ],
        outfits: [
          for (final outfit in outfits)
            {
              for (final entry in outfit.garments.entries)
                entry.key.name: _id(entry.value),
            },
        ],
        deletedGarments: deletedGarmentIds.toList()..sort(),
        renamedGarments: {
          for (final garment in wardrobe.values.expand((items) => items))
            if (garment.localPath == null && garment.storageId != null)
              garment.storageId!: garment.name,
        },
      ),
    );
  }

  List<Garment> get allGarments => [
    for (final kind in GarmentKind.values)
      ...wardrobe[kind]!.where((garment) => garment.name != 'Sin accesorio'),
  ];

  void addGarment(Garment garment) {
    setState(() => wardrobe[garment.kind]!.add(garment));
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prenda recortada y añadida al clóset')),
    );
  }

  Future<void> updateGarment(
    Garment original, {
    required String name,
    Uint8List? imageBytes,
  }) async {
    final stableId = _id(original);
    final updated = original.copyWith(
      name: name.trim(),
      imageBytes: imageBytes,
      storageId: original.localPath == null ? stableId : original.storageId,
    );
    final items = wardrobe[original.kind]!;
    final index = items.indexWhere((item) => _id(item) == stableId);
    if (index < 0) return;
    setState(() {
      items[index] = updated;
      for (final outfit in outfits) {
        for (final entry in outfit.garments.entries.toList()) {
          if (_id(entry.value) == stableId) {
            outfit.garments[entry.key] = updated;
          }
        }
      }
    });
    final path = updated.localPath;
    if (path != null && imageBytes != null) {
      await File(path).writeAsBytes(imageBytes, flush: true);
    }
    _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Prenda actualizada')));
  }

  Future<void> deleteGarment(Garment garment) async {
    final items = wardrobe[garment.kind]!;
    if (items.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conserva al menos una opción en cada categoría.'),
        ),
      );
      return;
    }
    final removedOutfits = outfits
        .where(
          (outfit) =>
              outfit.garments.values.any((item) => _id(item) == _id(garment)),
        )
        .length;
    setState(() {
      items.removeWhere((item) => _id(item) == _id(garment));
      outfits.removeWhere(
        (outfit) =>
            outfit.garments.values.any((item) => _id(item) == _id(garment)),
      );
      deletedGarmentIds.add(_id(garment));
    });
    _persist();
    final path = garment.localPath;
    if (path != null) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // The manifest no longer references the image, so a failed cleanup is safe.
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          removedOutfits == 0
              ? 'Prenda borrada del clóset'
              : 'Prenda y $removedOutfits outfit${removedOutfits == 1 ? '' : 's'} borrados',
        ),
      ),
    );
  }

  void deleteOutfit(SavedOutfit outfit) {
    setState(() => outfits.remove(outfit));
    _persist();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Outfit borrado')));
  }

  Future<void> createOutfit() async {
    final result = await Navigator.push<Map<GarmentKind, Garment>>(
      context,
      MaterialPageRoute(
        builder: (_) => OutfitBuilderScreen(wardrobe: wardrobe),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => outfits.insert(0, SavedOutfit(result)));
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Outfit guardado en tu galería')),
    );
  }

  Future<bool> editOutfit(SavedOutfit outfit) async {
    final result = await Navigator.push<Map<GarmentKind, Garment>>(
      context,
      MaterialPageRoute(
        builder: (_) => OutfitBuilderScreen(
          wardrobe: wardrobe,
          initialSelection: outfit.garments,
        ),
      ),
    );
    if (result == null || !mounted) return false;
    setState(() {
      outfit.garments
        ..clear()
        ..addAll(result);
    });
    _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cambios guardados en el outfit')),
    );
    return true;
  }

  Future<void> openOutfit(SavedOutfit outfit) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => OutfitDetailScreen(
          outfit: outfit,
          onEdit: () => editOutfit(outfit),
          onDelete: () => deleteOutfit(outfit),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void showOutfits() => Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => OutfitGalleryScreen(outfits: outfits, onOpen: openOutfit),
    ),
  );

  void openAddGarment() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: const Color(0xFFFCFBF9),
    builder: (_) => AddGarmentSheet(onSaved: addGarment),
  );

  void openEditGarment(Garment garment) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: const Color(0xFFFCFBF9),
    builder: (_) => EditGarmentSheet(
      garment: garment,
      usedByOutfits: outfits
          .where(
            (outfit) =>
                outfit.garments.values.any((item) => _id(item) == _id(garment)),
          )
          .length,
      onSaved: (name, bytes) =>
          updateGarment(garment, name: name, imageBytes: bytes),
      onDelete: () => deleteGarment(garment),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    key: scaffoldKey,
    endDrawer: YeyDrawer(
      onCreateOutfit: createOutfit,
      onOutfits: showOutfits,
      onAddGarment: openAddGarment,
    ),
    body: SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ClosetHeader(
              onMenu: () => scaffoldKey.currentState?.openEndDrawer(),
            ),
          ),
          const SliverToBoxAdapter(
            child: SectionTitle(
              title: 'Mi clóset',
              detail: 'todas tus prendas',
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 34),
            sliver: SliverGrid.builder(
              itemCount: allGarments.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: .78,
              ),
              itemBuilder: (_, index) {
                final garment = allGarments[index];
                return ClosetTile(
                  garment,
                  onTap: () => openEditGarment(garment),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: SectionTitle(
              title: 'Mis outfits',
              detail: 'looks guardados',
            ),
          ),
          SliverToBoxAdapter(
            child: outfits.isEmpty
                ? EmptyOutfits(onCreate: createOutfit)
                : SizedBox(
                    height: 270,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: outfits.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, index) => SavedOutfitTile(
                        outfit: outfits[index],
                        number: outfits.length - index,
                        onTap: () => openOutfit(outfits[index]),
                      ),
                    ),
                  ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    ),
  );
}

class ClosetHeader extends StatelessWidget {
  const ClosetHeader({super.key, required this.onMenu});
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 12, 30),
    child: Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(
                'assets/branding/yey_logo.png',
                width: 44,
                height: 44,
                fit: BoxFit.contain,
                semanticLabel: 'Yey',
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Tu clóset.',
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: TextStyle(fontSize: 30, height: 1, letterSpacing: -.8),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Abrir menú',
          onPressed: onMenu,
          icon: const Icon(Icons.menu_rounded, size: 28),
        ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.detail});
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            detail,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF6F6B63),
              fontSize: 11,
            ),
          ),
        ),
      ],
    ),
  );
}

class ClosetTile extends StatelessWidget {
  const ClosetTile(this.garment, {super.key, required this.onTap});
  final Garment garment;
  final VoidCallback onTap;
  static const labels = {
    GarmentKind.top: 'TOP',
    GarmentKind.bottom: 'BOTTOM',
    GarmentKind.shoe: 'ZAPATOS',
    GarmentKind.accessory: 'ACCESORIO',
  };

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF7F6F3),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              labels[garment.kind]!,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF6F6B63),
                fontSize: 9,
                letterSpacing: 1.8,
              ),
            ),
            Expanded(child: GarmentArt(garment: garment)),
            if (garment.name.isNotEmpty)
              Text(
                garment.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'LibreFranklin',
                  fontSize: 12,
                  height: 1.2,
                  letterSpacing: .15,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class EmptyOutfits extends StatelessWidget {
  const EmptyOutfits({super.key, required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
    child: InkWell(
      onTap: onCreate,
      child: Container(
        height: 150,
        color: const Color(0xFFF4F3F0),
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            const Icon(Icons.man_rounded, size: 42),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Crea tu primer outfit',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Desliza prendas, combina y guarda.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    ),
  );
}

class SavedOutfitTile extends StatelessWidget {
  const SavedOutfitTile({
    super.key,
    required this.outfit,
    required this.number,
    required this.onTap,
  });
  final SavedOutfit outfit;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 176,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: OutfitStage(garments: outfit.garments)),
          const SizedBox(height: 6),
          Text(
            'OUTFIT 0$number',
            style: const TextStyle(
              fontFamily: 'LibreFranklin',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.25,
            ),
          ),
        ],
      ),
    ),
  );
}

class EditGarmentSheet extends StatefulWidget {
  const EditGarmentSheet({
    super.key,
    required this.garment,
    required this.usedByOutfits,
    required this.onSaved,
    required this.onDelete,
  });

  final Garment garment;
  final int usedByOutfits;
  final Future<void> Function(String name, Uint8List? imageBytes) onSaved;
  final Future<void> Function() onDelete;

  @override
  State<EditGarmentSheet> createState() => _EditGarmentSheetState();
}

class _EditGarmentSheetState extends State<EditGarmentSheet> {
  late final TextEditingController nameController = TextEditingController(
    text: widget.garment.name,
  );
  late Uint8List? imageBytes = widget.garment.imageBytes;
  bool rotating = false;
  bool saving = false;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> rotate(bool clockwise) async {
    final bytes = imageBytes;
    if (bytes == null || rotating || saving) return;
    setState(() => rotating = true);
    final rotated = await rotatePngQuarterTurn(bytes, clockwise: clockwise);
    if (!mounted) return;
    setState(() {
      imageBytes = rotated;
      rotating = false;
    });
  }

  Future<void> save() async {
    if (saving || rotating) return;
    setState(() => saving = true);
    await widget.onSaved(nameController.text, imageBytes);
    if (mounted) Navigator.pop(context);
  }

  Future<void> delete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Borrar esta prenda?'),
        content: Text(
          widget.usedByOutfits == 0
              ? 'Se eliminará de tu clóset.'
              : 'También se borrarán ${widget.usedByOutfits} outfit${widget.usedByOutfits == 1 ? '' : 's'} que usan esta prenda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('BORRAR'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    await widget.onDelete();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edita tu prenda',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 18),
          Container(
            height: 220,
            width: double.infinity,
            color: const Color(0xFFF2F1EE),
            padding: const EdgeInsets.all(18),
            child: imageBytes == null
                ? GarmentArt(garment: widget.garment)
                : Image.memory(
                    imageBytes!,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
          ),
          if (imageBytes != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Girar a la izquierda',
                  onPressed: rotating ? null : () => rotate(false),
                  icon: const Icon(Icons.rotate_left_rounded),
                ),
                const SizedBox(width: 20),
                Text(
                  rotating ? 'GIRANDO…' : 'ORIENTACIÓN',
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontSize: 10),
                ),
                const SizedBox(width: 20),
                IconButton(
                  tooltip: 'Girar a la derecha',
                  onPressed: rotating ? null : () => rotate(true),
                  icon: const Icon(Icons.rotate_right_rounded),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            enabled: !saving,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              fontFamily: 'LibreFranklin',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              letterSpacing: .1,
            ),
            decoration: const InputDecoration(
              labelText: 'Nombre (opcional)',
              hintText: 'Puedes dejarlo vacío',
              labelStyle: TextStyle(
                fontFamily: 'LibreFranklin',
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
              hintStyle: TextStyle(
                fontFamily: 'LibreFranklin',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: saving || rotating ? null : save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: const RoundedRectangleBorder(),
            ),
            child: Text(saving ? 'GUARDANDO…' : 'GUARDAR CAMBIOS'),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: saving ? null : delete,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('BORRAR PRENDA'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF171614),
                textStyle: const TextStyle(
                  fontFamily: 'LibreFranklin',
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class OutfitDetailScreen extends StatefulWidget {
  const OutfitDetailScreen({
    super.key,
    required this.outfit,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedOutfit outfit;
  final Future<bool> Function() onEdit;
  final VoidCallback onDelete;

  @override
  State<OutfitDetailScreen> createState() => _OutfitDetailScreenState();
}

class _OutfitDetailScreenState extends State<OutfitDetailScreen> {
  Future<void> delete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Borrar este outfit?'),
        content: const Text('Se eliminará de tu galería de outfits.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('BORRAR'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;
    widget.onDelete();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Volver',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: 4),
                Text(
                  'Tu outfit',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          Expanded(child: OutfitStage(garments: widget.outfit.garments)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
            child: Column(
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    if (await widget.onEdit() && mounted) setState(() {});
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('EDITAR OUTFIT'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const RoundedRectangleBorder(),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: delete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('BORRAR OUTFIT'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF171614),
                    textStyle: const TextStyle(
                      fontFamily: 'LibreFranklin',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class OutfitBuilderScreen extends StatefulWidget {
  const OutfitBuilderScreen({
    super.key,
    required this.wardrobe,
    this.initialSelection,
  });
  final Map<GarmentKind, List<Garment>> wardrobe;
  final Map<GarmentKind, Garment>? initialSelection;
  @override
  State<OutfitBuilderScreen> createState() => _OutfitBuilderScreenState();
}

class _OutfitBuilderScreenState extends State<OutfitBuilderScreen> {
  final selected = {for (final kind in GarmentKind.values) kind: 0};

  bool get isEditing => widget.initialSelection != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSelection;
    if (initial == null) return;
    for (final kind in GarmentKind.values) {
      final index = widget.wardrobe[kind]!.indexOf(initial[kind]!);
      if (index >= 0) selected[kind] = index;
    }
  }

  Map<GarmentKind, Garment> get selection => {
    for (final kind in GarmentKind.values)
      kind: widget.wardrobe[kind]![selected[kind]!],
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Volver al clóset',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Edita tu outfit' : 'Crea tu outfit',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        'Desliza cada prenda hacia los lados',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF6F6B63),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              color: const Color(0xFFF4F3F0),
              child: Column(
                children: [
                  _lane(GarmentKind.top, 'TOP', 28),
                  _lane(GarmentKind.bottom, 'BOTTOM', 36),
                  _lane(GarmentKind.shoe, 'ZAPATOS', 16),
                  _lane(GarmentKind.accessory, 'ACCESORIO', 20),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(context, selection),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(isEditing ? 'GUARDAR CAMBIOS' : 'GUARDAR OUTFIT'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: const RoundedRectangleBorder(),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _lane(GarmentKind kind, String label, int flex) => Expanded(
    flex: flex,
    child: GarmentSwipeLane(
      label: label,
      items: widget.wardrobe[kind]!,
      initialPage: selected[kind]!,
      onChanged: (index) => setState(() => selected[kind] = index),
    ),
  );
}

class GarmentSwipeLane extends StatelessWidget {
  const GarmentSwipeLane({
    super.key,
    required this.label,
    required this.items,
    required this.initialPage,
    required this.onChanged,
  });
  final String label;
  final List<Garment> items;
  final int initialPage;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: 10,
        top: 6,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: const Color(0xFF6F6B63),
            fontSize: 8,
            letterSpacing: 1.7,
          ),
        ),
      ),
      PageView.builder(
        controller: PageController(
          viewportFraction: .72,
          initialPage: initialPage,
        ),
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        onPageChanged: onChanged,
        itemBuilder: (_, index) => Semantics(
          label: '${items[index].name}. Desliza para cambiar.',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 0),
            child: GarmentArt(garment: items[index]),
          ),
        ),
      ),
      Positioned(
        right: 10,
        bottom: 2,
        child: Text(
          '${items.length} opciones',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF6F6B63),
            fontSize: 9,
          ),
        ),
      ),
    ],
  );
}
