# App Store listing draft

Use this copy in App Store Connect. Keep every claim limited to local planning. No website is required. Host the privacy and support pages on the public GitHub repo.

Leave **Marketing URL** blank.

## Name

Drop27Payment

## Subtitle

Bill planner for irregular income

## Promotional text

Plan bills around the money you actually have. Drop27Payment stays on your iPhone and never connects to your bank.

## Description

Drop27Payment helps you plan bills around irregular income.

Enter the money you have, the bills you need to pay, and income you expect to receive. The app shows what is still due from your own entries. Expected income stays separate until you mark it received.

What you can do:

- Add bills with due dates, amounts, and optional reminders
- Record payments you already made
- See upcoming bills on Today and Plan
- Keep a local backup file
- Clear all app data from Settings

Drop27Payment does not create an account, connect to a bank, move money, or give financial advice. Amounts come from your entries.

## Keywords

bills,planner,budget,income,reminders,due dates,offline,personal finance

## Category

Primary: Finance  
Secondary: Productivity

## Copyright

2026 Patrick Jones Collado

## Privacy Policy URL

Canonical, after these files are on `main`:

https://github.com/pjcollado25/harbor/blob/main/docs/app-store/privacy-policy.md

Currently live on `develop`:

https://github.com/pjcollado25/harbor/blob/develop/docs/app-store/privacy-policy.md

## Support URL

Canonical, after these files are on `main`:

https://github.com/pjcollado25/harbor/blob/main/docs/app-store/support.md

Currently live contact page:

https://github.com/pjcollado25/harbor/issues

After `support.md` is public, use that page as the Support URL. It names the developer and points to the issues page as the contact method.

## Marketing URL

Leave blank.

## Age rating

Suggested answers for a 4+ rating:

- Violence, sexual content, profanity, horror, drugs, gambling, contests: None
- Medical or treatment information: None
- Unrestricted web access: No
- User-generated content in the app: No

## Privacy nutrition label

Data Not Collected

The app stores planner data on device. It has no account, analytics, ads, tracking, or bank connection.

## Export compliance

Uses encryption: No  
`ITSAppUsesNonExemptEncryption` is already `false`.

## Screenshots

Required iPhone set: iPhone with Dynamic Island (medium display), `1206×2622` portrait.

Current listing captures, RGB PNG with no transparency:

- `docs/app-store/screenshots/01-today.png`
- `docs/app-store/screenshots/02-plan.png`
- `docs/app-store/screenshots/03-bills.png`
- `docs/app-store/screenshots/04-activity.png`
- `docs/app-store/screenshots/05-settings.png`

Optional extras: Settings legal, Privacy Policy, and Contact support.

If iPad remains enabled, also capture 13-inch iPad screenshots.

## App Review notes

Drop27Payment is a local bill planner. It does not create accounts, connect to banks, process payments, or provide financial advice. There is no login. Reviewers can complete onboarding, add a bill, record a payment, and open Settings to read the Privacy Policy, contact support, export, or clear local data. Notification permission is optional and requested only after an in-app explanation. All amounts are entered by the user. Public privacy and support pages are hosted on the GitHub repository because the app has no separate website.

## Before submit

1. Put `docs/app-store/privacy-policy.md` and `docs/app-store/support.md` on `main` so the canonical URLs load.
2. Paste the listing fields above into App Store Connect.
3. Upload current iPhone screenshots.
4. Decide whether v1 stays available on iPad.
5. Archive, TestFlight, and test on a physical iPhone.
