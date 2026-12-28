# Design System: Lazy Games — Monolith Precision

## 1. Visual Theme & Atmosphere
- **Product:** Lazy Games — a cross-platform Flutter suite of 13 quick mind and board games playable solo, pass-and-play, over local Wi-Fi, or online.
- **Character:** Precision-engineered, tactile, calm, quietly futuristic.
- **World:** Machined anodized aluminum, matte ceramic keycaps, frosted mineral glass, and aerospace instrument readouts — low-glare studio hardware built for long, focused play sessions.
- **Density:** Daily App Balanced (5/10) on the game catalog; Instrument Crisp (7/10) inside active boards.
- **Variance:** Offset Asymmetric (6/10) on home header & featured hero slot; disciplined grid rhythm on game catalog and boards.
- **Motion:** Restrained Fluid (5/10) — tactile press scale (0.97), calm easing (`cubic-bezier(0.22, 1, 0.36, 1)`), subtle matte skeleton sweep, smooth determinate progress bars. Zero bouncing, pulsing, or neon glow loops.
- **Signature Detail:** Precision hairline coordinate dividers and tabular monospace telemetry (`JetBrains Mono`) for moves, timers, room codes, progress ratios (`12/81`), and live turn status.

## 2. Color Palette & Roles
**Zero neon. Zero purple/cyan gradients. Zero pure black (`#000000`). Single muted accent (< 70% saturation).**

### Neutral Ramp (Monolith Obsidian Slate)
- **Obsidian Canvas** (`#0E1012`) — Primary scaffold background across splash, home, lobbies, and games.
- **Graphite Panel** (`#14171B`) — Top app bars, bottom sheets, modal surfaces, and board outer frames.
- **Anodized Card** (`#1A1E23`) — Default game cards, difficulty selector containers, and list rows.
- **Elevated Slate** (`#22272E`) — Hover/pressed surfaces, active segmented tabs, keycaps, and empty board cells.
- **Hairline Border** (`#2A3038` / `rgba(232,236,240,0.08)`) — Quiet 1px structural borders and dividers.
- **Strong Rim** (`#3A424D` / `rgba(232,236,240,0.16)`) — Active/selected cell borders, focused inputs, and card rim highlights.

### Text Roles (WCAG AA >= 4.5:1 verified)
- **Ceramic Primary** (`#ECEEF0`) — Headlines, active values, primary button fill (with `#0E1012` ink).
- **Brushed Pewter** (`#9BA3AC`) — Descriptions, subtitles, unselected tab labels, secondary icons.
- **Slate Ash** (`#767F8A`) — Monospace metadata, category micro-labels, counters, empty-state hints.

### Singular Accent & Semantic Roles
- **Signal Amber** (`#D9823B`) — Single restrained accent (HSL 27°, S 68%, L 54%). Used sparingly for active progress bars, active turn indicators, selected board cell ring, and key telemetry figures. Text on top uses Obsidian Canvas (`#0E1012`).
- **Toned Sage** (`#5FA882`) — Semantic success / solved state / online connected dot.
- **Toned Rust** (`#C95B55`) — Semantic conflict / mine / invalid move / error feedback.
- **Toned Ochre** (`#D49A4A`) — Semantic warning / pending request.
- **Player A / Player B (2-player boards):** Ceramic Ice (`#E6EAEE`) vs Signal Amber (`#D9823B`) — high contrast, colorblind-safe, zero neon.
- **Patchable Piece Set (Matte Industrial Tones):** Slate Blue (`#5D82A0`), Signal Amber (`#D9823B`), Toned Sage (`#5FA882`), Dusty Terracotta (`#C26D5E`), Steel Teal (`#529294`), Warm Sand (`#B99B6B`), Muted Mauve (`#8B7391`), Cool Pewter (`#7B8894`).

## 3. Typography Rules
- **Display & Headings:** `Space Grotesk` — geometric, architectural, futuristic without sci-fi gimmickry. Weights `500`–`600` (no 800–900 shouting, no negative tracking on small text).
  - Display Large: `36px` / `40px` (`w600`, `-0.025em`) — mobile `30px`.
  - Headline Medium: `20px` / `26px` (`w600`, `-0.015em`).
  - Title / Card Name: `16px` / `22px` (`w500`, `0em`).
- **Body & Controls:** `Plus Jakarta Sans` — clean, legible interface face.
  - Body Medium: `14px` / `20px` (`w400`, secondary pewter color).
  - Button Label: `14px` / `18px` (`w500`, sentence case — never all-caps shouting).
- **Mono / Telemetry:** `JetBrains Mono` with `tabular-nums` — scores, move counters, timers, room codes (`ABCD12`), IP addresses, progress percentages (`42%`), board numbers where precision alignment matters.
  - Label Mono: `11px` / `14px` (`w500`, `+0.02em`, sentence case or numeric).
- **Banned:** `Orbitron`, `Caveat`, `Inter`, italic emphasis, neon text shadows, uppercase wide-tracked labels.

## 4. Component Stylings
- **Buttons:** Flat solid Ceramic Primary (`#ECEEF0`) with `#0E1012` ink for primary CTAs; Hairline Outline (`#1A1E23` fill, `1px #3A424D` border, `#ECEEF0` text) for secondary actions. Corner radius `12px`. Tactile scale `0.97` on press (80ms). No shimmer sweeps, no outer glows.
- **Cards (Game Grid):** Matte Anodized Card (`#1A1E23`), `1px` Hairline Border (`#2A3038`), corner radius `16px`, internal padding `16px`. Top row holds category micro-label (sentence case, muted mono) and mode indicator dot (Solo / Local / Online). Center hosts a crisp geometric board preview crafted in real matte surfaces and vector icons. Zero diagonal ribbons, zero glow shadows.
- **Segmented Filters:** Single hairline rail holding compact chips (`All`, `Puzzle`, `Logic`, `Classic`, `Strategy`) with radius `10px`. Active chip uses Elevated Slate (`#22272E`) fill + `1px` Signal Amber bottom tick or Strong Rim.
- **Skeleton Loaders (`AppSkeleton`):** Layout-matched matte placeholder geometry (`#1A1E23` base with subtle horizontal luminance sweep to `#23282F` over 1400ms linear). Replaces all generic circular spinners and Lottie loaders during:
  - Sudoku (9×9 cell skeleton + keypad skeleton)
  - Mini Zudoku (4×4 cell skeleton + keypad skeleton)
  - Minesweeper (grid cell skeleton + toolbar skeleton)
  - Word Search (letter grid skeleton + word chip skeletons)
  - Sliding Puzzle (4×4 tile skeleton)
  - Online Lobby (phase check & room connection skeletons)
  - Home Grid (card skeleton widget ready for async states)
- **Progress Bars (`AppProgressBar`):** Crisp `3px`–`4px` height flat track (`#22272E`), rounded `2px` ends, Signal Amber (`#D9823B`) or Toned Sage (`#5FA882`) fill animated smoothly via `TweenAnimationBuilder`. Used in:
  - Splash screen boot sequence (determinate loading steps: audio, backend, config)
  - Sudoku / Mini Zudoku (filled cells / 81 or 16)
  - Word Search (found words / total words)
  - Minesweeper (safe cells cleared / total safe cells)
  - Zip (path cells covered / total cells)
  - Tango (filled cells / total cells)
  - Patchable (placed pieces / total pieces)
  - Sliding Puzzle (tiles in target slot / 15)
  - Memory Match (matched pairs / total pairs)
  - 2048 (progress toward 2048 tile on log₂ scale)
  - Online & LAN Lobby (indeterminate sleek linear scan bar while searching/waiting for opponent or loading ad)
- **Snackbars / Toasts:** Matte Graphite Panel (`#14171B`) with `1px` semantic hairline border (Sage / Amber / Rust) and crisp status icon — never pink-filled backgrounds.
- **Dialogs & Bottom Sheets:** Matte Graphite Panel (`#14171B`), `1px` Hairline Border, radius `20px`, backdrop dim `rgba(8,9,11,0.72)` (no violet tint, minimal 8px blur max for performance).
- **Icons:** Single consistent outlined set (Material Symbols / Material rounded outlined), 18–20px in controls, secondary/muted color roles. Zero emojis anywhere in UI chrome or Tango board (custom vector Sun/Moon glyphs and clean Memory Match vector icons).

## 5. Layout Principles
- Strict `4px` spacing grid everywhere (`4, 8, 12, 16, 20, 24, 32`).
- Nested radius discipline: outer `16px` card → inner `8px`–`10px` board preview; outer `20px` sheet → inner `12px` buttons.
- Home Screen: Asymmetric precision header (wordmark + tagline + compact live game count telemetry on right), horizontal filter rail, responsive grid (2 columns compact mobile, 3 columns desktop max-width `960px` centered). Quiet footer line. No bouncing scroll indicator arrow.
- Game Shell: Sleek flat `56px` header (`1px` bottom hairline), compact network/mode status strip when connected, structured Telemetry + Progress Bar row above the board, centered square board container (max `500px`), compact controls below.

## 6. Anti-Patterns (Strictly Banned)
- No neon colors (`#00EEFC`, `#7000FF`, `#FF006B`, `#FF9500`, `#00FF66`)
- No drifting background blobs (`LiquidGlassBackground` replaced with ultra-clean matte surface + subtle static precision dot-grid)
- No glowing `BoxShadow` halos or `MaskFilter.blur` neon strokes
- No text shadows on headers or win states
- No `Orbitron`, `Caveat`, or cursive/gamer fonts
- No emojis in UI labels, descriptions, win titles, Tango cells, or Memory Match cards
- No circular spinners (`CircularProgressIndicator`, `CupertinoActivityIndicator`) where a skeleton loader or linear progress bar belongs
- No marquee chasing borders (`AnimatedNeonContainer`), bouncing arrows, or looping shimmer button sweeps
- No violet-tinted modal barriers (`0xFF1F1145`)
