# Sprouts Garden – animated isometric botanical garden (SwiftUI)

A cottage, four raised beds with 7 plant species in three health states, a compost & fertilizer
station, a pond, paths, trees, fences and gently moving weather – all drawn natively in SwiftUI
(Shapes + Canvas). **No image assets, emoji or SF Symbols are used for the artwork, and there are no
third-party packages.** Because everything is vector code, there are no asset-generation prompts to run.

> Not compiled in the authoring environment (no Swift toolchain there). Follow the checklist below on
> first build and fix any stray compiler message – the code targets iOS 15+ / Xcode 15+.

## Folder structure
```
SproutsGarden/
  SproutsGardenApp.swift           @main entry
  Models/        GardenPlant, PlantStatus, GardenLayout (all scene geometry), GardenStore (selection/care state)
  Views/         GardenAnimationView (root) · GardenEnvironmentView (sky, hills, trees, sun, clouds, pond, fences, flowers)
                 CottageView · GardenBedsView · FertilizerStationView
  Components/    PlantIllustrationView · PlantBlueprint · LeafShapes · AnimatedLeavesView · GrowthAnimationView
                 PlantMarkerView · PlantLabelView · GardenPathView · SwayModifier
  Utilities/     Palette (colours, helpers) · SceneArt (SceneCanvas, trees, bushes, fences, stones)
  Assets.xcassets/ AccentColor only
```

## Add to Xcode
1. Xcode → File → New → Project → iOS **App** (SwiftUI, Swift), name it `SproutsGarden`.
2. Delete the template `ContentView.swift` and the template `…App.swift`.
3. Drag the `Models`, `Views`, `Components`, `Utilities` folders and `SproutsGardenApp.swift` into the project
   (tick "Copy items if needed" and your app target). Keep the template's asset catalog or merge `AccentColor`.
4. Set Deployment Target to iOS 15 or later. Portrait is recommended.

## Run
Pick an iPhone simulator (try iPhone SE and iPhone 15 Pro Max) → ⌘R.

## Checklist
- [ ] Builds with no errors or warnings about missing types.
- [ ] Cottage with tiled roof, chimney (smoke rises), door, windows, window boxes, ivy.
- [ ] Four wooden beds; thriving, yellow/drooping ("Needs care") and recovering plants all visible.
- [ ] Leaves sway at different speeds; wilted plants barely move; recovering plants slowly unfurl new leaves.
- [ ] Tulsi seedling in the front-right bed repeatedly grows from a sprout to a full plant.
- [ ] Compost bin steams, bucket bubbles and the stick stirs; pond ripples; clouds drift; sun glow breathes.
- [ ] Tap a plant → name tag floats above, plant scales with a spring and a ground halo appears.
- [ ] Tap it again, the background, or another plant → deselects / switches.
- [ ] "Water & tend" on a tag moves Needs care → Recovering → Thriving with a smooth transition.
- [ ] VoiceOver reads "Fern, Needs care" etc.; Reduce Motion freezes ambient animation.
- [ ] Layout fills iPhone SE → Pro Max with no clipping (scene scales uniformly).
