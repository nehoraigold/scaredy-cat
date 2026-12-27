# Exact values: bottom bars

For #200. Taken from [`source/Main.dc.html`](source/Main.dc.html). CSS px = Flutter dp. Colors are `#RRGGBB` at an opacity.

## Layout

- Bars are inset **16** from each side (not `screenEdge`, 20), with a **10** gap between the now-playing bar and the tab bar, and between the tab bar and the round button.
- The bottom edge of the bars is **26** above the screen edge on an iPhone with a 34 home indicator: on iOS use `padding.bottom - 8`. On Android stay clear of the full system inset. Never less than 12. Above the keyboard, keep the current gap.
- **Fade behind the bars:** full width, 200 high from the screen's bottom edge, over the content and under the bars, `#08060C` at 0% (top) to 78% (bottom). It ignores touches.

## Glass

| | Plain (tab bar, round buttons, search field) | Accent (now-playing) |
|---|---|---|
| Fill, top to bottom | `#5C308E` 52% to `#201133` 66% | `#8038E4` 52% to `#4A1C8E` 68% |
| Border, 1 wide | `#FFFFFF` 14% | `#D4B5F7` 34% |

Both also have:
- **Backdrop:** blur sigma 20, **then** saturation 180%. In Flutter: `ImageFilter.compose(outer: <saturation ColorFilter.matrix>, inner: ImageFilter.blur(...))`.
- **Top highlight:** a 1 px line inside the top edge that follows the corners, `#FFFFFF` 20%.
- **Shadow:** black 45%, offset (0, 10), CSS blur 28 (sigma 14; `BoxShadow.blurRadius` of about 23.4). Use `BlurStyle.outer`: CSS doesn't paint a shadow under the box, but Flutter does by default, which darkens see-through glass.

## Line heights

Measured from the mockup. In Flutter, `height` = line height ÷ font size, so these styles don't inherit Material's 1.43.

| Text | Font size | Line height |
|---|---|---|
| Tab label, both weights | 12 | 15 |
| Now-playing label | 13 | 16 |
| Now-playing title | 16 | 18 |
| Search text and hint | 18 | 21 |

## Tab bar

- 64 high, radius 32, padding 4 inside the border. The three tabs share the width equally.
- Each tab: a 24 icon box over the label, gap 2, centered. The selected tab's whole cell is filled with `#D4B5F7` 17%, radius 28.
- Label: system font, 12, letter spacing 0. Selected: weight 700, `#E3CCFB`. Others: weight 500, `#EBE4F2`. The icon has its label's color.

Stock `NavigationBar` can't put the pill around the icon and label, so this needs its own widget.

## Icons

Draw these paths, not Material icons. All have a 24×24 view box, shown at 24, with round caps and joins.

| Icon | Style | Path |
|---|---|---|
| Movies | filled | `M4 9.5h16V18a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z` and `M4 8l1-3.6 3 .1L6.8 8zM8.8 8L10 4.5h3.2L12 8zM14 8l1.2-3.5H18A2 2 0 0 1 20 6.5V8z` |
| Settings | stroke 1.9 | `M4 7h8M18 7h2M4 17h2M12 17h8`, circles (15, 7) r 2.6 and (9, 17) r 2.6 |
| About | stroke 1.9 | circle (12, 12) r 8.5, `M12 11v5M12 8v.1` |
| Search | stroke 2.2 | circle (10.5, 10.5) r 6.5, `M15.5 15.5L20.5 20.5` |
| Close | stroke 2.2 | `M6 6l12 12M18 6L6 18` |

Movies uses the same filled icon whether or not it is selected.

## Round button and search field

- Button: 64×64, radius 32, icon `#FFFFFF`.
- Search field: 64 high, radius 32, horizontal padding 20, icon `#FFFFFF`, gap 12, text system font 18 / 400 / `#FFFFFF`, letter spacing 0. The hint isn't drawn; keep today's muted color.

## Now-playing bar

- At least 58 high, radius 29. Padding: left 12, right 20, vertical 6. Gap 12 between ring, text and time.
- **Ring:** 36×36, radius 15 to the middle of a 4 wide stroke. Track `#EBDBF9` 24%, progress `#EBDBF9`, round caps, clockwise from the top.
- **Label:** system font 13 / 400 / `#EBDBF9`, sentence case ("Next warning in"), letter spacing 0. Gap 1 to the title.
- **Title:** system font 16 / 600 / `#FFFFFF`, letter spacing 0.
- **Time:** Bricolage Grotesque 26 / 700 / `#FFFFFF`, letter spacing 0, tabular figures. Imminent stays `error` (`#FF8A8A`). It's the one text on glass allowed below 4.5:1: it must reach **3.6:1** over the brightest blurred content (it reaches 3.65:1), per the owner.
