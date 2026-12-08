import 'package:atelier_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens on the garment gallery', (tester) async {
    await tester.pumpWidget(const YeyApp());

    expect(find.text('Tu clóset.'), findsOneWidget);
    expect(find.text('Mi clóset'), findsOneWidget);
    expect(find.text('Lino marfil'), findsOneWidget);
    expect(find.byTooltip('Abrir menú'), findsOneWidget);
  });

  testWidgets('opens add garment flow', (tester) async {
    await tester.pumpWidget(const YeyApp());
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AÑADIR PRENDA'));
    await tester.pumpAndSettle();

    expect(find.text('Añade una prenda'), findsOneWidget);
    expect(find.text('Tomar una foto'), findsOneWidget);
  });

  testWidgets('shows camera preparation guidance', (tester) async {
    await tester.pumpWidget(const YeyApp());
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AÑADIR PRENDA'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tomar una foto'));
    await tester.pumpAndSettle();

    expect(
      find.text('Pon tu prenda sobre una superficie plana.'),
      findsOneWidget,
    );
    expect(find.text('ABRIR CÁMARA'), findsOneWidget);
  });

  testWidgets('deletes a garment after confirmation', (tester) async {
    await tester.pumpWidget(const YeyApp());

    await tester.tap(find.text('Lino marfil'));
    await tester.pumpAndSettle();
    expect(find.text('Edita tu prenda'), findsOneWidget);
    await tester.tap(find.text('BORRAR PRENDA'));
    await tester.pumpAndSettle();

    expect(find.text('¿Borrar esta prenda?'), findsOneWidget);
    await tester.tap(find.text('BORRAR'));
    await tester.pumpAndSettle();
    expect(find.text('Lino marfil'), findsNothing);
  });

  testWidgets('edits a garment name', (tester) async {
    await tester.pumpWidget(const YeyApp());

    await tester.tap(find.text('Lino marfil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Camisa favorita');
    await tester.tap(find.widgetWithText(FilledButton, 'GUARDAR CAMBIOS'));
    await tester.pumpAndSettle();

    expect(find.text('Camisa favorita'), findsOneWidget);
    expect(find.text('Lino marfil'), findsNothing);
  });

  testWidgets('creates and saves an outfit', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const YeyApp());
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CREAR OUTFIT'));
    await tester.pumpAndSettle();

    expect(find.text('Crea tu outfit'), findsOneWidget);
    expect(find.text('GUARDAR OUTFIT'), findsOneWidget);
    await tester.drag(find.byType(PageView).first, const Offset(-260, 0));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('GUARDAR OUTFIT'));
    await tester.tap(find.text('GUARDAR OUTFIT'));
    await tester.pumpAndSettle();
    expect(find.text('Tu clóset.'), findsOneWidget);

    expect(find.text('Outfit guardado en tu galería'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mis outfits'), 500);
    expect(find.text('Mis outfits'), findsOneWidget);

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SavedOutfitTile));
    await tester.pumpAndSettle();
    expect(find.text('Tu outfit'), findsOneWidget);
    await tester.tap(find.text('EDITAR OUTFIT'));
    await tester.pumpAndSettle();
    expect(find.text('Edita tu outfit'), findsOneWidget);
  });

  testWidgets('deletes an outfit from its detail screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var deleted = false;
    final outfit = SavedOutfit({
      for (final kind in GarmentKind.values) kind: seedWardrobe[kind]!.first,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: OutfitDetailScreen(
          outfit: outfit,
          onEdit: () async => false,
          onDelete: () => deleted = true,
        ),
      ),
    );

    await tester.tap(find.text('BORRAR OUTFIT'));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar este outfit?'), findsOneWidget);
    await tester.tap(find.text('BORRAR'));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });

  testWidgets('matches the phone gallery layout', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const YeyApp());
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ClosetHomeScreen),
      matchesGoldenFile('goldens/wardrobe_phone.png'),
    );
  });
}
