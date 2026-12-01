# Security Policy — NOOR | نور

## 1. Reporting a Security Vulnerability

We take security and user privacy seriously. **Please do not report security
vulnerabilities through public GitHub issues, pull requests, or discussions.**

Instead, please report suspected vulnerabilities privately by email:

- **Security Contact:** `appnoorsupport@gmail.com`
- **Subject Line:** `[SECURITY] NOOR Vulnerability Report — <brief summary>`

Please include:
1. A clear description of the vulnerability and its potential impact;
2. Steps to reproduce or a minimal proof-of-concept;
3. Affected files, versions, or platform (Android / iOS);
4. Any suggested remediation, if known.

We will acknowledge receipt and work with you to investigate and address
verified issues before any public disclosure.

---

## 2. Security Architecture Summary

Based on the current codebase:
- **Cleartext Traffic Disabled:** `android:usesCleartextTraffic="false"` is
  enforced in `android/app/src/main/AndroidManifest.xml`.
- **Local-First Storage:** User data (bookmarks, reading progress, worship
  records, settings) is stored locally in Drift SQLite (`noor.sqlite`) and
  platform preferences; no remote user database or authentication backend is
  used.
- **Release Signing Protection:** Android release builds require a local,
  git-ignored `android/key.properties` and keystore (`*.jks`), enforced by
  `verifyReleaseSigningConfig` in `android/app/build.gradle.kts`.
- **Fail-Closed Content & Licensing Gate:** `ReleaseLicensingGate` validates
  bundled database and asset integrity before release builds.

---

## 3. Out of Scope for Public Repository

- Signing keystores (`*.jks`, `*.keystore`), `android/key.properties`, and
  environment files (`.env`) are strictly excluded via `.gitignore` and must
  never be committed.
