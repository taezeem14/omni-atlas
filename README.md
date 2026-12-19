# OmniAtlas

**OmniAtlas** is an offline-first, open-source, all-subject interactive learning and reference Android app built with **Flutter (Dart)**.

> **Core UX — "One Go, One Place":** Every subject opens an interactive visual canvas. Tap any organ, element, formula, concept, or historical milestone to open a unified **One-Go Topic Sheet** containing a TL;DR, 3-level depth toggle (`ELI5` / `NCERT` / `Deep Dive`), native offline LaTeX equations, step-by-step flows, quick facts, common mistakes/disorders, cross-subject links, offline Text-to-Speech, and quick-fire MCQs.

---

## Features

- **100% Offline-First**: All structured educational datasets (`assets/data/*.json`) and vector diagrams (`assets/svg/*.svg`) are bundled locally for instant 0ms lookup with zero network dependency.
- **Universal One-Go Topic Sheet**:
  - Sticky header with subject badge, bookmark toggle, and offline Text-to-Speech (`flutter_tts`).
  - Segmented depth switcher (`ELI5` | `NCERT` | `Deep Dive`) with smooth animated cross-fade.
  - Native offline LaTeX equation rendering (`flutter_math_fork`).
  - Cross-subject connected topic strip (e.g., jumping directly from *Heart* → *Pressure & Pascal's Law* → *Oxidation & Reduction*).
  - Interactive quick-fire MCQ quiz card with instant feedback, haptics, and persistent progress.
- **Interactive Subject Canvases**:
  - **Biology**: Pinch-to-zoom anatomical silhouette (`human_body.svg`) with hotspot overlays for Brain, Heart, Lungs, Liver, Stomach, and Kidneys, filterable by organ system.
  - **Chemistry**: Interactive Periodic Table covering elements H–Ca (1–20) with category filtering plus core reaction concepts (Acids & Bases, Oxidation & Reduction, Chemical Bonding).
  - **Physics**: Formula & concept hub with native LaTeX equations (Laws of Motion, Ohm's Law, Optics & Refraction, Pressure, Gravitation, Work & Energy).
  - **Math**: Formula & identity hub (Trigonometry Identities, Quadratic Formula, Area & Volume, Pythagoras Theorem, Exponents & Logarithms, Arithmetic Progressions).
  - **Humanities & Timeline**: Vertical interactive timeline spanning key historical eras and scientific milestones.
  - **CS & Languages**: Foundational algorithms, binary logic, data structures, networking, syntax, and rhetoric.
- **Global Instant Search (`⌘K` mobile style)**: Fuzzy full-text search across titles, subtitles, TL;DRs, formulas, and tags across all subjects.
- **Dark Monochromatic Material 3 Design**: High-contrast `#09090B` canvas, `#121216` elevated cards, `#27272A` hairline borders, `#FAFAFA` typography with `tabular-nums`, and a restrained `#8B5CF6` electric violet accent.

---

## Architecture

Feature-first clean architecture with Riverpod state management:

```text
lib/
├── main.dart
├── core/
│   ├── theme/          # Dark monochromatic Material 3 tokens & theme
│   ├── models/         # Immutable typed models (TopicItem, McqQuestion, DepthLevels)
│   ├── data/           # Cached JSON repository + fuzzy search + cross-link resolver
│   ├── state/          # Riverpod providers (bookmarks, MCQ progress, depth preference)
│   ├── services/       # Offline Text-to-Speech controller
│   └── widgets/        # Universal OneGoSheet, LaTeX block, badges, icon resolver
└── features/
    ├── home/           # Hub grid, streak/mastery counter, global search sheet
    ├── biology/        # Interactive SVG body canvas + system layer filters
    ├── chemistry/      # Interactive periodic table (H–Ca) + core concepts
    ├── stem/           # Physics & Math LaTeX formula hubs
    └── humanities/     # Vertical interactive timeline + CS & Languages canvas
assets/
├── data/               # Offline educational JSON datasets
└── svg/                # Minimal geometric vector diagrams
```

---

## Download Release APK (GitHub Actions CI/CD)

All Android APK builds run in the cloud via [GitHub Actions](.github/workflows/build_apk.yml) — no local Gradle setup required:

1. Open the **Actions** tab on GitHub and select the latest **Build Release APK** run on `main`.
2. Scroll to **Artifacts** and download `omni-atlas-release-apks`.
3. Extract and install the APK matching your device architecture (most modern Android phones use `app-arm64-v8a-release.apk`).
4. For tagged releases (`v*`), split APKs are attached directly to the **Releases** page.

---

## Local Verification (Lightweight)

```bash
flutter pub get
flutter analyze
flutter test
```

*(Note: Android release compilation is offloaded to GitHub Actions.)*

---

## License

MIT — open source for learners and educators everywhere.
