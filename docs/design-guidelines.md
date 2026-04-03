# Design Guidelines -- Pok-API

## Color Palette

### Base Colors
| Token | Hex | Usage |
|-------|-----|-------|
| `background` | `#F5F5F5` | List screen background |
| `surface` | `#FFFFFF` | Cards, detail screen, cells |
| `textPrimary` | `#1D1D1D` | Titles, Pokemon names |
| `textSecondary` | `#6B6B6B` | IDs, captions, labels |
| `textTertiary` | `#A0A0A0` | Placeholder text |
| `separator` | `#E8E8E8` | Dividers |
| `statBarBg` | `#E8E8E8` | Stat bar track |
| `favorite` | `#FF3B30` | Heart icon filled |

### Pokemon Type Colors (Official)
| Type | Hex | Text |
|------|-----|------|
| Normal | `#A8A77A` | White |
| Fire | `#EE8130` | White |
| Water | `#6390F0` | White |
| Electric | `#F7D02C` | Black |
| Grass | `#7AC74C` | White |
| Ice | `#96D9D6` | Black |
| Fighting | `#C22E28` | White |
| Poison | `#A33EA1` | White |
| Ground | `#E2BF65` | Black |
| Flying | `#A98FF3` | White |
| Psychic | `#F95587` | White |
| Bug | `#A6B91A` | White |
| Rock | `#B6A136` | White |
| Ghost | `#735797` | White |
| Dragon | `#6F35FC` | White |
| Dark | `#705746` | White |
| Steel | `#B7B7CE` | Black |
| Fairy | `#D685AD` | White |

## Typography (SF Pro -- System Font)

| Style | Weight | Size | Usage |
|-------|--------|------|-------|
| `largeTitle` | Bold | 34pt | Nav bar large title |
| `title1` | Bold | 28pt | Pokemon name (detail) |
| `title2` | Semibold | 22pt | Section headers |
| `title3` | Semibold | 18pt | Pokemon name (cell) |
| `headline` | Semibold | 17pt | Stat labels |
| `body` | Regular | 17pt | Description text |
| `subheadline` | Regular | 15pt | About values |
| `caption1` | Medium | 12pt | Pokemon ID, type badge text |
| `caption2` | Regular | 11pt | Supplementary info |

Line height: 1.3x font size. Letter spacing: default system.

## Spacing (8pt Grid)

| Token | Value | Usage |
|-------|-------|-------|
| `xs` | 4pt | Icon-to-text gaps |
| `sm` | 8pt | Intra-component padding |
| `md` | 12pt | Cell internal padding |
| `lg` | 16pt | Section spacing, screen margins |
| `xl` | 24pt | Between major sections |
| `xxl` | 32pt | Top/bottom safe area padding |

## Component Specs

### Pokemon List Cell (Grid -- 2 columns)
- **Width**: `(screenWidth - 16 - 12) / 2` (16pt margins + 12pt gap)
- **Aspect ratio**: ~1.2:1 (width : height)
- **Corner radius**: 16pt
- **Background**: `surface` with subtle shadow (opacity 0.08, blur 8, y-offset 2)
- **Image area**: Top 60% of cell, centered, 80x80pt sprite
- **Name**: `title3`, `textPrimary`, left-aligned, 12pt padding
- **ID**: `caption1`, `textSecondary`, "#001" format, right of name
- **Type badges**: Row below name, 8pt gap between badges

### Type Badge (Pill)
- **Height**: 22pt
- **Horizontal padding**: 10pt
- **Corner radius**: 11pt (full round)
- **Font**: `caption1`, white/black per type table
- **Background**: Type color from palette

### Stat Bar (Detail Screen)
- **Label width**: 56pt fixed (right-aligned)
- **Value width**: 36pt fixed
- **Bar height**: 6pt, corner radius 3pt
- **Bar max width**: fill remaining space
- **Bar fill**: Type's primary color
- **Bar track**: `statBarBg`
- **Max stat value**: 255 (for bar percentage)

### Detail Header
- **Image**: 200x200pt, centered, official artwork
- **Background tint**: Primary type color at 15% opacity behind image
- **Name**: `title1`, centered below image
- **ID**: `title2`, `textSecondary`, beside name

### Evolution Chain
- **Card size**: 80x100pt per stage
- **Image**: 60x60pt sprite
- **Arrow**: SF Symbol `chevron.right`, `textTertiary`, between cards
- **Scroll**: Horizontal, no paging

### Search Bar
- **Style**: iOS default `UISearchBar`, `.minimal` style
- **Placeholder**: "Search Pokemon"

### Type Filter Chips (Horizontal Scroll)
- **Height**: 32pt
- **Padding**: 12pt horizontal
- **Corner radius**: 16pt
- **Unselected**: `separator` background, `textSecondary` text
- **Selected**: Type color background, white text
- **Scroll area**: Below search bar, 8pt vertical padding

## Navigation
- `UINavigationController` with large titles on list screen
- Standard push transition to detail screen
- Detail nav bar: back button (auto) + heart icon (right bar button)

## Accessibility
- Dynamic Type support: all text scales with user preference
- Minimum touch target: 44x44pt
- VoiceOver labels on all interactive elements
- Sufficient color contrast on all type badges (verified above)
