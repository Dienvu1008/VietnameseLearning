# Store checklists: Google Play and Microsoft Store

These are working checklists for the owner. Checking an item here means "the repository has this ready", never "the store or a regulator has accepted it". Sources were read on the date shown; policies change, so re-read them at submission.

Researched 31 Dec 2026 (search summaries; the full policy pages were not all fetched):

- Google Play, [Families Policies](https://support.google.com/googleplay/android-developer/answer/9893335): apps with children in the target audience must comply with the Families requirements, only use certified ad SDKs, and follow the laws on children's privacy (the Console programme page names COPPA and GDPR).
- Google Play, [Data practices in Families apps](https://support.google.com/googleplay/android-developer/answer/11043825): apps that target only children must not transmit certain identifiers (advertising id and similar).
- Google Play, [Prepare your app for review](https://support.google.com/googleplay/android-developer/answer/9859455): a privacy policy link is required on the listing and inside the app, even for apps that collect no data.
- Google Play, [Target audience and app content](https://support.google.com/googleplay/android-developer/answer/9285070): apps that include children in the target audience must comply with the Families requirements.
- Microsoft, [Store policies](https://learn.microsoft.com/windows/apps/publish/store-policies) and [app properties](https://learn.microsoft.com/windows/apps/publish/publish-your-app/msix/enter-app-properties): the submission states whether the app accesses, collects or transmits personal information; if it does, a privacy policy URL is required. A policy may be required in other cases at certification's discretion.
- Vietnam: Law on Personal Data Protection No. 91/2025/QH15, passed 26 Jun 2025, in force 1 Jan 2026, with Decree 356/2025/ND-CP in force from the same date (secondary sources: [DLA Piper](https://www.dlapiperdataprotection.com/?c=VN&t=law), [Tilleke & Gibbins](https://www.tilleke.com/insights/vietnams-new-personal-data-protection-law-a-closer-look/)). The primary text was not read. What it requires for children's data and for an app that processes nothing off-device is a question for a Vietnamese lawyer.

## Google Play

| # | Item | State | Notes |
|---|---|---|---|
| G1 | Decide target audience and age bands in Play Console | Owner | Choosing "children" triggers the Families requirements. A mixed audience triggers extra rules (neutral age screen for ads; the app has no ads). |
| G2 | Privacy policy URL on the listing and a link inside the app | Open | Draft: `PRIVACY_POLICY_DRAFT.md`. No in-app link exists yet. Needs a hosted URL. |
| G3 | Data safety form | Open | Facts for the form: no data collected or shared off-device; voice recordings stay on the device. Whether on-device-only data counts as "collected" in Google's definitions is for the owner to confirm in the form guidance. |
| G4 | No advertising SDKs, no advertising id | Ready | No ad or analytics dependency in `pubspec.yaml` (see `docs/LICENSES.md`). Re-check at each release. |
| G5 | Permissions | Ready | Release manifest declares `RECORD_AUDIO` only. Needs a short in-app explanation before the system prompt (verify the current flow). |
| G6 | Target API level and 64-bit | Open | Check the current Play requirement at submission against `flutter.targetSdkVersion`. |
| G7 | Release signing | Owner | Upload key not created. See `RELEASE_ENGINEERING.md`. |
| G8 | Content rating questionnaire | Owner | |
| G9 | Educational claims in the listing | Owner | Do not claim curriculum approval. Say "practice" and "original content". See `CURRICULUM_FRAMEWORK.md`. |
| G10 | Account deletion rules | n/a | No accounts. |
| G11 | Testing track requirements for new developer accounts | Owner | Google may require closed testing before production for some account types. Check the Console. |

## Microsoft Store

| # | Item | State | Notes |
|---|---|---|---|
| M1 | Publisher account and app name reservation | Owner | |
| M2 | MSIX package and identity | Open | Evaluated in `RELEASE_ENGINEERING.md`. Not built. |
| M3 | Privacy policy URL | Open | The app records voice if the child chooses, so answer "yes" to accessing personal information and provide the URL (verify the current question wording). |
| M4 | Capabilities | Open | Microphone capability must be declared in the MSIX manifest. |
| M5 | Age rating (IARC) | Owner | |
| M6 | Kids category and children rules | Owner | Read the current policy section on apps for children before choosing the category. |
| M7 | Accessibility, window sizing, keyboard | Open | See `PLATFORM_VERIFICATION.md`. |
| M8 | Code signing | Owner | The Store signs MSIX packages it distributes. Sideloading needs a certificate. |

## Whole-project items

| # | Item | State |
|---|---|---|
| L1 | Legal review of the policy and of children's-data rules in each target country | Owner |
| L2 | Confirm speaker consent and licences for any recordings | Owner (no recordings yet) |
| L3 | Educator review of content before any claim of educational suitability | Owner (`EDUCATIONAL_REVIEW_GUIDE.md`) |
| L4 | Re-read all store policies at submission date | Owner |
