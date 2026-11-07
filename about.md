# About Plant Habor

This file is the product bible for a Plant Habor website. It describes **every user-facing part of the iOS app**, plus the companion Plant Doctor API, the on-device models, the plant catalog, the fertiliser recipes, the visual system, and the privacy surface. Use it as the single source of truth for copy, pages, screenshots, and feature lists.

Internal Xcode name: **Sprouts**. Store / display name: **Plant Habor**. Version **1.0**. Bundle ID `scrouts.scrouts`. iOS **27**.

---

## 1. One-line pitch

Plant Habor is a lime-and-leaf pocket garden companion: it greets you by name, schedules today’s watering from local weather, keeps a room-tagged indoor jungle, diagnoses a leaf photo **on the phone**, and turns kitchen scraps into organic plant food.

## 2. Welcome line (in the app)

> Welcome back to your indoor jungle & pocket garden companion

## 3. Three product promises (onboarding carousel)

These are the three pillars the website should lead with. Copy is taken from the app.

### Daily Care
Never miss watering, pruning, or fertilising your plants with automated routines and custom care schedules.

Preview card in the app: **Water Monstera Deliciosa** · Scheduled today • 250ml.

### Plant Diagnosis
Understand what may be wrong with your plant and get tailored recovery steps in seconds.

Preview card: **Leaf Spot & Dehydration** · Instant scan recovery plan.

### Organic Fertilizer
Learn simple, sustainable recipes to create natural plant food at home for lush, disease-resistant plant growth.

Preview card: **Banana Peel & Eggshell Tea** · Boosts organic potassium & nitro…

---

## 4. Who it is for

- People with houseplants in living rooms, bedrooms, offices, kitchens.
- Balcony, terrace, and small outdoor growers.
- Anyone who wants **organic kitchen-scrap fertiliser** instead of bottled feed.
- People who want a **photo diagnosis** without sending every leaf to the cloud.
- Indian / tropical indoor growers (catalog copy mentions Chennai heat, Money Plant, Tulsi on the server side, Areca Palm, Hibiscus).

Purposes the app asks during setup:

| Purpose | Subtitle |
| --- | --- |
| Air Quality | Plants selected for your surroundings and environment… |
| Edible Plants | Grow vegetables, herbs, fruits and greens for consumption. |
| Decorative Plants | Beautify your home and create a calming green space. |
| Flowering Plants | Grow plants for colourful and beautiful blooms. |

Grow spaces:

| Space | Subtitle |
| --- | --- |
| Indoor Plants | Living room, bedroom, indoor spaces. |
| Outdoor Plants | Garden, yard, open spaces. |
| Balcony Plants | Open or covered balconies. |
| Terrace Plants | Terrace or rooftop gardens. |

---

## 5. Brand identity

### Name and mascot
- Wordmark: **Plant Habor** (rounded, bold, 34pt on welcome).
- Mascot: plant logo asset (`PlantLogo`) in a cream ring. Used on splash, welcome, and onboarding.
- Accessibility label for the logo: **Sprout**.
- Launch screen: `LaunchBackground` colour + `LaunchLogo` image.

### Voice
Warm, practical, second person. Short sentences. Garden language without slang. Status chips say **Healthy** / **Attention**, never panic. Unsure diagnoses say “Not sure yet,” never a fake disease.

### Colour tokens (use these on the site)

| Token | Hex | Use |
| --- | --- | --- |
| Background | `#EDF3A8` | Full-bleed lime canvas |
| Background deep | `#EBF39D` | Alternate lime |
| Fertiliser lime | `#ECF39E` | Fertiliser screens |
| Primary / leaf | `#2C6126` | Buttons, selected chips, tab tint |
| Primary dark | `#1F4A1C` | Pressed / darker leaf |
| Primary soft | `#DCE8A8` | Unselected dots, washes |
| Text primary | `#141C12` | Headings |
| Text secondary | `#5C6654` | Body |
| Text tertiary | `#8A917E` | Captions |
| Card | `#FFFFFF` | White cards |
| Card cream | `#F7F4E4` | Cream cards, mascot ring |
| Stroke | `#2C6126` | Borders |
| Stroke muted | `#E2E6D4` | Hairlines |
| Danger | `#C45C4A` | Destructive / reset |
| Severity | `#D9784A` | Alert orange |
| Link | `#2F6FED` | Links |
| Tab bar fill | `#F4F0DC` | Bar background |
| Tab selected fill | `#E4EBB8` | Selected tab wash |
| Daily care wash | `#E6EEA4` | Home care card |
| Healthy wash | `#E4EEC0` | Status |
| Upload wash | `#F3F6DC` | Doctor upload card |
| Tip fill | `#F3F7D4` | Tips |
| Tag fill | `#EEF1DC` | Tags |
| Space card | `#F4F7DE` | Space tiles |
| Feature icon fill | `#E4EEC4` | Onboarding icons |
| Location ring | `#E8F0B8` | Location |
| Camera chrome | `#0E2E1C` | Doctor camera (dark green) |
| Fertiliser navy | ~`#1A2B40` | Fertiliser headings |
| Fertiliser button | `#0D631B` | Fertiliser CTAs |
| Overlay | black 35% | Dim sheets |

Light mode only (`UIUserInterfaceStyle = Light`). Forced light on fertiliser.

### Shape and type
- Rounded continuous corners: cards **24**, buttons **28**, chips **18**, search **22**, sheets **32**, photos **20**, tab bar **34**.
- Type: rounded SF for Home / Garden / Doctor / Profile. Fertiliser uses standard (non-rounded) system type.
- User text-size scale: Small **0.85**, Default **1.0**, Large, Extra large **1.30**.
- Haptics: light tap on tab change and most CTAs; success on diagnosis; warning on failures.

### Icons (SF Symbols used in the chrome)
Home `house.fill` · Garden `leaf.fill` · Doctor `stethoscope` · Fertiliser `drop.fill` · Add `plus` · Profile `person.fill` · Camera `camera` · Flash, gallery, shutter on Doctor.

The tab bar is the **system iOS tab bar** (Home, Garden, Doctor, Fertiliser). It minimises on scroll down.

---

## 6. App structure at a glance

```
Launch splash (900 ms, plant logo pulse)
        │
   Onboarding? ──no──► Main tabs
        │yes
   Welcome (Apple / Skip)
   Name → Features → Location → How to proceed
        │
        ├─ Set Plants → Spaces → Purpose → Recommended → Garden
        └─ Onboard Plants → Photo/Search → Keep location → Garden
```

Four tabs after onboarding:

| Tab | Title in bar | What it is |
| --- | --- | --- |
| Home | Home | Greeting, weather, streak, today’s tasks, plant list, add plant |
| Garden | Garden | Full collection, Healthy / Attention filters, plant detail |
| Doctor | Doctor | Camera / gallery diagnosis, recent scans, recovery plan |
| Fertiliser | Fertiliser | Kitchen ingredients, recipes, guided prep, active batches |

Plus a **Profile** stack (from Home or Garden): wishlist, reminders, settings, location, account, help.

Add Plant is a **full-screen cover** from Home `+`, not a fifth tab.

---

## 7. Launch and onboarding (every screen)

### Splash
Plant logo pulses for **900 ms**, then fades into welcome or the tabs.

### Welcome
- Logo + **Plant Habor**
- Subtitle: “Welcome back to your indoor jungle & pocket garden companion”
- **Continue with Apple** (Sign in with Apple; nonce hashed; optional Supabase session)
- **Skip for now**
- Legal: “By continuing, you agree to Plant Habor’s **Terms of Service** and **Privacy Policy**”

### How do we call you?
- Title: “How do we call you?”
- Body: “We will personalize your daily plant care routines and reminders.”
- Field label **YOUR NAME**, placeholder “Enter your name”
- CTA **Continue** (disabled until a name is entered)
- Greeting later uses this name; fallback **“there”**

### Features
Paged carousel titled **Features**. Last page CTA **Get Started**.

### Location — “Let’s grow where you are”
Benefits:
- **Local weather**
- **Better plant matches**

CTAs:
- **Allow Location** (shows “Finding you…” while resolving)
- **Enter location manually**
- **Maybe later**

Manual sheet: “Add location manually”, placeholder “City, neighbourhood, or pin code”. Empty: “No matching places yet…”. Saving: “Saving this place”. Error: “We could not pin that place…”

Weather on Home comes from **Open-Meteo** (and optional NASA POWER solar). Climate class is derived locally (Köppen).

Denied location copy: “Location is off. Enter a place manually.”

### How should we proceed?
Two cards:

| Path | Title | Subtitle |
| --- | --- | --- |
| Set Plants | Set Plants | Pick plants for your environment |
| Onboard Plants | Onboard Plants | Add plants you already own |

### Set Plants path
1. **Where will you grow plants?** — indoor / outdoor / balcony / terrace, plus “Local conditions now” and a weather tip.
2. **What is your purpose?** — Air Quality, Edible, Decorative, Flowering. CTA **Find My Plants**.
3. **Recommended for you** — header **Set Plants**, “Plants for your space”. Empty: “No matches yet”. CTA **See my Garden**.

Matching uses the catalog (purposes × spaces × indoor/outdoor). Snake Plant is scored high for heat / low water.

### Onboard Plants path
1. **Onboard Plant** — “Tap to take photo”, “Center your plant leaves or flowers”, **Choose from Gallery**, **Enter Manually**, **Scan Plant** / “Identifying…”
2. **IDENTIFIED PLANT** — “N% MATCH”, “Plant identified”, “Not this plant?”, **Add this plant**, pager “Plant X of Y” when several plants are in the frame.
3. **Find your plant** — search “Search plant name...”, section **POPULAR PLANTS**, **Add this plant**.
4. **Where is your plant kept?**
   - Indoor: Living Room, Bedroom, Office, Kitchen
   - Outdoor: Balcony, Terrace, Backyard, Garden
   - **Choose My Own Location**

Identify on this path is **on-device Core ML**, not PlantNet. Failures:
- “We could not find a plant…”
- “We could not name that plant…”
- “We could not open that photo…”

Popular plants on Find: Snake Plant, Areca Palm, Aloe Vera, Cactus, Hibiscus, Monstera.

---

## 8. Home tab

Header:
- Time-based greeting: **Good morning,** / **Good afternoon,** / **Good evening,** + first name.
- Tappable weather line (retry if weather failed).
- **Add plant** (`+`) and **Profile**.

### Care streak card
- “N Day Care Streak!”
- Chip **Active**
- Week dots **M T W Th F S S** (Monday–Sunday)

A day counts if any care was logged, or if there were no pending tasks and the app was opened.

### Daily care card
Eyebrow: **Today in your garden**

| State | Copy |
| --- | --- |
| Loading | Checking on your plants… |
| Error | Error + **Try again** |
| Empty / done | All done, your garden is happy |
| One left | 1 task left today |
| Many | N tasks left today |
| Before first load | Open Home to load today's care. |

### My Plants
Rows show photo, name, room, and an alert line:

| Task type | Alert |
| --- | --- |
| Water | Needs water today |
| Move | Reason from the server, or “Low light alert” |
| Fertiliser | Feed due today |
| Rotate | Give it a quarter turn |

The capsule button uses the server’s `buttonTitle` + `buttonSymbol`: **Water / Move / Feed / Rotate**.

Empty garden: “Your garden is empty” / “Tap + to onboard a plant you already love.” / **Add a plant**.

### Home sheets
- **Soil check:** “Is the top 2 inches dry?” · **Yes, water** · **Not yet** (snooze 1 day).
- **Move plant:** “Move {name}” · **Suggested** chip · “Light not set”.
- **Space light:** “How bright is {space}?” · Low light / Medium / Bright indirect / Direct sun · toggle **Gets direct sun** · **Save light**.

Completing water sets `lastWatered` and can flip status from Attention → Healthy.

Home talks to the backend task engine: generate today’s list, complete, snooze, move, set light. Snapshot cached locally.

---

## 9. Garden tab

Title **My Garden**. Profile button on the right.

Filter chips: **All (n)**, **Healthy (n)**, **Attention (n)**.

Rows: circular photo, name, room, optional **Healthy** / **Attention** chip.

Empty garden: “No plants yet” / “Set plants during onboarding or tap + on Home.”  
Empty filter: “No healthy plants yet” / “Nothing needs attention”.

There is **no watering button on Garden**. Watering is a Home task.

### Plant detail (shared Home + Garden)
- Display name
- “Plant since May · {scientificName}”
- Hero photo + room capsule
- Stats: **Next Drink**, **Ideal Temp**
- Extra tasks with **Done**
- **Care at a Glance** 2×2: WATER / LIGHT / HUMIDITY / CLEANING
- Wishlist: **Save to wishlist** / **Saved to wishlist**

Default care copy if no live profile:

| Field | Value | Detail |
| --- | --- | --- |
| Watering | 2× weekly | Keep soil evenly moist in autumn |
| Light | Indirect | Bright filtered east-facing light |
| Humidity | Moderate | 50% – 60% ambient mist |
| Cleaning | As needed | Wipe dusty foliage with damp cloth |
| Next drink | In 2 days | |
| Ideal temp | 18–26°C | |

Missing plant: “That plant is no longer in your garden.”

Plant detail uses a zoom transition from the list thumbnail.

---

## 10. Add plant (anytime)

Same flow as onboarding’s Onboard Plants: photo or gallery or manual name → identified or search → keep location → added to the garden.

`+` on Home opens this as a full-screen cover.

---

## 11. Doctor tab (Plant Diagnosis)

This is the product’s signature feature. Website should say: **the photo is classified on the iPhone**. The phone does not need the internet to name a disease. Recovery history can still sync if the backend is up.

### Hub — Plant Diagnosis
Card: **Upload or Take Photo** / “Snap leaves, stems, or soil for AI diagnosis”

Buttons: **Camera**, **Gallery**. Primary CTA **Diagnose a Plant**.

**Recent Diagnoses** (up to 20 locally; merged with server history if available):
- Loading: “Loading diagnoses”
- Error: “Could not load diagnoses”
- Empty: “No diagnoses yet”
- Row: plant name + status chip (Improving vs clock)

### Camera
- Hint: **Point at the affected leaf**
- Close, flash, gallery, shutter
- Live overlay can show “Quick check: {disease} (n%).”
- Placeholder if the camera is unavailable.

### Detected
- Title **Plant Diagnosis**, back “Back to home”
- Name badge or **Not sure yet** + “n% match”
- **Link to My Garden**
  - Auto-linked `{room} · Auto-linked`
  - Not in garden → **Add**
  - Skipped → “Not linked”
- Alert **Add to My Garden?** · **Add to Garden** / **Not now**
- Notes: “What have you noticed?” field **Notes**, “Be as detailed as possible”
- **Voice Note** / “Listening…” (speech → text into notes)
- CTA **Analyse Plant**

Speech denied: “Allow microphone and speech recognition to add a voice note.”

### Analysing
Animated checks:
1. Checking photo quality
2. Checking {plant} / Looking up the plant
3. Reading leaf patterns
4. Matching conditions

Titles shift: “Checking your {plant}” → “Talking to Plant Doctor”. **Cancel** returns to detected.

### Result
- Unsure: “Not sure yet” / “Take a clearer photo of one affected leaf in good light.” / **Take a clearer photo**
- Sure: plant name, “Analysis: n%”, chip **Needs Attention**, “Possible {disease}”, two short bullets, **What you can do** (sourced steps + “Source: …”)
- Empty steps: “No sourced care steps yet.”
- CTAs **Scan Another Plant**, **Start Recovery**

Confidence gate: **60%**. Below that, no disease name and no recovery plan.

If the leaf is **healthy**: “No disease stood out on this photo.” Keep usual care.

### Recovery plan
Built **on the device** (5–7 days repeating the care steps). XP starts at **+20**.

- Title **Recovery plan**
- Hero photo, day rail, protocol list
- Footer: “Start today's care” / “Continue today's care” / “Continue”
- Step demo: “Task n of m”, “Live demo”, **Mark done**, **Skip for now**
- Day complete sheet: “Day n complete”, **Start Day n now**, **Remind me tomorrow**, **Update plant condition**, final **Done**
- Condition: “How does the plant look today?” **Better / Same / Worse**, optional note
- Worse → **Re-diagnose this plant**
- Status lines: “Needs re-diagnosis” / “Protocol complete” / “Slow | Moderate | Strong recovery”

If the plan-started celebration screen is shown: “Recovery plan started”, days / care tasks / **+20 XP**, **Open Recovery Track**. The current build jumps straight to the track.

---

## 12. What Plant Doctor can name

The on-device classifier is a **38-class PlantVillage** network (MobileNetV3 Small, 224×224, temperature-scaled). Labels are `Host___Disease`. Website copy should be honest: it was trained on **lab leaf photos**, not messy phone photos of a whole room. If it is unsure, it says so.

### Classes (38)

**Apple** — Apple scab, Black rot, Cedar apple rust, healthy  
**Blueberry** — healthy  
**Cherry (including sour)** — Powdery mildew, healthy  
**Corn (maize)** — Cercospora leaf spot / Gray leaf spot, Common rust, Northern leaf blight, healthy  
**Grape** — Black rot, Esca (Black Measles), Leaf blight (Isariopsis leaf spot), healthy  
**Orange** — Huanglongbing (Citrus greening)  
**Peach** — Bacterial spot, healthy  
**Pepper, bell** — Bacterial spot, healthy  
**Potato** — Early blight, Late blight, healthy  
**Raspberry** — healthy  
**Soybean** — healthy  
**Squash** — Powdery mildew  
**Strawberry** — Leaf scorch, healthy  
**Tomato** — Bacterial spot, Early blight, Late blight, Leaf Mold, Septoria leaf spot, Two-spotted spider mite, Target spot, Yellow leaf curl virus, Mosaic virus, healthy  

Holdout (lab) accuracy on the trained checkpoint: top-1 **98.3%**, top-3 **99.9%**. That number must **not** be advertised as real-world phone accuracy.

### Plain-language disease blurbs (shown on the result)

| Disease | What the app says |
| --- | --- |
| Leaf blight / Isariopsis | Fungal leaf spots that can merge and yellow the leaf. Spreads fast in warm, wet weather. |
| Early blight | Target-like brown spots on older leaves. Spreads upward in warm, wet weather. |
| Late blight | Greasy gray-green patches that can collapse leaves fast. Thrives in cool, wet weather. |
| Black rot | Brown leaf spots; fruit can mummify. Wet spring weather drives infection. |
| Esca / Black measles | Tiger-stripe leaf scorch from trunk fungi. Chronic wood disease, not a simple leaf spot. |
| Powdery mildew | White powdery coating on leaves and shoots. Likes mild, humid air even without rain. |
| Apple scab | Olive-green to brown spots on leaves and fruit. Common in cool, wet springs. |
| Cedar apple rust | Bright yellow-orange spots on apple leaves. Needs nearby juniper or cedar to spread. |
| Bacterial spot | Small dark leaf and fruit spots with yellow halos. Splash and warm wet weather spread it. |
| Leaf mold | Yellow patches on top; mold under the leaf. Worse in humid, tight plantings. |
| Septoria leaf spot | Many small round spots on tomato leaves. Usually starts on lower leaves and moves up. |
| Spider mites | Fine speckles and bronzing from tiny mites. Worse in hot, dry conditions. |
| Target spot | Brown lesions with ringed centers. Can defoliate plants in warm wet weather. |
| Tomato yellow leaf curl virus | New leaves curl up, yellow, and stay small. Spread by whiteflies; no spray cure. |
| Tomato mosaic virus | Mottled, distorted leaves. Spreads on hands, tools, and transplants. |
| Gray leaf spot | Gray or tan lesions often limited by veins. Warm humidity and leaf wetness favor it. |
| Common rust | Orange powdery pustules on leaves. Spores travel on wind in cool, dewy weather. |
| Northern leaf blight | Long cigar-shaped gray-tan leaf lesions. Cool wet weather and residue drive outbreaks. |
| Leaf scorch | Browning along leaf edges and tips. Can be disease, drought, or root stress. |
| Citrus greening | Uneven yellow leaves and declining shoots. Spread by psyllids; trees slowly decline. |

Unknown names fall back to: “{name} can spot or weaken leaves. Wet or humid weather often makes it worse.”

### Houseplant name aliases
When the model or a search string looks like a houseplant, the UI shows a friendly catalog name:

| Detected tokens | Shown as |
| --- | --- |
| pothos, epipremnum, devil's ivy | Money Plant |
| snake plant, sansevieria | Snake Plant |
| peace lily, spathiphyllum | Peace Lily |
| aloe | Aloe Vera |
| monstera | Monstera |
| areca | Areca Palm |
| hibiscus | Hibiscus |
| olive | Baby Olive |
| cactus, succulent, opuntia… | Cactus |
| canna, indian shot | Canna Lily |

Generic banned labels (plant, unknown, not plant, houseplant, this plant, new plant, new buddy) display as **this plant** / garden **New buddy** — they never become a fake species.

Crop hosts (grape, apple, tomato, …) are treated as **field crops**, not houseplants, so a tomato-leaf disease does not rename your Money Plant.

### Two bundled models
- `PlantDetector.mlmodel` — plant vs not-plant / name hint. Threshold **0.45**.
- `PlantDiseaseClassifier.mlmodel` — 38 disease classes. Threshold **0.60**.

Today both files are **the same trained 38-class network** exported twice, so detector and classifier stay in correspondence. Source on the result: **On-device PlantDetector** / **On-device PlantDiseaseClassifier**.

---

## 13. Fertiliser tab (Organic Fertilizer)

Title **Organic Fertilizer**.

Hero copy:
- “Your ingredients. Your plant's needs.”
- “Turn everyday kitchen scraps into organic plant food.”

Two entries:
- **Make from My Ingredients** → Ingredient Picker
- **Explore Fertilizer Recipes** → carousel

**Your Active Batches**
- Empty: “No active batches yet” / “Start making fertilizer to track your progress here.”
- Card: title, “Stage 1: Preparation”, progress %, “Started Today”
- Completed batches (≥100%) drop off the list

### Explore recipes (carousel)

| Recipe | Detail |
| --- | --- |
| Banana Peel Fertilizer | A potassium-rich option made from banana peels. |
| Eggshell Calcium Solution | A calcium-focused preparation for suitable plants and soil. |
| Tea Leaf Compost | Reuse used tea leaves in your plant-care routine. |
| Dry Leaf Compost | Give fallen dry leaves a useful second life. |

CTA **Start Making** → guided preparation. Optional **Recipe Details**.

Richer catalog copy also exists for the same recipes (and a fifth **Kitchen Blend**):

| Recipe | Highlight | Ideal for | Duration |
| --- | --- | --- | --- |
| Banana Peel Fertilizer | HIGH IN POTASSIUM | Monstera, Pothos, Tomatoes | 24–48 hours |
| Eggshell Calcium Solution | NATURAL CALCIUM SOURCE | Peace Lily, Tomatoes | 7–14 days |
| Dry Leaf Compost | | | (crate of dry leaves + kitchen scraps) |
| Tea Leaf Compost | | | used tea leaves + potting soil |
| Kitchen Blend | | | mixed scraps |

Banana peel steps (catalog): Chop the Peels → Soak Overnight → Strain the Tea → Dilute & Feed (1:5 weekly).

Eggshell steps (also the guided UI for explore recipes): Rinse & Cleanse Shells → Dry Completely → Pulverize into Powder → Infuse or Top-Dress.

### Ingredient picker
Title **Ingredient Picker**. “What ingredients do you have?”

Featured grid:
1. Banana Peels
2. Used Tea Leaves
3. Eggshells
4. Dry Leaves
5. Vegetable Scraps
6. Coffee Grounds

Also searchable:
- Rice Water
- Fruit Scraps
- Grass Clippings
- Coco Peat
- Wood Ash

Search, “n ingredients selected”, **Clear all**. Empty: “No valid compost ingredient found”.

CTA **View Selected Ingredients (n)** → sheet **Selected Ingredients** / “Your chosen ingredients” → **Personalized Preparation**.

### Personalized preparation
Custom blend named **Custom Ingredient Blend N**.

Steps: Sort → Prepare scraps → Choose method → Prepare mixture → Label and Record.

**Save & Leave** / **Mark as Complete**. Alert “Progress Saved” / “Your preparation has been saved to Active Batches.”

### Guided preparation
**Save & Leave** / **Mark as Complete** / **Finish Preparation**.

### Batch timeline
Resume “Step n” / “Completed”. Alert “Your batch progress and notes have been saved.”

Website note: fertiliser progress is local to the phone.

---

## 14. Profile, settings, account

Opened from Home or Garden. Title **Profile**.

- Avatar
- Name (fallback **Rajni** if unset)
- Email (fallback **rajni@example.com** if unset)
- Stats: **Plants** / **Day streak** / **Badges**
- Win card: “Your latest win: Week of care” / “4 days of showing up for your buddies.”

Rows:

| Row | Subtitle |
| --- | --- |
| My Wishlist | Plants you are ready to grow |
| Care reminders | Daily at h:mm AM/PM |
| Settings & Preferences | Manage look and care defaults |
| Location & spaces | current place name |
| Account & privacy | Manage sign-in and preferences |
| Help & feedback | We are here to help you grow |

### Wishlist
Empty: “Your Wishlist is empty” + **Explore Plants** + a bookmark tip. Cards: Indoor/Outdoor Plant, **View Plant**.

### Care reminders
- Daily Reminder toggle
- Reminder Time picker
- Types: **Watering** / **Fertilizing** / **General Plant Care**
- Local notifications (alert, sound, badge)

### Settings
CARE:
- Haptic feedback on actions
- Weekly garden digest (shown; not a live email yet)

TEXT SIZE: Small / Default / Large / Extra large.

PROFILE: display name. **Save preferences**.

### Location & spaces
Weather line, **Enter location manually**, YOUR SPACES (Living room / Bedroom / Balcony / Window), **Request location again**, **Save location**.

### Account
- Signed in: “Apple ID”
- Skipped: “Skipped for now”
- **Open privacy policy**, **Open terms**
- **Sign out**
- **Reset onboarding** (destructive)

### Help
“Tell us how Plant Habor could care better.” **Send feedback** → “Thanks — we have your note.” **Visit help pages**.

Current legal URLs in the app point at Apple’s generic Terms, Privacy, and Support pages. The website should host **Plant Habor’s own** terms and privacy and then be wired into the app.

---

## 15. Plant catalog (for a Plants page)

Indoor:

| Common | Scientific | Tags | Score | Summary |
| --- | --- | --- | --- | --- |
| Monstera | Swiss Cheese Plant | Bright indirect, Living room | 72 | A tropical plant with beautiful split leaves that thrives in bright, indirect light. |
| Snake Plant | Sansevieria trifasciata | Low – bright, Bedroom | 92 | Loves Chennai heat, needs less water. |
| Peace Lily | Spathiphyllum wallisii | Shade, Bedroom | 70 | Elegant white blooms and a great humidity booster. |
| Money Plant | Pothos / Epipremnum aureum | Low Light, Living room | 68 | A tropical plant with beautiful split leaves that thrives in bright, indirect light. |
| Areca Palm | Dypsis lutescens | Bright indirect, Living room | 88 | Lush, airy fronds for humid rooms. |
| Cactus | Cactaceae / Opuntia | Full sun, Succulent, Balcony | 90 | A drought-loving succulent. Water rarely, keep in bright sun, and let the soil dry fully. |

Outdoor / sun:

| Common | Scientific | Tags | Score | Summary |
| --- | --- | --- | --- | --- |
| Aloe Vera | Aloe barbadensis | Full sun, Balcony | 85 | Sun-lover, soothing gel, easy care. |
| Baby Olive | Olea europaea | Full sun, Balcony | 66 | Mediterranean charm for a sunny balcony. |
| Hibiscus | Hibiscus rosa-sinensis | Direct sun, Terrace | 79 | Big tropical blooms, loves warmth. |

Purposes on each plant (for filters): air quality, edible, decorative, flowering.

Server-side care-profile starters (used by the watering engine, not all shown in the catalog UI): Money Plant, Snake Plant, Aloe, Peace Lily, **Tulsi**, ZZ, Rubber Plant, Cactus, Spider Plant.

---

## 16. Daily care engine (what Home is actually doing)

The API builds a per-plant day plan.

**Water** — species min/max days × season (flipped south of the equator) × weather (temp, humidity, rain; outdoor full factor, indoor 30%) × light × pot size × pot material × plant size × what it learned from snoozes and early/late waters. Soil-check prompt when the species wants “top soil dry” or “fully dry”.

**Fertilise** — growing season March–September (shifted in the southern hemisphere), default interval 30 days.

**Rotate** — only if the species `leans_to_light`, about every 30 days.

**Move** — compare species light need vs the room: low / medium / bright indirect / direct sun. Reasons: low light, too much sun, too hot, too cold (temps only outdoors). 21-day cooldown. Suggests a better space when it can.

Priority on the card: water → move → fertilise → rotate.

Default pot assumed from Home: **medium**, **plastic**, plant size **medium**.

Weather for tasks: Open-Meteo 7-day forecast.

---

## 17. Privacy, permissions, on-device vs cloud

### What stays on the phone
- Garden plants (SwiftData)
- Profile, text size, reminders
- Fertiliser batches and notes
- Recent diagnoses
- Camera detect + diagnose (Core ML)
- Local recovery plan and Better/Same/Worse check-in
- Weather cache, today’s-care cache

### What can leave the phone
- Today’s task generate/complete (Plant Doctor API)
- Optional diagnosis history fetch
- Optional PlantNet identify (only if a PlantNet key is configured on the server)
- Optional Sign in with Apple → Supabase
- Open-Meteo weather (no API key)
- Location (when allowed) to tailor weather and plant matches

### Permission strings (use on a Privacy page)

| Permission | Why Plant Habor asks |
| --- | --- |
| Camera | Photograph plants for onboarding and Plant Doctor diagnosis. |
| Photo library | Choose plant photos for diagnosis and onboarding. |
| Photo library add | Save recovery timeline photos only when you ask. |
| Location when in use | Tailor plant recommendations and local weather care tips. |
| Microphone | Add a voice note when describing plant symptoms. |
| Speech recognition | Convert that voice note into text. |
| Local network | Reach Plant Doctor on your Mac during development. |
| Notifications | Watering, fertilising, and general plant-care reminders, plus new Home tasks. |

Privacy manifest: **no tracking**. UserDefaults, file timestamp, and disk-space APIs are declared. Collected data types list is empty.

Anonymous mode: **Skip for now** still completes onboarding. Doctor API accepts anonymous calls when `ALLOW_ANONYMOUS=true`.

---

## 18. Companion backend (Sprout Plant Doctor API 1.1.0)

Run with `uvicorn app.main:app` on port **8000**. Docs at `/docs`.

The iOS **simulator** always uses `http://127.0.0.1:8000`. A **physical iPhone** uses `API_BASE_URL` in Info.plist (LAN IP, e.g. `http://10.47.59.14:8000`).

### Public routes a website might mention

| Method | Path | Role |
| --- | --- | --- |
| GET | `/` | `{ service: sprout-doctor }` |
| GET | `/health` | Model loaded, 38 classes |
| POST | `/v1/doctor/detect` | Photo → species + box |
| POST | `/v1/doctor/diagnose` | Photo + notes → issue, steps |
| POST | `/v1/doctor/recovery` | Start a  plan from a diagnosis |
| GET | `/v1/doctor/recovery/{id}` | |
| POST | `/v1/doctor/recovery/{id}/checkin` | Follow-up photo |
| GET | `/v1/doctor/history` | |
| POST | `/v1/plants/identify` | Optional Pl@ntNet |
| POST | `/tasks/generate` | Build today’s care |
| GET | `/tasks/today` | |
| POST | `/tasks/{id}/complete` | |
| POST | `/tasks/{id}/snooze` | |
| POST | `/plants/{id}/move` | |
| POST | `/spaces/{id}/light` | |

Server diagnose uses the same 38-class `disease.pt` (threshold 0.60). Sourced cure steps come from extension factsheets (TNAU, NC State, University of Kentucky, USDA/NIFA, Crop Protection Network) and are only attached when a row has a **licence and source URL**.

Protocol length examples: powdery mildew 7 days, black rot 14, esca 21, citrus greening 30.

The live iOS camera path **does not wait** for these server routes. They exist for history, tasks, and a future signed-in cloud.

---

## 19. Empty, error, and success copy (for UI kits / microcopy)

| Situation | Copy |
| --- | --- |
| Local storage failed | Plant Habor could not open local storage on this device. |
| Loading | Growing something useful… |
| Generic error | We hit a snag |
| Offline / timeout | Network error family: offline, timeout, server, sign in again, could not read response |
| No photo | Please add a photo before we can diagnose. |
| Unsure plan | Not sure yet. Take a clearer photo before starting a plan. |
| Diagnoses failed | Your diagnoses could not be loaded. |
| Feedback sent | Thanks — we have your note. |
| Batch saved | Your preparation has been saved to Active Batches. |

---

## 20. Suggested website information architecture

Use this as the sitemap. Every page below has enough content in this file to fill it.

1. **Home** — pitch, lime hero, three pillars, App Store CTA, mascot.
2. **Daily Care** — streak, weather, water / move / feed / rotate, soil check.
3. **Garden** — rooms, Healthy / Attention, plant detail, add-plant, catalog.
4. **Plant Doctor** — on-device 38-class model, camera flow, recovery, honesty about lab vs phone photos.
5. **Organic Fertilizer** — ingredients, four explore recipes, custom blend, batches.
6. **Plants** — the nine catalog plants with summaries and tags.
7. **How it works** — onboarding paths (Set Plants vs Onboard Plants), on-device vs API.
8. **Privacy** — permissions table, no tracking, what stays on device.
9. **Download / Get started** — iOS 27, Sign in with Apple or skip.
10. **For developers / docs** — link to `README.md` (backend start, Core ML export). Optional `/docs` screenshot of the API.

### Screenshot shot list
Welcome · Features carousel (3) · Location · Proceed choice · Recommended plants · Onboard camera · Home with streak + daily care · Garden list · Plant detail · Doctor hub · Camera · Detected · Diagnosis result · Recovery plan · Fertiliser hub · Ingredient picker · Recipe carousel · Profile.

---

## 21. Tech snapshot (About / Engineering page)

| Layer | Stack |
| --- | --- |
| App | SwiftUI, Swift 6, SwiftData, Vision + Core ML |
| Auth | Sign in with Apple, optional Supabase JWT |
| On-device ML | PlantDetector + PlantDiseaseClassifier (PlantVillage MobileNetV3 Small, 38 classes) |
| Tasks API | FastAPI **Sprout Plant Doctor API 1.1.0**, PyTorch `disease.pt` |
| Weather | Open-Meteo |
| Optional ID | Pl@ntNet |
| Optional DB | Supabase Postgres (`001_init.sql`, `002_task_engine.sql`) |
| Training data | PlantVillage color subset, CC BY-SA 3.0 |

---

## 22. Honest limitations (do not hide these on the site)

- Disease net was trained on **plain-background lab leaves**, not a cluttered room. Unsure results are a feature.
- Both Core ML files currently share the **same 38-class disease weights**; houseplant names also come from aliases and the catalog, not a separate species net (`species.pt` is not in the app).
- iOS camera diagnose is **local**; server recovery/history is optional and in-memory unless Supabase is configured.
- Fertiliser **Active Batches** are local; they are cleared when the fertiliser store launches in the current build.
- Settings “Weekly garden digest” is UI only.
- Terms / Privacy in the app currently open Apple’s pages, not Plant Habor-specific legal.
- Default profile placeholders **Rajni** / **rajni@example.com** appear only if name/email were never set — the website should not treat those as a real user.
- `api.main` is a **legacy** doctor server on the same port; the live app expects `app.main`.

---

## 23. Product one-paragraph (ready to paste)

Plant Habor is an iOS garden companion for indoor jungles, balconies, and terraces. It learns your name and rooms, recommends plants for air quality, food, décor, or flowers, and builds a daily care list from local weather — water, move, feed, or give a quarter turn. Point Plant Doctor at a leaf and the iPhone classifies it on-device against 38 PlantVillage diseases, then walks a recovery week with Better / Same / Worse check-ins. In Fertiliser, banana peels, eggshells, tea leaves, and dry leaves become guided organic recipes and custom kitchen blends. Sign in with Apple or skip; your garden lives on the device, with an optional Plant Doctor API for today’s tasks.
