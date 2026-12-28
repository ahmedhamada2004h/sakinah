# Sources and licences

Every religious text in this app was downloaded from a digital source and copied
programmatically. No Quranic or hadith text was typed or reconstructed by hand.

## 1. Quran text

| Item | Value |
| --- | --- |
| Source | Tanzil.net, official download page (https://tanzil.net/download/) |
| Edition | `quranType=uthmani` — Uthmani script with pause marks (`marks=true`, `sajdah=true`, `rub=true`), plain text, one `surah|ayah|text` line per ayah |
| Volume | 6,236 ayahs, 114 surahs (count verified against Tanzil's own `quran-data.xml`) |
| Licence | Tanzil Quran Text, CC BY 3.0 — attribution required, text must not be modified |
| File | `Sakinah/Resources/quran.json` (text stored verbatim) |

Surah metadata (Arabic name, transliteration, revelation place, ayah count) comes
from `https://tanzil.net/res/text/metadata/quran-data.xml` (same licence).

The basmala is not a separate ayah in this edition: it is prefixed to the first
ayah of every surah. The build script strips it from those 112 ayahs and stores a
`basmala` flag per surah, so the reader can draw it as a header. The basmala string
itself is taken from the data (surah 1, ayah 1); it is never retyped. Ayah wording
is otherwise untouched.

## 2. Mushaf page images (what the reader shows)

| Item | Value |
| --- | --- |
| Source | Miftah-Fentaw/Quran-Images (https://github.com/Miftah-Fentaw/Quran-Images), `webp/` folder |
| Licence | MIT (repository LICENSE) |
| Format | 1080×1440 WebP, 15-line Madani layout, transparent ink drawn on the app's paper colour |
| Verified | 605 files: `000.webp` (bismillah plate) plus `001`–`604`, no gaps, no duplicates; sampled pages 1, 100, 182, 300, 604 are all 1080×1440; page 182 checked line for line against the printed Madani page |
| Delivery | Not bundled (the set is ~180 MB). Each page is downloaded once from the jsDelivr CDN mirror and kept on the device permanently. If a page cannot be downloaded, the app falls back to the bundled Tanzil text for that page |

## 3. Text layout used for search and as fallback (604 Madani pages)

| Item | Value |
| --- | --- |
| Source | api.alquran.cloud — `/v1/quran/quran-uthmani` (https://alquran.cloud/api) |
| Used for | the `page` and `juz` fields per ayah only; text is not taken from this source |
| Check | page 2 starts at 2:1, page 3 at 2:6, page 187 at 9:1, page 604 = 112:1–114:6 (15 ayahs) — all match the standard Madani mushaf |

## 4. Adhkar

| Item | Value |
| --- | --- |
| Book | حصن المسلم من أذكار الكتاب والسنة — سعيد بن علي بن وهف القحطاني |
| Dataset | `azkar-db` by osamayy (https://github.com/osamayy/azkar-db), categories أذكار الصباح (31 items) and أذكار المساء (30 items), with repeat counts and references |
| Cross-check | item wording and order checked against the full Hisn al-Muslim JSON (https://github.com/rn0x/hisn_almuslim_json) |
| Edits | reference labels normalised (e.g. "مسلم" → "رواه مسلم"); obvious transcription glitches fixed; no wording changes |

One item carries a visible authenticity note instead of being presented as settled:
«حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم» ×7. It is in Hisn al-Muslim,
narrated by Abu Dawud (5081) and Ibn al-Sunni (71); al-Albani graded it weak/
fabricated (Da'if Abi Dawud 5081, Silsilat al-Da'ifa 5286), Ibn Baz called it weak,
and al-Arna'ut said its narrators are trustworthy but the report is mawquf with a
munkar addition to the text.

## 5. Adhan audio

| Item | Value |
| --- | --- |
| Recording | "Adhan From Egypt Abdulnasser Harak", Internet Archive (https://archive.org/details/adhan-from-egypt-abdulnasser-harak) |
| Licence | Public Domain Mark 1.0 (https://creativecommons.org/publicdomain/mark/1.0/) |
| Files | `adhan_full.m4a` (full recording, in-app playback), `adhan_notify.caf` (27 s extract, notification sound) |

## 6. Fonts

| Font | Use | Licence |
| --- | --- | --- |
| KFGQPC Uthmanic Script HAFS v0.09 (fonts.qurancomplex.gov.sa; WOFF2 distribution via alquran-foundation/qpc-fonts) | Reading-mode Quran text | KFGQPC Electronic End-User Licence: free to use, copy and distribute, unmodified; may not be sold or altered (`OFL-KFGQPC-HAFS-LICENSE.txt`) |
| Amiri Quran 1.003 (https://github.com/aliftype/amiri) | Fallback for Quran text if the HAFS face is missing | SIL Open Font License 1.1 (`OFL-Amiri.txt`) |
| IBM Plex Sans Arabic 1.101 (https://github.com/google/fonts) | Interface | SIL Open Font License 1.1 (`OFL-IBMPlexSansArabic.txt`) |

## 7. Prayer times

Computed on device with a Swift port of the PrayTimes algorithm (Hamid Zarrabi-Zadeh).
Default method: Egyptian General Authority of Survey (Fajr 19.5°, Isha 17.5°).
Verified against api.aladhan.com `method=5` for Giza on five dates spanning both DST
periods: every time within ±1 minute.

## 8. City coordinates (settings presets)

Geocoded once through OpenStreetMap Nominatim (city centres), stored as constants in
`SettingsView.swift`.
