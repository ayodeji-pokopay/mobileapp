# Play Console setup: Pokopay Merchant

Fill-in sheet for Google Play Console, in the order Play shows it. Everything referenced lives in `store/`.

## Before you start

- **Developer account:** organisation (the Nigerian Pokopay company). Needs a verified D-U-N-S number before you can publish.
- **App bundle:** `~/.pokopay/android/releases/pokopay-1.0.0-15.aab` (signed, includes the Bluetooth printer and app-lock fixes).
- **Upload key:** `~/.pokopay/android/upload-keystore.jks`. Never lose it, and keep a copy off this Mac.

## 1. Create app

| Field | Answer |
|---|---|
| App name | Pokopay Merchant |
| Default language | English (United Kingdom) – en-GB |
| App or game | App |
| Free or paid | Free |
| Declarations | Tick Developer Program Policies and US export laws |

## 2. Dashboard › Set up your app

### Privacy policy
`https://pokopayng.com/privacy`

### App access
**All or some functionality is restricted** → Add instructions:

- Name: `Demo merchant (owner)`
- Username: `amsoftwaretech@gmail.com`
- Password: the reviewer password (in App Store Connect › App Review Information)
- No other information required? **Unticked**. Add this note:
  > Accounts are created by Pokopay when a merchant is onboarded; there is no in-app sign-up. This demo account is the owner of a test merchant with sample transactions and signs in with email and password only (no two-step code). Payouts are automatic to the merchant's bank account, so the Withdraw button explains this rather than moving money.

### Ads
**No, my app does not contain ads.**

### Content rating
Start the questionnaire.
- Email: `support@pokopayng.com`
- Category: **All other app types**
- Answer **No** to every content question (violence, sexuality, language, controlled substances, gambling, user interaction/sharing, location sharing, digital purchases).

Result should be **Everyone / PEGI 3 / 4+**.

### Target audience and content
- Target age group: **18 and over** only
- Appeal to children: **No**

### News app
**No**

### Data safety
Use the Google Play section of `store/data-safety.md`. In summary:
- Collects data: **Yes**. Encrypted in transit: **Yes**.
- Deletion: **Yes**, users can request deletion by emailing support (linked from the privacy policy).
- Data types: Email address, Name, Phone number, Address, Other financial info, **Device or other IDs**.
  - All are collected, not shared, and used for **App functionality** (email is also used for Account management).
  - Required: email, name, financial info and device IDs. Optional: phone and address.
- Crash logs and Diagnostics: **No** for now. Change this when crash reporting (Sentry) is switched on.

### Government apps
**No**

### Financial features
Choose the options that describe the app. The app shows merchant sales, settlements and wallet balance for a payment-acceptance (POS) business, and does **not** offer loans, crypto or trading. The closest options are usually "Payments and transfers" / "Payment processing" or "Other". If Play asks for a licence or regulatory document, use Pokopay's CBN licence or approval letter.

### Health
**None**

## 3. Store presence

### Main store listing (copy from `store/listing.md`)
| Field | Answer |
|---|---|
| App name | Pokopay Merchant |
| Short description | See today's sales, track settlements and payouts, and manage your Pokopay POS. |
| Full description | The "Full description" section of `listing.md` |
| App icon | `store/play/icon-512.png` |
| Feature graphic | `store/play/feature-graphic-1024x500.png` |
| Phone screenshots | All five in `store/play/screenshots/` (in order) |

### Store settings
| Field | Answer |
|---|---|
| Category | Finance |
| Tags | Business, Finance (Play suggests these) |
| Email | support@pokopayng.com |
| Phone | +44 7354 795968 (or a Nigerian support line) |
| Website | https://pokopayng.com |

## 4. Release

1. **Production › Countries/regions:** add **Nigeria** (and any others you serve).
2. **Production › Create new release:**
   - Accept **Play App Signing** (Google keeps the app signing key; we keep the upload key).
   - Upload the `.aab`.
   - Release name: `1.0.0 (15)`.
   - Release notes (en-GB): `First release. Sales, settlements, wallet, receipts, staff and card machine status for Pokopay merchants.`
3. **Review release → Start rollout to Production.** First reviews usually take a few days.

## After it's live

- Store URL: `https://play.google.com/store/apps/details?id=com.pokopay.pokopay`
- Turn the App Review demo account back to Viewer or disable it once both stores have approved.
