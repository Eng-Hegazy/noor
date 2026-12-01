with open('licenses/THIRD_PARTY_NOTICES.md', 'r', encoding='utf-8') as f:
    notices = f.read()

# Update Third Party Notices table row for active audio recitation
old_table_row = """| **Wikimedia Commons Audio: Aaqib Azeez** | Audio Recitation (Murattal & Mujawwad, VBR MP3) | Wikimedia Commons ([Category:Recitations of the Qur'an by Aaqib Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | Aaqib Azeez (User: Atcovi) | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs) | Commercial: **Allowed**.<br>Bundling: 0 files.<br>Streaming/Download: **Allowed for All 114 Surahs**. | Yes (Audio player, selector, Ayah sheet) | **Listed under CC0 1.0 (81 Surahs) & CC BY-SA 4.0 (33 Surahs) on the Wikimedia file page; uploader authority not independently verified.** | Complete 114-Surah collection. Streamed live or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Sec. 2(a)(4); unconfirmed interpretation pending formal counsel review). Licensor authority relies on on-wiki declaration by uploader User:Atcovi; no external VRT/OTRS ticket or signed contract on file; performer direct grant not proven. |"""

new_table_row = """| **Wikimedia Commons Audio: Anasskoko (Anas Adam)** | Audio Recitation (Hafs 'an 'Asim, OGG Vorbis) | Wikimedia Commons ([User: Anasskoko](https://commons.wikimedia.org/wiki/Special:Contributions/Anasskoko)) | Qari Anas Adam (User: Anasskoko, Nigeria) | CC BY-SA 4.0 International (27 Surahs) | Commercial: **Allowed**.<br>Bundling: 0 files.<br>Streaming/Download: **Allowed for 27 Verified Surahs**. | Yes (Audio player, selector, Ayah sheet) | **Individually verified on Wikimedia Commons under CC BY-SA 4.0 as uploader's own work.** | Verified 27-Surah partial collection (Surah 1 Al-Fatiha, Surah 69 Al-Haaqqah, and Surahs 90-114). Sole active reciter in NOOR. Streamed live or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Sec. 2(a)(4)). Attribution preserved on-device in companion sidecar metadata (.attribution.json). All other reciters removed from active selection. |"""

if old_table_row in notices:
    notices = notices.replace(old_table_row, new_table_row)
elif old_table_row.replace('\n', '\r\n') in notices:
    notices = notices.replace(old_table_row.replace('\n', '\r\n'), new_table_row.replace('\n', '\r\n'))

with open('licenses/THIRD_PARTY_NOTICES.md', 'w', encoding='utf-8') as f:
    f.write(notices)

print('Updated THIRD_PARTY_NOTICES.md')

# Update NOOR_CONTENT_AND_LICENSE_REGISTER.md
with open('docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md', 'r', encoding='utf-8') as f:
    reg = f.read()

reg = reg.replace("Aaqib Azeez", "Anasskoko (Anas Adam)")
reg = reg.replace("aaqib_azeez_cc0", "anas_adam_cc_by_sa")

with open('docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md', 'w', encoding='utf-8') as f:
    f.write(reg)

print('Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md')
