---
name: Yey
description: A warm, editorial closet gallery with a focused swipe-based outfit builder.
colors:
  ink: "#171614"
  paper: "#FCFBF9"
  terracotta: "#A54834"
  outline: "#D5D2CC"
  stage: "#F4F3F0"
  rail-rest: "#F7F6F3"
  rail-selected: "#ECEAE6"
  muted-ink: "#6F6B63"
  process-surface: "#F2F1EE"
  empty-mark: "#8C877D"
typography:
  display:
    fontFamily: "Merriweather"
    fontSize: "36px"
    lineHeight: 1
    letterSpacing: "-1px"
  headline:
    fontFamily: "Merriweather"
    fontSize: "25px"
    lineHeight: 1.05
    letterSpacing: "-0.3px"
  title:
    fontFamily: "Merriweather"
    fontSize: "17px"
    fontWeight: 600
  body:
    fontFamily: "LibreFranklin"
    fontSize: "16px"
    lineHeight: 1.45
  body-compact:
    fontFamily: "LibreFranklin"
    fontSize: "14px"
    lineHeight: 1.4
  label:
    fontFamily: "LibreFranklin"
    fontSize: "12px"
    fontWeight: 700
    letterSpacing: "1.4px"
rounded:
  square: "0px"
spacing:
  xs: "4px"
  sm: "8px"
  rail-gap: "10px"
  md: "12px"
  gutter: "16px"
  sheet-gutter: "20px"
  lg: "22px"
  section: "26px"
  end-cap: "32px"
components:
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "#FFFFFF"
    rounded: "{rounded.square}"
    height: "50px"
  garment-stage:
    backgroundColor: "{colors.stage}"
    rounded: "{rounded.square}"
  garment-tile:
    backgroundColor: "{colors.rail-rest}"
    rounded: "{rounded.square}"
    width: "108px"
    height: "138px"
  outfit-save-button:
    backgroundColor: "{colors.ink}"
    textColor: "#FFFFFF"
    rounded: "{rounded.square}"
    height: "54px"
---

# Design System: Yey

## Overview

**Creative North Star: “The Personal Lookbook”**

Yey presents a personal closet like a quiet fashion editorial rather than a utility dashboard. A warm paper field, restrained black typography, compact captions, and generous garment imagery establish a print-like hierarchy. The interface recedes so the wardrobe and saved combinations hold attention.

The implemented visual language is clean but not sterile: serif display type brings an editorial voice, Libre Franklin carries functional information, and warm tonal surfaces separate regions without cards or shadows. Home behaves as a garment-and-outfit gallery; outfit composition moves into a dedicated builder whose four stacked swipe lanes read like an interactive contact sheet.

**Key characteristics:**

- Warm off-white canvas with ink-black controls and text.
- Merriweather-led editorial headings paired with Libre Franklin UI copy.
- Square, borderless surfaces and rectangular actions.
- A two-column garment gallery, horizontal saved-outfit gallery, and four-lane outfit builder.
- Garment color supplies most of the interface's chromatic variety.

## Colors

The interface palette is a restrained family of warm papers and near-black ink; terracotta exists as the configured secondary role, while the rendered core screen is predominantly neutral.

### Primary

- **Editorial Ink** (`#171614`): primary text, active selection underline, and filled action background.

### Secondary

- **Terracotta** (`#A54834`): configured as the Material color scheme's secondary color. It is not prominently applied by custom widgets on the wardrobe screen.

### Neutral

- **Warm Paper** (`#FCFBF9`): scaffold, Material surface, and bottom-sheet background.
- **Lookbook Stage** (`#F4F3F0`): the large outfit composition field.
- **Rail Rest** (`#F7F6F3`): unselected garment tiles.
- **Rail Selected** (`#ECEAE6`): retained tonal token from the implemented legacy wardrobe surface; the current home and outfit builder do not render a selected-tile state.
- **Process Surface** (`#F2F1EE`): background-removal preview placeholder.
- **Outline** (`#D5D2CC`): theme outline role and default source for outlined Material controls.
- **Muted Ink** (`#6F6B63`): rail descriptions.
- **Empty Mark** (`#8C877D`): the dash used for “Sin accesorio.”
- **White** (`#FFFFFF`): content on the ink-filled primary action.

Sample garment swatches—ivory, black, terracotta, blue, sage, denim, cream, cacao, oxblood, olive, and leather—are content colors, not interface tokens. Keep them inside garment artwork rather than spreading them into navigation or surface decoration.

**The Garment-Color Rule.** UI chrome stays neutral so wardrobe color remains the visual subject.

## Typography

**Display font:** Merriweather  
**Body and label font:** Libre Franklin

Merriweather supplies the fashion-editorial voice for headings and defaults across the theme. Libre Franklin provides a quieter, highly legible counterpoint for body copy, captions, labels, and the spaced wordmark.

### Hierarchy

- **Large headline:** Merriweather, 36, line height 1.0, tracking -1. Used for bottom-sheet task headings.
- **Home statement:** Merriweather, 30, line height 1.0, tracking -0.8. Used for “Tu clóset.”
- **Section headline:** Merriweather, 25, line height 1.05, tracking -0.3. Used for “Mi clóset,” “Mis outfits,” and the builder title.
- **Title:** Merriweather, 17, weight 600. Used for source tiles and short subheads. The bundled Merriweather files provide weights 300 and 400, so 600 may be synthesized by Flutter.
- **Body:** Libre Franklin, 16, line height 1.45. Used for explanatory sheet copy.
- **Body compact:** Libre Franklin, 14, line height 1.4. Section details and builder instructions override this to 11; builder option counts use 9.
- **Label:** Libre Franklin, 12, weight 700, tracking 1.4. Used for uppercase control and progress labels. Closet tile categories use 9 with tracking 1.8; builder lane labels use 8 with tracking 1.7; the `YEY` wordmark is 11, weight 800, tracking 4.

The bundled Libre Franklin files provide weights 400 and 700; requested weights 500 and 800 may be synthesized. Preserve the clear role split: serif for editorial hierarchy, sans serif for operation and metadata.

## Layout

Home is a single safe-area scroll with a vertical editorial sequence: masthead and two actions, “Mi clóset” heading, two-column garment grid, “Mis outfits” heading, and either an empty prompt or a horizontal saved-outfit gallery. The main horizontal gutter is 16; the header uses 20 on the leading edge and 12 on the trailing edge, while bottom-sheet content uses 20.

The garment grid uses two equal columns, 10-pixel row and column gaps, and a `0.78` child aspect ratio. Saved outfits appear in 176-wide tiles inside a 270-high horizontal list with 10-pixel gaps. The empty-outfit prompt is a 150-high full-width tonal panel.

The outfit builder is a separate safe-area screen. Inside a stage-colored container, four horizontal `PageView`s are stacked vertically with flex proportions 29/34/18/19 for top, bottom, shoes, and accessory. Each page controller uses a `0.72` viewport fraction so adjacent choices remain implied. A full-width 54-high save action sits below the builder. Layout relies on Flutter constraints; no explicit tablet breakpoint or expanded-width composition is implemented.

## Elevation & Depth

The system is flat by design. No custom shadows are used. Depth comes from warm tonal layering—paper, stage, rail-rest, rail-selected—and from overlap within the garment composition. The modal bottom sheet uses Flutter's platform/Material presentation behavior, including its drag handle, rather than a custom elevation vocabulary.

**The Flat Editorial Rule.** Separate hierarchy with scale, tone, whitespace, and overlap; do not introduce floating card shadows into the core wardrobe surface.

## Shapes

The dominant form language is rectangular and cornerless. Closet tiles, outfit stages, the empty-outfit panel, builder container, save action, process preview, and continuation button all resolve to square geometry (`0` radius).

Material-native exceptions remain where the implementation uses them directly: the outlined create-outfit and filled add icon buttons are circular, the bottom sheet has a standard drag handle, and category selection uses `ChoiceChip` defaults. Garment drawings themselves use organic curves and fine seams, which creates contrast against the rigid interface frames.

## Components

### Header

The masthead pairs a widely tracked sans-serif `YEY` label with the serif statement “Tu clóset.” Two 50×50 circular icon actions sit at the trailing edge: an outlined “Crear outfit” control and a filled “Añadir prenda” control. Header padding is 20/14/12/30 (left/top/right/bottom), with 8 pixels between actions.

### Closet Gallery

The home garment gallery is a two-column grid of `#F7F6F3` tiles. Each tile presents an uppercase category label, centered garment artwork, and a single-line garment name. Imported cutouts use restored transparent PNG bytes when their local files exist; seed items use custom-painted silhouettes with a seam stroke derived by blending the garment color 18% toward black. The “Sin accesorio” builder placeholder is intentionally excluded from this gallery.

### Outfit Gallery

Before any outfit is saved, a full-width `#F4F3F0` prompt invites the user to create the first outfit. Saved outfits appear in a horizontal gallery; each 176-wide tile contains the existing square-edged `OutfitStage` composition and an “Outfit N” label. Newly saved outfits are inserted at the start and persisted as garment references in the app-documents JSON manifest. On launch, complete resolvable outfits are restored into the gallery.

### Outfit Builder

The builder places four horizontal `PageView`s vertically inside one `#F4F3F0` field. Each lane carries a small uppercase category label, one large garment per page, and a bottom-right option count with a bidirectional arrow. Swiping a lane changes only that category's selected index. The full-width square save button returns the current four-garment selection to home, where it becomes a gallery item.

### Add-Garment Sheet

The add flow appears in a warm-paper modal sheet with a Material drag handle. Source choices are spacious `ListTile` rows separated by a 1-pixel divider. The processing step uses a 180-high tonal preview, default Material `ChoiceChip` category controls, and a full-width square continuation button at 52 high.

### Interaction & Motion

- Home scrolling, the saved-outfit gallery, and builder PageViews use bouncing physics.
- Each builder PageView selects its centered page through `onPageChanged`; no separate selection animation is implemented.
- The add sheet switches between source and processing states with `AnimatedSwitcher` over 260 ms, or instantly when `MediaQuery.disableAnimationsOf(context)` is true.
- Saving an outfit pops the builder route, inserts the result at the start of the home gallery, and confirms it with a snackbar.
- Adding a garment or saving an outfit rewrites `wardrobe/closet.json` through a temporary file; restoration silently skips missing garment files, unknown categories, malformed manifests, and outfits without all four resolved garments.
- The bottom sheet uses standard Material entrance, dismissal, and drag behavior.

### Accessibility

- The whole screen is inset with `SafeArea`.
- Builder pages expose a garment-name label with swipe guidance through `Semantics`.
- Add, create-outfit, and back icon controls provide tooltips.
- Header icon actions are 50×50; save and add-garment actions are 52–54 high.
- Garment and helper labels use ellipsis to prevent horizontal overflow.
- The add-sheet `AnimatedSwitcher` honors disabled animations.
- The implementation uses fixed text sizes and a single light color scheme; no explicit dark theme, high-contrast palette, or layout adaptation for large text is present.

## Do's and Don'ts

### Do

- **Do** keep the interface on Warm Paper and use tonal neutrals to establish hierarchy.
- **Do** reserve Merriweather for editorial hierarchy and Libre Franklin for functional copy and labels.
- **Do** preserve square geometry for major stages, tiles, previews, and primary actions.
- **Do** maintain 16-pixel gallery and builder gutters, 10-pixel gallery gaps, and generous visual priority for garment artwork.
- **Do** keep the four builder categories vertically stacked and horizontally swipeable.
- **Do** honor disabled-animation settings for any new custom transition.

### Don't

- **Don't** turn garment swatches into a multicolored UI theme; their color belongs to the wardrobe content.
- **Don't** add rounded card stacks, decorative gradients, glass effects, or drop shadows to the core composition.
- **Don't** describe home as the outfit builder; home is the garment and saved-outfit gallery, and composition happens on a separate route.
- **Don't** describe saved outfits as favorites or as memory-only state; they are persisted as garment references and restored when every reference resolves.
- **Don't** use serif type for dense instructions or controls, or sans serif for the principal editorial headings.
- **Don't** describe dark mode, responsive breakpoints, focus styling, or reduced-motion support as system capabilities beyond what is implemented above.
