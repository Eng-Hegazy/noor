import re

path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update Draft 3 Quran Foundation citation
target_qf_citation = "We have reviewed the Quran Foundation Developer Terms of Service (updated October 11, 2026), specifically Sections 2.1 and 2.2, which authorize developers to display qualifying QF Content to end users within applications (including commercial mobile apps), subject to the 7-day transient caching cap (Section 3.1) and prohibitions against raw audio reselling."
replacement_qf_citation = "We have reviewed the Quran Foundation Developer Terms of Service (updated October 11, 2026), specifically Section 2.1 (which grants a non-exclusive license to access and use the APIs solely to develop, test, and run the Application) and Section 2.2 (which grants a non-exclusive license to display qualifying QF Content to End Users in the Application), subject to the 7-day transient caching cap (Section 3.1) and prohibitions against raw audio reselling."

if target_qf_citation in text:
    text = text.replace(target_qf_citation, replacement_qf_citation, 1)
    print('Updated QF citation in Draft 3')
else:
    print('Warning: QF citation not matched directly')

# 2. Update Draft 1 (KFGQPC)
target_d1_title = "DRAFT 1: KFGQPC PERMISSION REQUEST"
replacement_d1_title = "DRAFT 1: KFGQPC OPERATIONAL CLARIFICATION & GLOBAL CDN ACCESS INQUIRY"
text = text.replace(target_d1_title, replacement_d1_title)

# Update KFGQPC draft description
old_grant_req = "- **Exact Grant Required:** Non-exclusive, non-sublicensable worldwide institutional permission to stream and locally cache verse-by-verse and surah-by-surah official Medina Murattal audio recitations in the NOOR mobile application (iOS / Android) strictly for end-user devotional listening without modifications, ad insertions, or subscription barriers."
new_grant_req = """- **Official Public Use Grant Located:**
  > «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة»
  > *"Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom."*
  (Official KFGQPC Audio Developer Portal: `https://qc-dev.qurancomplex.gov.sa/quran-audios/`)
- **Operational Clarification Scope:**
  1. Requesting official global CDN endpoints accessible outside Saudi Arabia without network timeout or firewall perimeter blocks (direct requests to `qc-dev.qurancomplex.gov.sa:443` from non-KSA IP addresses currently experience datacenter firewall timeouts).
  2. Clarifying whether user-initiated local caching of surahs for offline listening in remote areas is covered under the public application grant (NOOR maintains downloads disabled fail-closed pending clarification).
  3. Formal attribution styling and logo/badge asset guidelines."""

text = text.replace(old_grant_req, new_grant_req)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print('Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md successfully!')
