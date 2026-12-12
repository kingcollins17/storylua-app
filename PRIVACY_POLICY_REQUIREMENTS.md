# StoryLua — Privacy Policy Requirements

This document outlines the required sections and disclosures for **StoryLua**'s Privacy Policy (for Google Play Console, Apple App Store, and in-app/web publication), based on the data and features implemented in the app.

---

## 1. Identity & Contact Information
- **App / Developer Name**: StoryLua (and your legal entity / developer name).
- **Contact Email**: Dedicated support/privacy email address for user inquiries and data-deletion requests.
- **Effective Date & Last Updated Date**: Clear versioning for policy updates.

---

## 2. Data Collected & Processed

### A. Account & Authentication Data
- **Email address & full name**: Collected during registration (`/auth/register`), login (`/auth/login`), and profile retrieval (`/users/me`).
- **Authentication tokens**: JWT access tokens (`accessToken`) stored locally on-device to keep the user signed in.
- **Optional saved login credentials**: If the user signs in, their email (`saved_login_email`) and password (`saved_login_password`) are stored locally on-device via Hive (`storylua_storage`) to power the Quick Sign In bottom sheet (users can delete these at any time via the sheet or **Clear Local Cache** in Settings).

### B. User-Generated Content & AI Prompts
- **Story inputs & chat messages**: Story titles, initial ideas, genres, art styles, character descriptions, scene descriptions, and chat prompts sent to the StoryLua backend (`storylua-api.onrender.com`) for AI story development, character reference generation, and comic page rendering.
- **Generated assets**: AI-generated character reference images, comic panel/page images, and story blueprints associated with the user's account.

### C. Local Device Storage & Preferences
- **App preferences**: Sound effects, haptic feedback, and auto-save draft toggles (`settings_sound_effects`, `settings_haptics`, `settings_auto_save_drafts`) stored locally via Hive.
- **Image & file caching**: Downloaded/generated comic and character images cached locally (`cached_network_image` / `flutter_cache_manager`) for performance.
- **PDF exports**: Temporary/user-initiated PDF exports generated on-device (`pdf` / `printing`) when the user chooses **Export PDF** and shares/saves the file.

### D. Voluntary Cryptocurrency Donations (Solana)
- **Public wallet address display**: The Donate screen displays StoryLua's public Solana wallet address and lets users copy it to their clipboard.
- **No payment/wallet collection in-app**: The app does not collect, store, or process credit card numbers, bank details, or private keys; any Solana transfer occurs externally in the user's own wallet app and is recorded on the public Solana blockchain.

### E. Technical & Network Data
- **API communication**: Standard HTTP request metadata (IP address, timestamps, user-agent/device info) processed by the backend host (`Render`) and API server for security, rate-limiting, and service delivery.
- **Google Fonts**: `google_fonts` may fetch font files (`Bangers`, `Comic Neue`) over HTTPS if not bundled locally.

---

## 3. How Data Is Used
- To create, authenticate, and manage user accounts.
- To generate AI-assisted comic stories, character references, and rendered comic pages from user prompts.
- To store and sync user stories across sessions.
- To remember local app preferences and optional Quick Sign In credentials on-device.
- To maintain app security, reliability, and diagnose errors.

---

## 4. Third-Party Services & Data Sharing
Disclose that StoryLua does **not** sell personal data, and list the categories of third-party processors required to run the service:
- **Backend & Cloud Hosting**: StoryLua API (`storylua-api.onrender.com`) hosted on Render.
- **Generative AI Providers**: Text and image generation model providers used by the backend to process story prompts, character descriptions, and comic page rendering requests.
- **Font / CDN Delivery**: Google Fonts (when fetching font assets over the network).
- **Legal Compliance**: Disclosure only if required by law or to protect rights and safety.

---

## 5. Data Storage, Security & Retention
- **Transmission security**: All API traffic uses HTTPS/TLS.
- **On-device storage**: Explain what is stored locally in Hive (`storylua_storage`) and how users can clear it (**Clear Local Cache** in Settings, or forgetting the saved account on the Quick Sign In sheet).
- **Retention**: Account and story data are retained while the account is active, and deleted upon user request (or when stories/characters/scenes are deleted in-app).

---

## 6. User Rights & Controls (Including Account & Data Deletion)
- **In-app deletion**: Users can delete individual characters, scenes, and entire stories inside Comic Studio, and clear local cache/credentials in Settings and Login.
- **Account deletion (Required by Google Play & Apple App Store)**:
  - Provide a clear mechanism (an in-app option and/or a public web URL + contact email) for users to request permanent deletion of their account and associated data, along with the expected deletion timeframe (e.g., within 30 days).
- **Access, correction, and portability**: Explain how users can request a copy of or updates to their personal data (GDPR / CCPA compliance).

---

## 7. Children's Privacy
- State the minimum age requirement (e.g., 13+ or 16+ depending on jurisdiction; StoryLua does not knowingly collect personal data from children under 13 without parental consent).
- Note that AI-generated content is user-prompted and intended for appropriate audiences.

---

## 8. Google Play Data Safety & App Store Privacy Labels Checklist
When filling out **Play Console → App content → Data safety**:
- **Data collected & sent off-device**:
  - *Personal info*: Name, Email address (Account management, App functionality).
  - *User-generated content*: Prompts, story text, and generated images (App functionality).
  - *App activity / Diagnostics*: Server-side request logs (if applicable).
- **Encryption**: Data is encrypted in transit (HTTPS).
- **Data deletion**: Provide a working **Account deletion URL** (required by Google Play if the app supports account creation).
- **No ads / tracking**: Confirm whether any ad SDKs or analytics SDKs are used (currently none are present in `pubspec.yaml`).

---

## 9. Policy Updates & Hosting
- Host the final Privacy Policy at a **publicly accessible HTTPS URL** (no login wall).
- Link that URL in:
  1. Google Play Console (**Store listing / App content → Privacy policy**).
  2. Apple App Store Connect (if publishing to iOS).
  3. Optionally inside StoryLua's **Settings** screen.

