# Quran.Foundation Developer Console & Connected Apps Submission Package

This document contains the official configuration details, application descriptions, security disclosures, legal representations, and reviewer notes required for submitting **NOOR (نور)** to the **Quran.Foundation Developer Console** (`https://dev-console.quran.foundation/`) for production Content API access.

---

## 1. Application Overview & Metadata

### 1.1 App Identity
- **Application Name**: NOOR (نور)
- **Tagline**: Ad-free, privacy-first Islamic companion & Quran reader
- **Category**: Religion & Spirituality / Education
- **Platform**: Android (Flutter Native)
- **Target Audience**: Worldwide Muslim audience seeking a contemplative, privacy-respecting Quran and Islamic companion app.
- **Monetization Model**: 100% Free, zero advertisements, zero in-app purchases, non-profit community utility.
- **Requested OAuth2 Scope**: `content`

### 1.2 Application Description (English)
> **NOOR** is a dignified, ad-free, and privacy-respecting Islamic companion application built with Flutter. It offers a complete Ayah-by-Ayah Quran reader with verse repetition and learning workflows, a continuous Mushaf reading experience, verified authentic Hadith collections, remembrance (Adhkar), accurate prayer times, and Qibla direction. 
>
> NOOR integrates with Quran.Foundation Content APIs to deliver clear, authentic Quran recitations to listeners worldwide. All recitations in NOOR are strictly streamed on-demand in accordance with Quran.Foundation Developer Terms, featuring prominent source attribution and zero permanent offline audio caching. NOOR collects zero user telemetry, contains zero trackers, and operates with absolute respect for user privacy and sacred text sanctity.

### 1.3 Application Description (العربية)
> **تطبيق نور (NOOR)** هو تطبيق إسلامي وقارئ قرآني رفيع، مجاني بالكامل، خالٍ تماماً من الإعلانات ومن أدوات التتبع، ومبني على احترام خصوصية المستخدم وحرمة النصوص الشرعية. يتيح التطبيق قراءة القرآن الكريم بالرسم العثماني عبر نمطين: القراءة بالآية مع الترديد للتعلم والحفظ، وقراءة المصحف الشاملة المتتابعة، إلى جانب الأذكار الصحيحة، وجوامع الحديث النبوي، ومواقيت الصلاة، واتجاه القبلة.
>
> يتكامل تطبيق نور مع واجهات محتوى Quran.Foundation لتوفير تلاوات عذبة لمشاهير القراء، مع الالتزام الكامل بشروط مطوري Quran.Foundation من خلال الاستماع المباشر فقط (Streaming Only)، والإسناد الواضح لمصدر البيانات، وعدم التخزين الدائم لملفات الصوت، مع حماية تامة لسرية البيانات وانعدام أي إعلانات أو جمع للمعلومات الشخصية.

---

## 2. Technical Architecture & Secret Isolation

```
+------------------------------------+          +--------------------------------------+          +------------------------------------+
|            NOOR Mobile             |          |       NOOR Backend Proxy             |          |          Quran.Foundation          |
|            Flutter App             |  ----->  |       Node.js Microservice           |  ----->  |            Content API             |
|   (Zero Secrets, Client-Only)      |          | (Holds QF_CLIENT_SECRET in Secure Env|          |      (apis.quran.foundation)       |
+------------------------------------+          +--------------------------------------+          +------------------------------------+
```

### 2.1 Complete Elimination of Client Secrets
- **Policy**: Per Quran.Foundation security recommendations and industry best practices, confidential `client_secret` credentials **must never exist within client applications**.
- **Implementation**:
  - The Flutter mobile application contains **zero client secrets** and makes no direct calls with client credentials.
  - A dedicated lightweight Node.js backend proxy (`noor-quran-foundation-proxy`) manages OAuth2 `client_credentials` authentication directly with Quran.Foundation OAuth endpoints.
  - The backend proxy securely caches access tokens in memory and handles automated refresh cycles before token expiration.
  - Client devices query proxy audio endpoints (`/api/audio/verse/...` and `/api/audio/chapter/...`) which resolve valid audio URLs without exposing credentials.

### 2.2 Endpoint Resource Separation
NOOR uses distinct API resources for each playback mode to ensure reliable metadata and audio streaming:
- **Ayah-by-Ayah Recitations**:
  - Catalog: `/content/api/v4/resources/recitations`
  - Audio files: `/content/api/v4/recitations/:recitation_id/by_ayah/:ayah_key`
  - Used for verse selection, looping/repetition, and memorization.
- **Continuous Surah Recitations**:
  - Catalog: `/content/api/v4/resources/chapter_reciters`
  - Audio files: `/content/api/v4/chapter_recitations/:chapter_reciter_id/:chapter_number`
  - Used for continuous Mushaf reading mode.

---

## 3. Developer Terms & Rights Disclosures

### 3.1 Terms Compliance Summary (Developer Terms 2026-10-11)

| Terms Section | Requirement | NOOR Implementation |
|---|---|---|
| **Section 2.1 & 2.2** | Display & Streaming Grant | NOOR streams Quran audio directly to end-users within the app UI without sublicensing or reselling raw data. |
| **Section 3.1** | 7-Day Caching Limit | NOOR implements `purgeExpiredCache()` which actively purges any transient playback buffer files exceeding 7 days (604,800s). Permanent downloads are strictly prohibited (`isStreamingOnly: true`). |
| **Section 3.1 & 2.2** | Source Attribution | NOOR displays: *"Quran data provided by Quran.Foundation."* along with direct links to the official terms. |
| **Section 8.1** | Warranty Disclaimer ("AS IS") | NOOR acknowledges that Quran.Foundation provides API data AS IS without warranty, and explicitly distinguishes API display permission from underlying master phonogram recording rights. |
| **Section 9** | Indemnification | Application operates under full developer responsibility and adheres strictly to usage policies. |

### 3.2 Offline Download Policy
NOOR strictly complies with Section 3.1 and Content Sync terms:
- Surah and Ayah download methods in `QuranFoundationAudioProvider` fail-closed with an `AudioLicensingException`.
- Users cannot download permanent MP3 files from Quran.Foundation endpoints.
- Audio is delivered exclusively via transient streaming buffers.

---

## 4. Privacy & Telemetry Statement

- **Zero Tracking**: NOOR does not contain Google Analytics, Firebase Analytics, Facebook SDK, or any third-party marketing SDK.
- **Zero Advertising**: NOOR is completely ad-free.
- **Zero User Identification**: No user accounts, logins, email addresses, phone numbers, or profiling identifiers are gathered or transmitted to any server.
- **Data Minimization**: Backend proxy logs only HTTP status codes and routes; IP addresses are not stored or analyzed.

---

## 5. Step-by-Step Instructions for Account Owner

Please execute the following steps in the official Quran.Foundation Developer Console:

### Step 1: Login & Access Console
1. Navigate to: **`https://dev-console.quran.foundation/`**
2. Sign in with your official account (or register using your organization email).
3. Complete any required Multi-Factor Authentication (MFA).

### Step 2: Create Application Entry
1. In the dashboard, click **"Create Application"** (or **"New App"**).
2. Enter the following application information:
   - **App Name**: `NOOR`
   - **Category**: `Education` / `Religion`
   - **Environment**: Select `Pre-live (Sandbox)` first, then submit for `Production`.
3. Select requested scopes: Check **`content`**.

### Step 3: Generate Credentials
1. Under **API Credentials**, generate a new Key pair.
2. The Console will display:
   - `Client ID` (e.g., `client_...`)
   - `Client Secret` (e.g., `secret_...`)
3. **Copy the Client Secret immediately and save it in your secure server environment variables.**
   - *Never commit this secret to Git.*
   - *Never send this secret over chat or email.*
   - Place it on your deployment server as `QF_CLIENT_SECRET`.

### Step 4: Submit for Connected Apps Review
1. In the application settings, click **"Submit for Review"** / **"Connected Apps Application"**.
2. Paste the **Application Description** from Section 1.2 above.
3. In **Architecture & Security**, paste the summary from Section 2.1 (Backend Proxy, zero client secrets).
4. In **Attribution & Terms Compliance**, confirm:
   - Streaming-only audio (no permanent downloads).
   - 7-day transient cache expiry limit enforced.
   - Mandatory attribution *"Quran data provided by Quran.Foundation."* prominently displayed.
5. In **Reviewer Notes**, paste:
   ```
   NOOR is an ad-free, zero-telemetry Islamic application. All Content API calls are mediated by our backend proxy service (noor-quran-foundation-proxy), guaranteeing that no client secrets are ever packaged into mobile builds. Ayah-by-ayah and surah continuous playback both strictly stream without permanent storage, and all responses carry Quran.Foundation attribution. We have thoroughly validated sandbox operation on Surahs 1 and 2 and are now requesting production credentials for full Quran access.
   ```
6. Submit the form and await approval notification from Quran.Foundation.

---

## 6. Pre-Live Sandbox Verification Record

- **Sandbox Scope**: Verified that the official pre-live environment (`https://apis-prelive.quran.foundation`) provides data for Surahs 1 (Al-Fatiha) and 2 (Al-Baqarah).
- **Graceful Sandbox Handling**: When NOOR operates against the pre-live sandbox, any verse or surah request beyond Surah 2 returns a clear user notice indicating pre-live mode rather than a generic network failure.
- **Ready for Production Switch**: Once Quran.Foundation approves the Connected App submission, switching the backend proxy from pre-live to production requires only updating `QF_ENV=production` in the server environment without any client code changes.
