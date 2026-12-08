import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'services/remove_bg_service.dart';
import 'closet_store.dart';

part 'closet_home.dart';
part 'closet_drawer.dart';

void main() => runApp(const YeyApp());

class YeyApp extends StatelessWidget {
  const YeyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Yey',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFFCFBF9),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF171614),
        onPrimary: Colors.white,
        secondary: Color(0xFFA54834),
        surface: Color(0xFFFCFBF9),
        onSurface: Color(0xFF171614),
        outline: Color(0xFFD5D2CC),
      ),
      fontFamily: 'Merriweather',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 36, height: 1, letterSpacing: -1),
        headlineSmall: TextStyle(
          fontSize: 25,
          height: 1.05,
          letterSpacing: -.3,
        ),
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(
          fontFamily: 'LibreFranklin',
          fontSize: 16,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'LibreFranklin',
          fontSize: 14,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontFamily: 'LibreFranklin',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      ),
    ),
    home: const ClosetHomeScreen(),
  );
}

enum GarmentKind { top, bottom, shoe, accessory }

class Garment {
  const Garment(
    this.name,
    this.kind,
    this.color, {
    this.detail,
    this.imageBytes,
    this.localPath,
    this.storageId,
  });
  final String name;
  final GarmentKind kind;
  final Color color;
  final Color? detail;
  final Uint8List? imageBytes;
  final String? localPath;
  final String? storageId;

  Garment copyWith({String? name, Uint8List? imageBytes, String? storageId}) =>
      Garment(
        name ?? this.name,
        kind,
        color,
        detail: detail,
        imageBytes: imageBytes ?? this.imageBytes,
        localPath: localPath,
        storageId: storageId ?? this.storageId,
      );
}

Future<Uint8List> rotatePngQuarterTurn(
  Uint8List bytes, {
  required bool clockwise,
}) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final source = frame.image;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  if (clockwise) {
    canvas
      ..translate(source.height.toDouble(), 0)
      ..rotate(math.pi / 2);
  } else {
    canvas
      ..translate(0, source.width.toDouble())
      ..rotate(-math.pi / 2);
  }
  canvas.drawImage(source, Offset.zero, Paint());
  final picture = recorder.endRecording();
  final rotated = await picture.toImage(source.height, source.width);
  final data = await rotated.toByteData(format: ui.ImageByteFormat.png);

  source.dispose();
  rotated.dispose();
  picture.dispose();
  codec.dispose();
  if (data == null) throw StateError('No se pudo girar la imagen.');
  return data.buffer.asUint8List();
}

const seedWardrobe = <GarmentKind, List<Garment>>{
  GarmentKind.top: [
    Garment('Lino marfil', GarmentKind.top, Color(0xFFE7E0D1)),
    Garment('Camiseta negra', GarmentKind.top, Color(0xFF262626)),
    Garment('Seda terracota', GarmentKind.top, Color(0xFFA94F3B)),
    Garment(
      'Rayas azules',
      GarmentKind.top,
      Color(0xFFF1EEE5),
      detail: Color(0xFF617A8C),
    ),
    Garment('Top salvia', GarmentKind.top, Color(0xFF7C8971)),
  ],
  GarmentKind.bottom: [
    Garment('Denim recto', GarmentKind.bottom, Color(0xFF65798A)),
    Garment('Pantalón crema', GarmentKind.bottom, Color(0xFFD9CFBA)),
    Garment('Falda tinta', GarmentKind.bottom, Color(0xFF313034)),
    Garment('Lino cacao', GarmentKind.bottom, Color(0xFF806858)),
  ],
  GarmentKind.shoe: [
    Garment('Mocasín negro', GarmentKind.shoe, Color(0xFF292725)),
    Garment('Tenis hueso', GarmentKind.shoe, Color(0xFFE6E0D4)),
    Garment('Bailarina roja', GarmentKind.shoe, Color(0xFF9F4237)),
    Garment('Sandalia cuero', GarmentKind.shoe, Color(0xFF9A7151)),
  ],
  GarmentKind.accessory: [
    Garment('Bolso vino', GarmentKind.accessory, Color(0xFF743D43)),
    Garment('Bolso negro', GarmentKind.accessory, Color(0xFF282726)),
    Garment('Pañuelo oliva', GarmentKind.accessory, Color(0xFF747458)),
    Garment('Sin accesorio', GarmentKind.accessory, Color(0x00FFFFFF)),
  ],
};

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});
  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  late final Map<GarmentKind, List<Garment>> wardrobe = {
    for (final entry in seedWardrobe.entries)
      entry.key: List<Garment>.of(entry.value),
  };
  final selected = {for (final kind in GarmentKind.values) kind: 0};
  bool favorite = false;
  Garment current(GarmentKind kind) => wardrobe[kind]![selected[kind]!];

  void randomize() => setState(() {
    final random = math.Random();
    for (final kind in GarmentKind.values) {
      selected[kind] = random.nextInt(wardrobe[kind]!.length);
    }
    favorite = false;
  });

  void save() {
    setState(() => favorite = !favorite);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            favorite
                ? 'Look guardado en favoritos'
                : 'Look eliminado de favoritos',
          ),
        ),
      );
  }

  void addGarment(Garment garment) {
    setState(() {
      wardrobe[garment.kind]!.add(garment);
      selected[garment.kind] = wardrobe[garment.kind]!.length - 1;
      favorite = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prenda recortada y añadida al clóset')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Header(
              onAdd: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                backgroundColor: const Color(0xFFFCFBF9),
                builder: (_) => AddGarmentSheet(onSaved: addGarment),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: OutfitStage(
              garments: {
                for (final kind in GarmentKind.values) kind: current(kind),
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Actions(
              favorite: favorite,
              onFavorite: save,
              onRandom: randomize,
            ),
          ),
          for (final kind in GarmentKind.values)
            SliverToBoxAdapter(
              child: GarmentRail(
                kind: kind,
                items: wardrobe[kind]!,
                selected: selected[kind]!,
                onSelected: (index) => setState(() {
                  selected[kind] = index;
                  favorite = false;
                }),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    ),
  );
}

class Header extends StatelessWidget {
  const Header({super.key, required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YEY',
                style: TextStyle(
                  fontFamily: 'LibreFranklin',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 4,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Tu look, a tu manera.',
                style: TextStyle(fontSize: 28, height: 1, letterSpacing: -.7),
              ),
            ],
          ),
        ),
        IconButton.filled(
          tooltip: 'Añadir prenda',
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
        ),
      ],
    ),
  );
}

class OutfitStage extends StatelessWidget {
  const OutfitStage({super.key, required this.garments});
  final Map<GarmentKind, Garment> garments;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: AspectRatio(
      aspectRatio: .92,
      child: DecoratedBox(
        decoration: const BoxDecoration(color: Color(0xFFF4F3F0)),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            return Stack(
              children: [
                Positioned(
                  left: w * .01,
                  top: h * .05,
                  width: w * .59,
                  height: h * .42,
                  child: GarmentArt(garment: garments[GarmentKind.top]!),
                ),
                Positioned(
                  left: w * .09,
                  top: h * .39,
                  width: w * .57,
                  height: h * .53,
                  child: GarmentArt(garment: garments[GarmentKind.bottom]!),
                ),
                Positioned(
                  left: w * .06,
                  bottom: h * .02,
                  width: w * .5,
                  height: h * .2,
                  child: GarmentArt(garment: garments[GarmentKind.shoe]!),
                ),
                Positioned(
                  right: w * .03,
                  top: h * .28,
                  width: w * .31,
                  height: h * .3,
                  child: GarmentArt(garment: garments[GarmentKind.accessory]!),
                ),
                Positioned(
                  right: w * .04,
                  bottom: h * .04,
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'EDICIÓN PERSONAL',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontFamily: 'LibreFranklin',
                        fontSize: 8,
                        letterSpacing: 1.8,
                        color: const Color(0xFF6F6B63),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class Actions extends StatelessWidget {
  const Actions({
    super.key,
    required this.favorite,
    required this.onFavorite,
    required this.onRandom,
  });
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onRandom;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
    child: Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onFavorite,
            icon: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 19,
            ),
            label: Text(favorite ? 'GUARDADO' : 'GUARDAR LOOK'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: const RoundedRectangleBorder(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          tooltip: 'Crear combinación aleatoria',
          onPressed: onRandom,
          icon: const Icon(Icons.shuffle_rounded),
          style: IconButton.styleFrom(
            minimumSize: const Size(50, 50),
            shape: const RoundedRectangleBorder(),
          ),
        ),
      ],
    ),
  );
}

class GarmentRail extends StatelessWidget {
  const GarmentRail({
    super.key,
    required this.kind,
    required this.items,
    required this.selected,
    required this.onSelected,
  });
  final GarmentKind kind;
  final List<Garment> items;
  final int selected;
  final ValueChanged<int> onSelected;
  static const labels = {
    GarmentKind.top: ('Tops', 'desliza para explorar'),
    GarmentKind.bottom: ('Bottoms', 'pantalones y faldas'),
    GarmentKind.shoe: ('Zapatos', 'el último detalle'),
    GarmentKind.accessory: ('Accesorios', 'menos también es más'),
  };
  @override
  Widget build(BuildContext context) {
    final label = labels[kind]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  label.$1,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label.$2,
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
          ),
          const SizedBox(height: 11),
          SizedBox(
            height: 138,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final active = index == selected;
                return Semantics(
                  selected: active,
                  button: true,
                  label:
                      '${items[index].name}${active ? ', seleccionada' : ''}',
                  child: InkWell(
                    onTap: () => onSelected(index),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      width: 108,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFFECEAE6)
                            : const Color(0xFFF7F6F3),
                        border: Border(
                          bottom: BorderSide(
                            color: active
                                ? const Color(0xFF171614)
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: GarmentArt(garment: items[index]),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(7, 0, 7, 8),
                            child: Text(
                              items[index].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class GarmentArt extends StatelessWidget {
  const GarmentArt({super.key, required this.garment});
  final Garment garment;
  @override
  Widget build(BuildContext context) {
    if (garment.imageBytes case final bytes?) {
      return Image.memory(
        bytes,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
      );
    }
    return garment.color.a == 0
        ? const Center(
            child: Text(
              '—',
              style: TextStyle(fontSize: 24, color: Color(0xFF8C877D)),
            ),
          )
        : CustomPaint(
            painter: GarmentPainter(garment),
            child: const SizedBox.expand(),
          );
  }
}

class GarmentPainter extends CustomPainter {
  GarmentPainter(this.garment);
  final Garment garment;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final fill = Paint()..color = garment.color;
    final seam = Paint()
      ..color = Color.lerp(garment.color, Colors.black, .18)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    final detail = Paint()
      ..color = garment.detail ?? Colors.transparent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4;
    switch (garment.kind) {
      case GarmentKind.top:
        final p = Path()
          ..moveTo(31, 20)
          ..quadraticBezierTo(40, 13, 44, 16)
          ..quadraticBezierTo(50, 23, 56, 16)
          ..quadraticBezierTo(61, 13, 70, 20)
          ..lineTo(91, 38)
          ..lineTo(76, 53)
          ..lineTo(69, 46)
          ..lineTo(72, 89)
          ..lineTo(28, 89)
          ..lineTo(31, 46)
          ..lineTo(23, 53)
          ..lineTo(9, 38)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, seam);
        canvas.drawArc(
          const Rect.fromLTWH(42, 14, 16, 14),
          0,
          math.pi,
          false,
          seam,
        );
        if (garment.detail != null) {
          for (double y = 31; y < 84; y += 10) {
            canvas.drawLine(Offset(29, y), Offset(71, y), detail);
          }
        }
      case GarmentKind.bottom:
        final p = Path()
          ..moveTo(27, 8)
          ..lineTo(73, 8)
          ..lineTo(79, 90)
          ..lineTo(56, 90)
          ..lineTo(50, 40)
          ..lineTo(44, 90)
          ..lineTo(21, 90)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, seam);
        canvas.drawLine(const Offset(27, 17), const Offset(73, 17), seam);
        canvas.drawLine(const Offset(50, 18), const Offset(50, 40), seam);
      case GarmentKind.shoe:
        final p = Path()
          ..moveTo(10, 55)
          ..quadraticBezierTo(25, 50, 36, 30)
          ..quadraticBezierTo(42, 25, 53, 40)
          ..quadraticBezierTo(69, 56, 90, 60)
          ..quadraticBezierTo(96, 68, 89, 76)
          ..lineTo(19, 76)
          ..quadraticBezierTo(7, 72, 10, 55)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, seam);
        canvas.drawLine(const Offset(15, 68), const Offset(90, 68), seam);
      case GarmentKind.accessory:
        final p = Path()
          ..moveTo(18, 39)
          ..quadraticBezierTo(20, 30, 29, 30)
          ..lineTo(72, 30)
          ..quadraticBezierTo(80, 30, 82, 39)
          ..lineTo(88, 86)
          ..lineTo(12, 86)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(p, seam);
        canvas.drawArc(
          const Rect.fromLTWH(34, 11, 32, 45),
          math.pi,
          math.pi,
          false,
          seam..strokeWidth = 3,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GarmentPainter oldDelegate) =>
      oldDelegate.garment != garment;
}

class AddGarmentSheet extends StatefulWidget {
  const AddGarmentSheet({super.key, required this.onSaved});

  final ValueChanged<Garment> onSaved;

  @override
  State<AddGarmentSheet> createState() => _AddGarmentSheetState();
}

class _AddGarmentSheetState extends State<AddGarmentSheet> {
  final ImagePicker _picker = ImagePicker();
  final RemoveBgService _removeBg = RemoveBgService();
  final GarmentImageStore _store = GarmentImageStore();
  final TextEditingController _nameController = TextEditingController();

  bool processing = false;
  bool saving = false;
  bool rotating = false;
  GarmentKind category = GarmentKind.top;
  Uint8List? result;
  String? error;

  @override
  void dispose() {
    _removeBg.close();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final photo = await _picker.pickImage(
      source: source,
      maxWidth: 3000,
      imageQuality: 92,
    );
    if (photo == null || !mounted) return;

    setState(() {
      processing = true;
      result = null;
      error = null;
    });

    try {
      final cutout = await _removeBg.removeBackground(photo);
      if (!mounted) return;
      setState(() => result = cutout);
    } on RemoveBgException catch (exception) {
      if (!mounted) return;
      setState(() => error = exception.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'No pudimos recortar la prenda. Inténtalo de nuevo.';
      });
    }
  }

  Future<void> _takePhoto() async {
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Antes de tomar la foto'),
        content: const Text('Pon tu prenda sobre una superficie plana.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ABRIR CÁMARA'),
          ),
        ],
      ),
    );
    if (shouldOpen == true && mounted) await _pick(ImageSource.camera);
  }

  Future<void> _rotate({required bool clockwise}) async {
    final bytes = result;
    if (bytes == null || rotating || saving) return;
    setState(() {
      rotating = true;
      error = null;
    });
    try {
      final rotated = await rotatePngQuarterTurn(bytes, clockwise: clockwise);
      if (!mounted) return;
      setState(() => result = rotated);
    } catch (_) {
      if (!mounted) return;
      setState(() => error = 'No pudimos girar la prenda. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => rotating = false);
    }
  }

  Future<void> _save() async {
    final bytes = result;
    if (bytes == null || saving) return;
    setState(() => saving = true);
    try {
      final path = await _store.save(bytes);
      if (!mounted) return;
      widget.onSaved(
        Garment(
          _nameController.text.trim(),
          category,
          Colors.transparent,
          imageBytes: bytes,
          localPath: path,
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        saving = false;
        error = 'El recorte funcionó, pero no pudimos guardar el archivo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        child: processing ? _process(context) : _source(context),
      ),
    ),
  );
  Widget _source(BuildContext context) => Column(
    key: const ValueKey('source'),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Añade una prenda',
        style: Theme.of(context).textTheme.headlineLarge,
      ),
      const SizedBox(height: 10),
      Text(
        'Para un recorte limpio, extiende la prenda sobre una superficie lisa y usa luz natural.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      const SizedBox(height: 22),
      SourceTile(
        icon: Icons.photo_camera_outlined,
        title: 'Tomar una foto',
        subtitle: 'Abre la cámara',
        onTap: _takePhoto,
      ),
      const Divider(height: 1),
      SourceTile(
        icon: Icons.photo_library_outlined,
        title: 'Elegir de la galería',
        subtitle: 'JPG, HEIC o PNG',
        onTap: () => _pick(ImageSource.gallery),
      ),
      const SizedBox(height: 8),
    ],
  );
  Widget _process(BuildContext context) => Column(
    key: const ValueKey('process'),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          IconButton(
            onPressed: saving
                ? null
                : () => setState(() {
                    processing = false;
                    result = null;
                    error = null;
                  }),
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Volver',
          ),
          const Spacer(),
          Text('PASO 2 DE 3', style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
      Text(
        'Quitamos el fondo',
        style: Theme.of(context).textTheme.headlineLarge,
      ),
      const SizedBox(height: 10),
      Text(
        result == null
            ? 'remove.bg está separando la prenda de su fondo.'
            : 'Revisa el recorte antes de añadirlo a tu clóset.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      const SizedBox(height: 22),
      Container(
        height: 230,
        width: double.infinity,
        color: const Color(0xFFF2F1EE),
        child: _preview(),
      ),
      if (result != null) ...[
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.outlined(
              tooltip: 'Girar a la izquierda',
              onPressed: rotating || saving
                  ? null
                  : () => _rotate(clockwise: false),
              icon: const Icon(Icons.rotate_left_rounded),
            ),
            const SizedBox(width: 16),
            Text(
              rotating ? 'GIRANDO…' : 'GIRA LA PRENDA',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontSize: 10),
            ),
            const SizedBox(width: 16),
            IconButton.outlined(
              tooltip: 'Girar a la derecha',
              onPressed: rotating || saving
                  ? null
                  : () => _rotate(clockwise: true),
              icon: const Icon(Icons.rotate_right_rounded),
            ),
          ],
        ),
      ],
      if (error case final message?) ...[
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            processing = false;
            error = null;
          }),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('ELEGIR OTRA FOTO'),
        ),
      ],
      const SizedBox(height: 16),
      TextField(
        controller: _nameController,
        enabled: result != null && !saving && !rotating,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(
          fontFamily: 'LibreFranklin',
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: .1,
        ),
        decoration: const InputDecoration(
          labelText: 'Nombre (opcional)',
          hintText: 'Ej. Blusa blanca',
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
      Text(
        '¿Qué tipo de prenda es?',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in const [
            (GarmentKind.top, 'Top'),
            (GarmentKind.bottom, 'Bottom'),
            (GarmentKind.shoe, 'Zapatos'),
            (GarmentKind.accessory, 'Accesorio'),
          ])
            ChoiceChip(
              label: Text(item.$2),
              selected: category == item.$1,
              onSelected: result == null || saving || rotating
                  ? null
                  : (_) => setState(() => category = item.$1),
            ),
        ],
      ),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: result == null || saving || rotating ? null : _save,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(),
        ),
        child: Text(saving ? 'GUARDANDO…' : 'AÑADIR AL CLÓSET'),
      ),
      const SizedBox(height: 8),
    ],
  );

  Widget _preview() {
    if (result case final bytes?) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true),
      );
    }
    if (error != null) {
      return const Center(child: Icon(Icons.error_outline_rounded, size: 42));
    }
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('RECORTANDO…'),
        ],
      ),
    );
  }
}

class SourceTile extends StatelessWidget {
  const SourceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 8),
    minLeadingWidth: 48,
    leading: Icon(icon, size: 26),
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.arrow_forward_rounded),
    onTap: onTap,
  );
}
