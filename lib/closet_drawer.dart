part of 'main.dart';

class YeyDrawer extends StatelessWidget {
  const YeyDrawer({
    super.key,
    required this.onCreateOutfit,
    required this.onOutfits,
    required this.onAddGarment,
  });

  final VoidCallback onCreateOutfit;
  final VoidCallback onOutfits;
  final VoidCallback onAddGarment;

  void _closeAndRun(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => action());
  }

  @override
  Widget build(BuildContext context) => Drawer(
    width: MediaQuery.sizeOf(context).width * .78,
    shape: const RoundedRectangleBorder(),
    backgroundColor: const Color(0xFFFCFBF9),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 20, 26),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/branding/yey_logo.png',
                  width: 54,
                  height: 54,
                  fit: BoxFit.contain,
                  semanticLabel: 'Yey',
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tu clóset.',
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _DrawerEntry(
            number: '01',
            label: 'MI CLÓSET',
            onTap: () => Navigator.pop(context),
          ),
          _DrawerEntry(
            number: '02',
            label: 'CREAR OUTFIT',
            onTap: () => _closeAndRun(context, onCreateOutfit),
          ),
          _DrawerEntry(
            number: '03',
            label: 'MIS OUTFITS',
            onTap: () => _closeAndRun(context, onOutfits),
          ),
          _DrawerEntry(
            number: '04',
            label: 'AÑADIR PRENDA',
            onTap: () => _closeAndRun(context, onAddGarment),
          ),
        ],
      ),
    ),
  );
}

class _DrawerEntry extends StatelessWidget {
  const _DrawerEntry({
    required this.number,
    required this.label,
    required this.onTap,
  });

  final String number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3E1DC), width: .6)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              number,
              style: const TextStyle(
                fontFamily: 'LibreFranklin',
                fontSize: 9,
                letterSpacing: 1.2,
                color: Color(0xFF8A857C),
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'LibreFranklin',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.35,
            ),
          ),
        ],
      ),
    ),
  );
}

class OutfitGalleryScreen extends StatefulWidget {
  const OutfitGalleryScreen({
    super.key,
    required this.outfits,
    required this.onOpen,
  });

  final List<SavedOutfit> outfits;
  final Future<void> Function(SavedOutfit) onOpen;

  @override
  State<OutfitGalleryScreen> createState() => _OutfitGalleryScreenState();
}

class _OutfitGalleryScreenState extends State<OutfitGalleryScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 24),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Volver al clóset',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Mis outfits',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ),
          if (widget.outfits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Todavía no has guardado outfits.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid.builder(
                itemCount: widget.outfits.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 12,
                  childAspectRatio: .72,
                ),
                itemBuilder: (_, index) => InkWell(
                  onTap: () async {
                    await widget.onOpen(widget.outfits[index]);
                    if (mounted) setState(() {});
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: OutfitStage(
                          garments: widget.outfits[index].garments,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text(
                          'OUTFIT ${(widget.outfits.length - index).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontFamily: 'LibreFranklin',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
