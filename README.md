# Plant Pot (PlantPot)

iOS plant-care app, written only in Swift. Open `PlantPot.xcodeproj` in Xcode and run the **PlantPot** scheme. There is no server to start.

| Part | How it works |
|---|---|
| Weather | `WeatherService` calls [Open-Meteo](https://open-meteo.com) for the user's location (free, no key). |
| Plants | `HomePlant.all` (`PlantPot/Features/Plants/HomePlants+Seed.swift`): 443 plants commonly grown at home, by common name only, each with a real reference photo in `Assets.xcassets/PlantPhotos`. |
| Plant identification | Core ML `HomePlantClassifier.mlmodel`, trained with Create ML on those photos. Its labels are the seeded common names. Apple's built-in Vision classifier rejects photos that are not plants. |
| Disease detection | Core ML `PlantDiseaseClassifier.mlmodel`, trained with Create ML on 3,300 real photos: 34 diseases and pests named as in `DiseaseGuide` (74.5% held-out accuracy). Watering, sun, cold, nutrient and root problems come from symptom chips and notes. |
| Next steps | `DiseaseGuide` (`PlantPot/Features/Doctor/DiseaseGuide.swift`): each disease has its own day-by-day steps, which feed the report card and the recovery plan. |

Everything runs on the iPhone. The photo never leaves it.

## Requirements

- macOS with Xcode (iOS 27 SDK; the app target is iOS 27)

## Train the Core ML models

The trainer is a Swift command-line program that uses Create ML. Run it from the repository root:

```bash
xcrun swiftc -O Training/main.swift PlantPot/Features/Plants/HomePlant.swift "PlantPot/Features/Plants/HomePlants+Seed.swift" -o .build/train-models
```

```bash
.build/train-models
```

Pass `plants` or `diseases` to build only one model.

It writes `PlantPot/Resources/Models/HomePlantClassifier.mlmodel`. Xcode compiles it into the app on the next build.

- **Plants:** each seeded plant trains on its reference photo plus `Training/Data/Plants/<common name>/` (about 10 iNaturalist photos per plant, 4,300 in all; credits in `Training/Data/Plants/credits.json`, photos kept out of git). The trainer holds back one photo per plant to measure accuracy: 40% first guess, 61% in the top three across 443 plants. The app names a plant itself only at 99% model confidence and otherwise asks the user to pick from the top three. More photos per plant, named exactly as in `HomePlants+Seed.swift`, raise the accuracy.
- **Diseases:** add photos to `Training/Data/Diseases/<disease name>/`, named as in `DiseaseGuide` (for example `Early blight`, `Mealybugs`). Folders with fewer than 15 photos are skipped. The photos themselves are not in git (see `.gitignore`); their credits are in `Training/Data/Diseases/credits.json`.

## Add a plant

1. Add a line to `HomePlants+Seed.swift`: common name, other common names, light, water, and the photo's asset name.
2. Add a real photograph as `Assets.xcassets/PlantPhotos/photo-<name>.imageset`, and its author and licence to `Resources/plant_photo_credits.json`.
3. Run the trainer again.

## Add or change a disease

Edit `DiseaseGuide.swift`. Each entry has a name, aliases (phrases from model labels, chips or notes that should match it), the cause, the visible sign, and dated steps. When several entries match, the longest name or alias wins, so "Septoria leaf spot" beats "Leaf spot".

## Photo credits

The plant photos are from Wikimedia Commons under CC or public-domain licences. Author, licence and source file for each are in `PlantPot/Resources/plant_photo_credits.json`, and the app lists them through `PlantPhotoLibrary.creditLines`.
