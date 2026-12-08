# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Stack

Flutter, chosen by the user for a personal mobile app.

## Users

The primary user is the owner of the wardrobe, using the app on her phone while deciding what to wear.

## Product Purpose

Browse the user's wardrobe as a garment gallery and assemble outfits from those garments before getting dressed. Success means moving from the closet to a saved combination with a few horizontal swipes and no drag-and-drop or AI styling.

## Positioning

A private, editorial closet where the user remains the stylist: garments are visible together in a gallery, while a focused builder turns four horizontal choices into a saved outfit.

## Operating Context

The app is used one-handed on a phone. The user can photograph or import a garment, remove its background, assign a category, and see it join the home gallery. From home, the user opens the outfit builder, swipes each category horizontally, and saves the resulting combination back to the outfit gallery.

## Capabilities and Constraints

- Home is a two-column gallery of garments, followed by a restorable gallery of saved outfits. The “Sin accesorio” placeholder remains available in the builder but is excluded from the home garment gallery.
- Header actions add a garment or open the outfit builder; the empty outfit state also opens the builder.
- The outfit builder contains four vertically stacked horizontal `PageView`s for tops, bottoms, shoes, and accessories.
- Swiping a lane changes that category's selected garment; no drag-and-drop is implemented.
- Saving returns the selected four-garment map to home, inserts the new outfit at the start of the gallery, and persists its garment references.
- Add garments from the phone and prepare transparent cutouts.
- Background removal uses remove.bg through a replaceable service boundary and returns transparent PNG files.
- The remove.bg key is supplied at build/run time rather than committed to source control.
- Initial build includes sample wardrobe data and adds newly processed garments to the active wardrobe.
- A JSON manifest at the app documents path `wardrobe/closet.json` stores user-added garment records (`name`, `category`, and local file `path`) plus each outfit's garment identifiers.
- Manifest writes use a temporary file followed by a rename. On launch, the app restores user-added garments whose local image files still exist, then restores only outfits whose four garment references can all be resolved.

## Brand Commitments

Editorial fashion-magazine character: extremely clean, warm white surfaces, refined serif display typography, restrained black typography, and garments as the visual focus.

## Evidence on Hand

No final garment photography, logo, product name, or commercial claims were supplied. The prototype must not imply that sample garments belong to the user.

## Product Principles

- The user, not an algorithm, styles the outfit.
- Trying another garment in a category should take one horizontal swipe.
- The clothing receives more visual attention than the interface.
- Adding a garment should feel guided and private.
- Home should make the two primary actions—add a garment and create an outfit—immediately available without cluttering the galleries.

## Accessibility & Inclusion

Controls should remain usable one-handed, support screen readers, provide visible focus and selection states, and respect reduced-motion settings.
