# NOOR content licensing — approved source list

Full audit: see the technical spec/audit document shared separately.
This file is the quick-reference the content-import pipeline should be
checked against before adding any new source.

| Content | Approved V1 source | Constraint |
|---|---|---|
| Qur'an Arabic text | Tanzil Project (tanzil.net) | Verbatim only, no modification, must attribute + link to tanzil.net |
| Qur'an translation (English) | QuranEnc.com | No modification/addition/deletion, attribute QuranEnc.com, include version number, keep updated to their latest version |
| Hadith | Small verified subset only (e.g. An-Nawawi's 40 Hadith), attributed to Sunnah.com under their "individual/selected hadith for teaching" allowance | Full corpus bundling requires Sunnah.com's written permission — NOT yet obtained. Do not use the fawazahmed0 mirror as a cleared full-corpus source. |
| Adhkar/Du'a | Individually-cited Qur'an/Hadith references | Do NOT present as "Hisn al-Muslim" (copyrighted Darussalam compilation) without separate permission |
| Audio | King Fahd Glorious Qur'an Printing Complex recordings, downloaded on demand | Never bundled in the app binary |
| Prayer times/Qibla | Computed on-device via adhan_dart | No content-licensing question — not sourced content |

Do not add a new content source to the import pipeline without adding a
row here and to `content_source` in the database with a real
`licenseDocUrl`.
