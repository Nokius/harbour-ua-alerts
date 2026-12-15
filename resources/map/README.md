# Map data

`ukraine.svg` is the canonical map of the Ukrainian oblasts used by this
project. It is flat, has no gradients, no layers and no transforms, and every
region is exactly one `<path>` with a stable identity.

## Why not the Wikimedia file

The obvious starting point was
`Map_of_Ukraine_Oblasts_simple_4_colors.svg` from Wikimedia Commons. It is not
usable for per-region colouring:

* it contains four stacked copies of the same map (one per colour) inside
  separate groups;
* only 24 of the 26 oblasts carry an `id`; Donetsk is an unnamed `path58727`;
* the ids are inconsistent (`kharkiv_obl-9`, `ivano-frankivsk`,
  `chernihov_obl`, `crimea` …);
* paths inherit transforms and rely on Inkscape-specific structure.

Rewriting it by hand would mean re-identifying every shape. Instead the map is
generated from authoritative boundary data.

## Chain of custody

```
geoBoundaries UKR/ADM1 (GeoJSON, ODbL 1.0)
        │  tools/gen_svg.py
        ▼
resources/map/ukraine.svg          <- the asset in this directory
        │  tools/svg_to_qml.py
        ▼
qml/js/UkraineRegions.js           <- drawn by components/UkraineMap.qml
```

Regenerate:

```bash
# download once
curl -L -o /tmp/ukr.geojson \
  "https://www.geoboundaries.org/data/snapshots/1c423398df24ddf6e730b116567d2181c9782778d0459c3f3b76ca2f9f12b6bc/gbOpen/UKR/ADM1/geoBoundaries-UKR-ADM1.geojson"

python3 tools/gen_svg.py  /tmp/ukr.geojson     # -> resources/map/ukraine.svg
python3 tools/svg_to_qml.py                    # -> qml/js/UkraineRegions.js
```

`tools/gen_svg.py --split` additionally writes `regions/region-<uid>.svg`,
one file per region with the same `viewBox`, for renderers that prefer
stacked, individually tinted images.

## The SVG contract

* `viewBox="0 0 1000 681"`, `preserveAspectRatio="xMidYMid meet"`.
* 27 `<path>` elements inside `<g id="oblasts">`.
* Each path:

  | attribute | meaning |
  |---|---|
  | `id` | `region-<uid>` |
  | `data-uid` | alerts.in.ua region uid, `3`–`31` (no `6`, `7`) |
  | `data-name-en` | English name |
  | `data-name-uk` | Ukrainian name |
  | `d` | absolute `M`/`L`/`Z` only, no arcs, no curves |
  | `fill` / `stroke` | neutral defaults, safe to override |

Example:

```svg
<path id="region-31" data-uid="31" data-name-en="Kyiv"
      data-name-uk="м. Київ" fill="#cfd8dc" stroke="#37474f"
      stroke-width="1" d="M447.7 148.5L...Z"/>
```

## Colouring it

Any CSS or SVG consumer can drive it directly:

```css
#region-31 { fill: #e53935; }   /* Kyiv       - red alert    */
#region-14 { fill: #fdd835; }   /* Kyiv obl.  - yellow alert */
#region-16 { fill: #43a047; }   /* Luhansk    - clear        */
```

The app itself does **not** recolour the SVG: QML has no SVG DOM, so it draws
the same geometry from `qml/js/UkraineRegions.js` on a `Canvas`
(`qml/components/UkraineMap.qml`), where a region's fill is just a colour
lookup by uid.

## UID reference

| uid | region | uid | region |
|---|---|---|---|
| 3 | Khmelnytskyi | 19 | Poltava |
| 4 | Vinnytsia | 20 | Sumy |
| 5 | Rivne | 21 | Ternopil |
| 8 | Volyn | 22 | Kharkiv |
| 9 | Dnipropetrovsk | 23 | Kherson |
| 10 | Zhytomyr | 24 | Cherkasy |
| 11 | Zakarpattia | 25 | Chernihiv |
| 12 | Zaporizhzhia | 26 | Chernivtsi |
| 13 | Ivano-Frankivsk | 27 | Lviv |
| 14 | Kyiv Oblast | 28 | Donetsk |
| 15 | Kirovohrad | 29 | Crimea |
| 16 | Luhansk | 30 | Sevastopol |
| 17 | Mykolaiv | 31 | Kyiv |
| 18 | Odesa | | |

## Licence

Boundary data: **geoBoundaries (UKR / ADM1)**, Open Data Commons Open Database
License (ODbL) v1.0 — <https://www.geoboundaries.org>.
Derived from OpenStreetMap — © OpenStreetMap contributors.

The generated `ukraine.svg` is a Derivative Database of that data and is
therefore distributed under the same **ODbL 1.0** terms. Attribution is kept
in the file header, in `qml/pages/LicensePage.qml` and on the About page.

This is why the map geometry is not MIT-licensed like the rest of the
application: the licence follows the data.
