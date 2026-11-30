<p align="center">
  <img src="docs/icon.png" width="128" height="128" alt="Selecta app icon">
</p>

# 📸 Selecta

> 🖥️ A separate macOS version lives at [SelectaMac](https://github.com/JocularBiscuit/SelectaMac) (its own project, no sync between the two).

A fast photo-culling app for iPhone, in the spirit of Adobe Bridge and Photo Mechanic. Gather shots from your **Photos library** or straight off an **SD card**, rate and flag them at speed, put the keepers in posting order, and hand the untouched originals on to Lightroom, Photos or a share sheet.

> **Selecta never modifies, re-encodes or deletes your originals.** Exports are byte-for-byte copies with their original filenames, and nothing is ever silently overwritten.

## What it does

- 🗂️ **Projects.** A project collects the shots you pick for one job: a trip, a shoot, a post. Rename it, sort the overview (recently opened, newest, oldest, name, most photos). Names are unique.
- 📥 **Two sources.** Browse any Photos album in place (nothing is copied), or open an SD card or folder. RAW+JPEG pairs (`DSC01234.ARW` + `DSC01234.JPG`) show as one shot.
- 👉 **Swipe to select.** While picking, swipe sideways across photos to select a run of them, like in Photos. Albums open newest-added first (Recently Added), or switch to Date Taken.
- 🔎 **RAW filter that scales.** In big albums like Recents, the RAW / Normal filter checks the whole album in batches in the background. Results fill in as they're found and are remembered.
- ➖ **Remove from a project.** Select photos → ⋯ → Remove from Project, or ⋯ in the photo view. Only the project forgets them; the photos stay in Photos or on the card.
- ⭐ **Cull at speed.** 0–5 stars, pick / reject flags, Lightroom color labels. Swipe up for +1 star, down to reject, sideways to move on. Undo is always one tap away. Tabs split the project into All, Picks, Not Picks and Rejects.
- 👆 **Hold to preview.** Press and hold a thumbnail for a large preview; pinch to zoom into it. It stays open while your finger moves and closes when you let go.
- 🔢 **Posting order.** Tap the 1-2-3 button in a project, then tap photos in the order you'll post them: 1, 2, 3… Tap one again to take it out (the rest close up), or undo the last number. Sort the grid by **Number** to see the run in order.
- 🧩 **Arrange.** Lay the numbered photos out as a **Grid** or a **List**. In the grid, hold a photo and drag it between two others to slot it in; in the list, drag ≡. ⊖ takes a photo out of the order and the rest move up.
- ▶️ **Preview.** Rehearse the order before you post: **Story** (tap through, progress bars, auto-advance, hold to pause), **Post** (a swipeable carousel in 4:5, 1:1 or original crop) or **Grid** (your profile after posting, last one top-left). Nothing is posted.
- 📲 **Share in order.** Hands the numbered photos to the share sheet in posting order. Exact numbers can still be set from Select or the photo view (# menu: Set Number, Clear, Close Gaps); taking a used number pushes the older photo, and the run right after it, one later.
- 🗺️ **Maps.** Geotagged shots show their spot in Details. Each project has a map of its photos (it follows the current tab and filters), and the projects screen has one map of everything, color-coded by project with chips to show or hide each one. Both maps have a filter row right on the map: All / Picks / Not Picks / Rejects / Numbered, plus a minimum star rating. Tap a pin to jump to that shot or project.
- 📤 **Out the door.** Export originals (RAW, JPEG or both) with XMP sidecars for Lightroom, share them, or create a Photos album from a selection.
- 🔒 **Stays on your phone.** No accounts and no servers. The only network use is Apple's map tiles when you open a map.

### The screens

```
 Projects                    Project grid                Photo view
┌─────────────────────────┐ ┌─────────────────────────┐ ┌─────────────────────────┐
│ (?)(⇅)   SELECTA    (+) │ │ ‹ (…)  Summer Trip  Sel │ │ ⌄  ✓    ◎map  ↶  ▥  ⓘ … │
├─────────────────────────┤ │ All Picks Not Picks 123◎│ │ IMG_0111.HEIC  30.03.18 │
│ ┌────────┐ ┌────────┐   │ │ ★ Rating  ⚑ Flag  ◇ …   │ │ 3 of 40  RAW            │
│ │ ▣ ▣    │ │ ▣ ▣    │   │ ├─────────────────────────┤ │ ƒ/2.4 · 1/209 s · ISO 16│
│ │ ▣ ▣    │ │ ▣      │   │ │ ▣  ▣  ▣  ▣              │ │ iPhone 13 · 4032×3024   │
│ └────────┘ └────────┘   │ │ ①  ▣  ②  ▣  ← post order│ │    ┌───────────────┐    │
│ Summer Trip City Walk   │ │ ▣  ▣  ▣  ▣              │ │    │     photo     │    │
│ 40 photos   12 photos   │ │                         │ │    └───────────────┘    │
│                         │ │ hold   = big preview    │ │ ⚑ Pick ⊗ Reject ☆☆☆☆☆   │
│ ⇅ sort · … rename/delete│ │ pinch  = thumbnail size │ │ ▣ ▣ ▣ ▣  filmstrip      │
└─────────────────────────┘ └─────────────────────────┘ └─────────────────────────┘

 Arrange                     Preview                     Map
┌─────────────────────────┐ ┌─────────────────────────┐ ┌─────────────────────────┐
│ Clear All  Order   Done │ │ ━━━━ ━━━━ ──── ────     │ │ ‹      Summer Trip      │
│ [ Grid | List ]         │ │ Summer Trip    2 of 4   │ │ All Picks Rejects  ★≥3  │
├─────────────────────────┤ │    ┌───────────────┐    │ ├─────────────────────────┤
│ ①⊖ ②⊖ ③⊖                │ │    │               │    │ │     ·  ●      ·         │
│ ④⊖ ⑤⊖ ⑥⊖                │ │    │     photo     │    │ │        ●  ●             │
│                         │ │    │               │    │ │  ·         ●            │
│ hold + drag between two │ │    └───────────────┘    │ │                         │
│ ⊖ = take out of order   │ │ tap = next · hold=pause │ │ tap a pin = open photo  │
├─────────────────────────┤ ├─────────────────────────┤ ├─────────────────────────┤
│ ▶ Preview  ⇪ Share 6 ↗  │ │ [Story|Post|Grid]  Done │ │ ◎ follows tab + filters │
└─────────────────────────┘ └─────────────────────────┘ └─────────────────────────┘
```

### Feature map

```mermaid
mindmap
  root((Selecta))
    Projects
      Rename, unique names
      Sort overview
      Photo count and collage
      Remove photos from a project
    Sources
      Photos albums in place
      Recently Added or Date Taken
      SD card or folder
      RAW filter, batch scan
      Photos and Videos filters
    Culling
      Stars, flags, color labels
      Swipe gestures and undo
      Hold to preview with zoom
      Swipe to select many
      Picks, Not Picks, Rejects tabs
    Photo view
      Info box with camera and resolution
      Details with location map
      RGB histogram
      Video playback with sound
    Posting order
      Tap to number 1, 2, 3
      Arrange as grid or list
      Story, Post and Grid preview
      Share in order
      Collisions shift later
      Sort by Number
    Maps
      Project map
      All-projects map, color-coded
      Filter row and min stars
    Output
      Byte-for-byte export
      XMP sidecars for Lightroom
      Share sheet
      New Photos album
```

## How a project flows

```mermaid
flowchart LR
    A["New project"] --> B{"Add photos"}
    B -->|"Photos library"| C["Browse an album<br/>filter RAW / Normal,<br/>photos / videos"]
    B -->|"Card or folder"| D["Pick a folder<br/>RAW+JPEG paired"]
    C --> E["Tap or drag<br/>to select"]
    D --> E
    E --> F["Project grid"]
    F --> G["Cull<br/>stars, flags, labels"]
    G --> H["Picks / Not Picks /<br/>Rejects tabs"]
    H --> I["Number in<br/>posting order"]
    I --> P["Arrange and<br/>preview"]
    P --> J{"Hand off"}
    J -->|"Export"| K["Originals + XMP<br/>to Files / Lightroom"]
    J -->|"Share"| L["Share sheet<br/>in order"]
    J -->|"Album"| M["New Photos album"]
```

### Posting order, by example

Numbers live per project. Placing a photo on a number that's taken moves the older photo **one later**, along with everything directly after it. A gap stops the shift.

```
before:   A=1   B=2   C=3         E=5
place N at 2
after:    A=1   N=2   B=3   C=4   E=5      (B and C moved; the gap at 4 absorbed it)
```

## Where your data lives

| What | Where |
|---|---|
| 🖼️ Originals | Untouched, in place: in Photos or on the card / folder. Never moved, re-encoded or deleted; copied only when you export. |
| ⭐ Ratings, flags, labels | SwiftData on the phone. For card and folder photos, stars and color labels also go into `.xmp` sidecars next to the files (can be turned off in Settings). |
| 🔢 Posting order | Per project, in SwiftData. A photo can have a different number in each project. |
| 🗂️ Projects | SwiftData: membership, name, sort, last opened. Removing a photo only drops it from the project. |
| 📷 Photos library | Read only. Nothing is written into it, unless you choose Create Album or Export's add-to-album option. |

## How it's built

```mermaid
flowchart TB
    subgraph Views["SwiftUI views"]
      R["RootView<br/>project overview"]
      G["GridScreen<br/>grid, tabs, filters, peek"]
      L["LoupeScreen<br/>photo view, details"]
      M["PhotoMapView<br/>maps"]
      PO["PostOrderMenu + PostPreviewView<br/>arrange, preview"]
    end
    subgraph Model["Library (@Observable)"]
      LIB["items, filters, selection,<br/>ratings, undo, posting order"]
    end
    subgraph Storage["On device"]
      SD[("SwiftData<br/>ratings, projects, sessions")]
      XMP[("XMP sidecars<br/>on the card")]
      TC[("Thumbnail cache")]
    end
    subgraph Sources["Read in place"]
      PK["PhotoKit<br/>albums, RAW check, locations"]
      FS["Files / SD card<br/>security-scoped bookmarks"]
    end
    R --> LIB
    G --> LIB
    L --> LIB
    PO --> LIB
    M --> PK
    LIB <--> SD
    LIB --> XMP
    LIB --> PK
    LIB --> FS
    G --> TC
    MK["Apple MapKit tiles<br/>(only network use)"] -.-> M
```

```
Culler/
  App/            entry point, SwiftData container
  Models/         CardItem, ProjectRecord, sort and filter enums
  Services/       Library (state + logic), PhotoLibrarySource (PhotoKit),
                  ThumbnailStore (previews + EXIF/GPS), ExportManager, XMP,
                  ShareService, Histogram
  Views/          RootView, GridScreen, LoupeScreen, PhotoMapView,
                  FilterSortBar, PostOrderMenu (Arrange), PostPreviewView,
                  ExportSheet, ProjectsSheet, Settings
CullerTests/      106 unit tests: pairing, filters, posting order, projects, GPS, XMP
Scripts/          deploy-to-iphone.sh
project.yml       XcodeGen manifest (the .xcodeproj is generated)
```

## Build & install

You need a Mac with **full Xcode 15+** (the Command Line Tools alone can't build iOS apps), [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`), and an iPhone on **iOS 17 or newer**.

```bash
xcodegen generate        # makes Culler.xcodeproj from project.yml
open Culler.xcodeproj
```

In Xcode, pick your own **Team** under Signing & Capabilities (and your own bundle identifier in `project.yml` if you like), select your iPhone and press **⌘R**. Or, with the phone plugged in and unlocked:

```bash
./Scripts/deploy-to-iphone.sh
```

```mermaid
flowchart LR
    A["project.yml"] -->|"xcodegen generate"| B["Culler.xcodeproj"]
    B -->|"xcodebuild"| C["Culler.app"]
    C -->|"devicectl install"| D["iPhone"]
```

**Free Apple ID vs. paid program.** A free Apple ID works: installs expire after 7 days (just reinstall; your ratings and projects survive), and the first launch needs **Settings → General → VPN & Device Management → Trust**. The paid Developer Program makes installs last a year.

## Handing off to Lightroom

- **Lightroom Classic (Mac/PC):** export, then in Files open **On My iPhone → Selecta → Exports**, AirDrop the folder to your Mac and import it. Stars and color labels come in from the `.xmp` sidecars.
- **Lightroom mobile:** "Add from Files" on the export folder. Its sidecar support is patchy, so ratings may not show there.
- **Pick/reject flags** aren't part of standard XMP, so they stay in Selecta. Use them to choose what to export (the default "keepers" rule is ≥3★ or picked).

## Notes

- **Ratings are keyed to the card and base filename**, not full paths, so they survive replugging a card. XMP sidecars on the card restore them on any machine.
- **Locked or read-only cards:** sidecar writes are skipped and written at export time instead.
- **Maps** use Apple's map tiles, which need a connection. Offline, pins and coordinates still show on an empty grid. Nothing else leaves the phone.
- **Capture time** in the grid comes from file dates, so a card opens instantly. Details shows the true EXIF capture time.
