# Contributing

Add a catalogue row, or a guide, without inventing a publication and without turning a manual into a copy.

The reading workflow and the reading-log template live on the [wiki](https://github.com/RobertBoettcherSF/us-field-manuals/wiki). Do not add reading logs to this repository. This file covers the catalogue and the guides.

## Add a manual

Edit `data/manuals.csv`. One publication edition is one row. Do not invent a number, title, or date. If the source does not state a field, write `unknown`.

Columns:

| Column | What to put |
| --- | --- |
| `service` | `Army` or `Marine Corps`, or another service you actually sourced |
| `series` | `FM`, `ADP`, `ATP`, `TC`, `MCDP`, `MCWP`, `MCTP`, `MCRP`, or the series printed on the source |
| `number` | The designator, such as `FM 7-22` |
| `title` | The title as printed. You may move an Army Publishing Directorate boilerplate note such as "published with basic including change 1" into `notes` |
| `status` | `current`, `inactive`, `superseded`, or `rescinded` when the source uses that word. Use `unknown` when you have an edition but no status record |
| `edition_date` | `YYYY-MM-DD`, or `unknown` |
| `distribution` | `A` only when the source says approved for public release or distribution code A. Otherwise record the code or marking the source gives (`C`, `S//NF`, `CUI`, `publicly-releasable`, `US-government-agencies-only`). Use `unknown` when you did not find one |
| `listed_only` | `yes` or `no` |
| `listed_only_reason` | A short reason when `listed_only` is `yes`, otherwise empty. Use one of: `interrogation`, `sere-evasion`, `information-operations`, `counterinsurgency`, `targeting`, `cbrn`, `cbrn-casualty-care`, `explosives`, `cyber-ew`, `detainee`, `biometrics`, `unconventional-warfare`, `site-exploitation`, `small-unit-combat`, `individual-combat-skills`, `weapons`, `fires-employment`, `sniper`, `restricted-or-classified` |
| `topic` | A slug already used in `tools/generate_index.adb`. If you need a new slug, add it to `Order` and `Heading` in that program |
| `guide` | Path such as `guides/survival.md`, or empty |
| `source_url` | The page or file you actually read |
| `notes` | Proponent, changes, supersession, and anything you are unsure how to classify |
| `sort_key` | The number with each digit run padded to five digits, then a vertical bar, then the edition date (`FM 00007-00022` and `2020-10-01`). Use `9999-99-99` when the date is unknown |

Set `listed_only` to `yes` for interrogation and human-intelligence collection, psychological or information operations, military deception, counterinsurgency, targeting, weapons employment and gunnery, sniper training, demolitions, explosives, mines, improvised munitions, nuclear or chemical or biological employment (including casualty care that is specifically about those agents), cyberspace and electromagnetic warfare employment, detainee operations, evasion and resistance, and publications whose title carries a classification or CUI marking. Capstone tactics manuals that are not themselves a weapons or explosives publication stay `no`, and they still do not get a guide unless they pass the guide rules below. When you are unsure, set `listed_only` to `yes`, name the doubt in `notes`, and do not write a guide.

## Regenerate the index

`INDEX.md` is generated. Do not edit it by hand.

```sh
gnatmake -gnat2022 -o tools/generate_index tools/generate_index.adb
tools/generate_index data/manuals.csv INDEX.md
```

The program is plain Ada and uses only the standard library. Build products (`*.ali`, `*.o`, and the binary) are gitignored.

## Add a guide

Guides are original. They are not extracts.

1. The basis must be Distribution A (approved for public release; distribution unlimited). A superseded Distribution A edition may be used when the current edition is not Distribution A. Say so, and do not use the restricted edition.
2. Cite the number, title, and edition date. Link to the official source instead of uploading a PDF.
3. Write in your own words. A short fact from the manual, such as a temperature range or a sleep range, is fine. A chapter pasted in, a procedure copied step for step, or a dose table is not.
4. Do not write a guide for a listed-only publication.

### What a guide keeps

Keep what a civilian can take and apply to work more efficiently regardless of conditions.

Group size, roles, and division of labour stay in when they apply to a small group. Civilians usually work in groups of up to about 15 people. Team- and squad-level roles belong in a guide: a buddy system, who checks the water, who stays with an injured person, who watches the hazard, who navigates, who stays active on a halt. Do not invent a headcount the source did not state. If the source names a small-team size, you may include it.

Leave out large-scale logistics only. That means battalion and brigade staffing, trainer counts, and facility sizes. A school class size, a performance-team manning table, and the square footage of a training building do not help a small group work, and they stay out.

If a Distribution A manual is mostly about how a large unit is organized, catalogue it and do not summarize that organization. You may still write a guide from the small-group roles and individual practices in a Distribution A source you actually read.

### Units

Write everything in metric by default: distance in km or m, mass in kg, volume in litres, area in square metres, time in minutes, temperature in °C, speed in km/h, and running or marching pace in min/km. Convert a manual's imperial figures with sensible rounding (20 lb → 9 kg, 2 mi → 3.2 km, 3 mph → 4.8 km/h, 1 qt → about 1 L). Give the original imperial figure only in parentheses after the metric value, and only when you are quoting or reporting the manual's own number, for example "at least 3.3 litres (3.5 quarts)".
