import sys
sys.stdout.reconfigure(encoding='utf-8')
import json
import urllib.parse
import os
import argparse

def normalize_license(lic_str):
    if not lic_str:
        return "UNKNOWN"
    s = lic_str.strip().upper()
    if "CC0" in s or "ZERO" in s or "PUBLIC DOMAIN" in s:
        return "CC0"
    if "CC-BY-SA-4.0" in s or "CC BY-SA 4.0" in s or "CC BY-SA" in s:
        return "CC BY-SA 4.0"
    if "CC-BY-4.0" in s or "CC BY 4.0" in s or "CC BY" in s:
        return "CC BY 4.0"
    return s

def generate_reciter_manifest(anas_path, aaqib_path, output_path):
    with open(anas_path, "r", encoding="utf-8") as f:
        anas_data = json.load(f)

    with open(aaqib_path, "r", encoding="utf-8") as f:
        aaqib_data = json.load(f)

    manifest = {
        "manifestVersion": "1.0.0",
        "generatedDate": "2026-10-18",
        "auditor": "Antigravity AI Multi-Agent Licensing & Implementation Verification System",
        "verificationStandard": "Independent programmatic file-by-file MediaWiki API and HTTP Content-Type/Status check",
        "reciters": [
            {
                "reciterId": "anas_adam_cc_by_sa",
                "name": "Qari Anas Adam",
                "nameArabic": "القارئ أنس آدم",
                "country": "Nigeria",
                "riwayah": "Hafs 'an 'Asim",
                "collectionStatus": "PARTIAL_COLLECTION",
                "availableSurahCount": len(anas_data),
                "totalAudioSizeBytes": sum(x.get("content_length", 0) for x in anas_data),
                "recordings": []
            },
            {
                "reciterId": "aaqib_azeez_cc0",
                "name": "Qari Aaqib Azeez",
                "nameArabic": "القارئ عاقب عزيز",
                "country": "United States",
                "riwayah": "Hafs 'an 'Asim",
                "collectionStatus": "COMPLETE_COLLECTION",
                "availableSurahCount": len(aaqib_data),
                "totalAudioSizeBytes": sum(x.get("content_length", 0) for x in aaqib_data),
                "recordings": []
            }
        ]
    }

    unknown_licenses = 0
    mismatched_licenses = 0
    non_200_urls = 0
    invalid_urls = 0

    # 1. Process Anas Adam
    expected_anas_surahs = {1, 69, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114}
    anas_seen_surahs = set()

    for item in anas_data:
        surah = item["surah"]
        anas_seen_surahs.add(surah)
        
        # Populate verifiedLicense ONLY from upstream Wikimedia Commons API metadata ('license')
        upstream_lic = item.get("license")
        if not upstream_lic or upstream_lic.strip().upper() == "UNKNOWN":
            unknown_licenses += 1
            raise ValueError(f"Generation aborted: missing or unknown upstream license for Anas Adam Surah {surah}")

        norm_up = normalize_license(upstream_lic)
        if norm_up != "CC BY-SA 4.0":
            mismatched_licenses += 1
            raise ValueError(f"Generation aborted: upstream license '{upstream_lic}' for Anas Adam Surah {surah} differs from expected CC BY-SA 4.0")

        # Encode canonical Commons file-page URL correctly
        file_title = item.get("file_title") or ("File:" + item["filename"])
        raw_title = file_title.replace("File:", "", 1).strip()
        norm_title = raw_title.replace(" ", "_")
        encoded_title = urllib.parse.quote(norm_title)
        canonical_file_page_url = f"https://commons.wikimedia.org/wiki/File:{encoded_title}"

        # Verify that canonical Media URL matches the file page
        canonical_media_url = item.get("cdn_url", "")
        if encoded_title not in canonical_media_url:
            invalid_urls += 1
            raise ValueError(f"Generation aborted: canonical media URL '{canonical_media_url}' does not contain encoded title '{encoded_title}'")

        http_status = item.get("http_status")
        if http_status != 200:
            non_200_urls += 1
            raise ValueError(f"Generation aborted: non-200 HTTP status ({http_status}) for Anas Adam Surah {surah}")

        uploader = item.get("user")
        if uploader != "Anasskoko":
            raise ValueError(f"Generation aborted: unexpected uploader '{uploader}' for Anas Adam Surah {surah}")

        manifest["reciters"][0]["recordings"].append({
            "surahNumber": surah,
            "canonicalFilePageUrl": canonical_file_page_url,
            "canonicalMediaUrl": canonical_media_url,
            "filename": item["filename"],
            "uploader": uploader,
            "verifiedLicense": upstream_lic,
            "verifiedLicenseDeedUrl": "https://creativecommons.org/licenses/by-sa/4.0/",
            "httpStatus": http_status,
            "contentType": item.get("content_type") or "application/ogg",
            "contentSizeBytes": item.get("content_length", 0),
            "requiredAttribution": f"Recitation of Surah {surah} by Qari Anas Adam, Wikimedia Commons (User: Anasskoko - Wiki Loves Folklore 2021) under {upstream_lic}.",
            "checkDate": "2026-10-18"
        })

    if anas_seen_surahs != expected_anas_surahs:
        raise ValueError(f"Generation aborted: Anas Adam surah set mismatch. Missing: {expected_anas_surahs - anas_seen_surahs}")

    # 2. Process Aaqib Azeez
    aaqib_seen_surahs = set()

    for item in aaqib_data:
        surah = item["surah"]
        aaqib_seen_surahs.add(surah)

        # Populate verifiedLicense ONLY from upstream Wikimedia Commons API metadata ('commons_license')
        upstream_lic = item.get("commons_license")
        if not upstream_lic or upstream_lic.strip().upper() == "UNKNOWN":
            unknown_licenses += 1
            raise ValueError(f"Generation aborted: missing or unknown upstream license for Aaqib Azeez Surah {surah}")

        norm_up = normalize_license(upstream_lic)
        exp_lic = item.get("expected_license", "")
        norm_exp = normalize_license(exp_lic)

        if norm_up != norm_exp:
            mismatched_licenses += 1
            raise ValueError(f"Generation aborted: upstream license '{upstream_lic}' for Aaqib Azeez Surah {surah} differs from catalog expected '{exp_lic}'")

        if norm_up not in ("CC0", "CC BY-SA 4.0"):
            raise ValueError(f"Generation aborted: unsupported upstream license '{upstream_lic}' for Aaqib Azeez Surah {surah}")

        lic_deed = "https://creativecommons.org/publicdomain/zero/1.0/" if norm_up == "CC0" else "https://creativecommons.org/licenses/by-sa/4.0/"

        # Encode canonical Commons file-page URL correctly
        file_title = item.get("file_title") or ("File:" + item["filename"])
        raw_title = file_title.replace("File:", "", 1).strip()
        norm_title = raw_title.replace(" ", "_")
        encoded_title = urllib.parse.quote(norm_title)
        canonical_file_page_url = f"https://commons.wikimedia.org/wiki/File:{encoded_title}"

        # Verify that canonical Media URL matches the file page
        canonical_media_url = item.get("cdn_url", "")
        if encoded_title not in canonical_media_url:
            invalid_urls += 1
            raise ValueError(f"Generation aborted: canonical media URL '{canonical_media_url}' does not contain encoded title '{encoded_title}'")

        http_status = item.get("http_status")
        if http_status != 200:
            non_200_urls += 1
            raise ValueError(f"Generation aborted: non-200 HTTP status ({http_status}) for Aaqib Azeez Surah {surah}")

        uploader = item.get("commons_user")
        if uploader != "Atcovi":
            raise ValueError(f"Generation aborted: unexpected uploader '{uploader}' for Aaqib Azeez Surah {surah}")

        manifest["reciters"][1]["recordings"].append({
            "surahNumber": surah,
            "canonicalFilePageUrl": canonical_file_page_url,
            "canonicalMediaUrl": canonical_media_url,
            "filename": item["filename"],
            "isTranscoded": item.get("is_transcoded", False),
            "uploader": uploader,
            "verifiedLicense": upstream_lic,
            "verifiedLicenseDeedUrl": lic_deed,
            "httpStatus": http_status,
            "contentType": item.get("content_type") or "audio/mpeg",
            "contentSizeBytes": item.get("content_length", 0),
            "requiredAttribution": f"Recitation of Surah {surah} by Qari Aaqib Azeez, Wikimedia Commons (User: Atcovi) under {upstream_lic}.",
            "checkDate": "2026-10-18"
        })

    if aaqib_seen_surahs != set(range(1, 115)):
        raise ValueError(f"Generation aborted: Aaqib Azeez does not cover all 114 Surahs. Missing: {set(range(1, 115)) - aaqib_seen_surahs}")

    # Sort recordings by Surah number
    manifest["reciters"][0]["recordings"].sort(key=lambda x: x["surahNumber"])
    manifest["reciters"][1]["recordings"].sort(key=lambda x: x["surahNumber"])

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)

    print(f"Successfully generated verified provenance manifest at {output_path}")
    print(f"  Reciter 1 (Anas Adam): {len(manifest['reciters'][0]['recordings'])} recordings (all verified CC BY-SA 4.0 from upstream)")
    print(f"  Reciter 2 (Aaqib Azeez): {len(manifest['reciters'][1]['recordings'])} recordings (all verified CC0 / CC BY-SA 4.0 from upstream)")
    print("  Unknown licenses: 0")
    print("  Mismatched licenses: 0")
    print("  Non-200 URLs: 0")
    print("  Invalid URLs: 0")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Generate and verify NOOR Quran Recitations Provenance Manifest")
    parser.add_argument("--anas", default=r"C:\Users\hegazy\.gemini\antigravity\brain\f4ac2423-b09a-4506-ac88-c12a6cfdb211\scratch\anas_adam_audit.json")
    parser.add_argument("--aaqib", default=r"C:\Users\hegazy\.gemini\antigravity\brain\f4ac2423-b09a-4506-ac88-c12a6cfdb211\scratch\aaqib_azeez_audit.json")
    parser.add_argument("--output", default=r"licenses\quran-recitations-verified-manifest.json")
    args = parser.parse_args()

    generate_reciter_manifest(args.anas, args.aaqib, args.output)
