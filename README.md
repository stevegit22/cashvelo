# PocketFlow — Personal Finance & Wi-Fi Tracker

PocketFlow is a responsive personal finance and Wi-Fi usage tracker for the browser and Android. It includes optional Supabase cloud sync so you can use the same account across devices.

> **Project status:** Active development. Features and setup instructions may change as the app is improved.

## Open PocketFlow

- **Web app:** https://stevegit22.github.io/pocketflow/
- **Android APK releases:** https://github.com/stevegit22/pocketflow/releases
- **Source code:** https://github.com/stevegit22/pocketflow

For the newest Android build, open **Releases** and download the APK attached to the latest release. Only install APKs from a source you trust.

## Features

### Money tracking
- Record income and payments/expenses.
- Add, edit, and delete transactions.
- View monthly income, expenses, and net balance.
- Choose a currency (EGP is the default).
- Add descriptions to transactions.
- Search transactions.

### Budgets and savings goals
- Set a monthly spending budget.
- Create and track savings goals.
- Review progress toward your targets.

### Analytics and backups
- View spending analytics and category breakdowns.
- Export transaction data as CSV for use in spreadsheet apps.
- Export a JSON backup of your PocketFlow data.

### Wi-Fi / data tracker
- Manually log data usage in GB or MB.
- View monthly usage totals.
- Set an optional monthly data limit.

### Accounts and cloud sync
- Use Local mode to keep records on the current browser/device.
- Optionally connect Supabase for account sign-in and cloud sync.
- Sign in with an email address and password.
- Use the same account on your PC and phone to access synced records.

### App experience
- Responsive layout for desktop and mobile.
- Installable web app (PWA) on supported browsers.
- Android APK wrapper distributed through GitHub Releases.
- Service-worker caching for previously loaded app files and supported offline use.

## Getting started

1. Open the [PocketFlow web app](https://stevegit22.github.io/pocketflow/).
2. Explore Overview, Income & Payments, Wi-Fi Tracker, Budgets & Goals, Analytics, and Settings.
3. Add your records.
4. In Local mode, records stay in that browser on that device.
5. To access records across devices, configure Supabase and sign in with the same account on each device.

## Install PocketFlow

### Android (APK)

1. Open the [PocketFlow GitHub Releases](https://github.com/stevegit22/pocketflow/releases).
2. Open the latest release.
3. Download its APK file.
4. Open the downloaded APK on your Android device.
5. If Android asks, allow installation from that source, then complete installation.
6. Open PocketFlow and sign in to your account if cloud sync is configured.

Android may show a security warning for apps installed outside the Play Store. Only install an APK you have obtained from the official PocketFlow repository.

### iPhone and iPad (web app / PWA)

PocketFlow can be added to the iPhone or iPad Home Screen as a web app. This is **not a native iOS IPA**.

1. Open Safari on your iPhone or iPad.
2. Visit https://stevegit22.github.io/pocketflow/.
3. Tap the **Share** button.
4. Choose **Add to Home Screen**. If the option is not visible, scroll through the share actions.
5. Confirm the name and tap **Add**.
6. Launch PocketFlow from its new Home Screen icon.

The PWA uses iOS Safari's web-app capabilities. Some native iOS features and background behavior may differ from a native App Store app. An IPA is not currently provided.

### Desktop browser

Open https://stevegit22.github.io/pocketflow/ in a supported browser. If the browser offers an install option, you can use it to add PocketFlow to your desktop or app launcher.

## Cloud sync setup (Supabase)

PocketFlow uses Supabase Auth and a Postgres table for optional cross-device sync.

1. Create a project at [Supabase](https://supabase.com/).
2. In the Supabase dashboard, open **SQL Editor**.
3. Paste the full contents of `supabase.sql` and run it. This creates the records table and its Row Level Security (RLS) policies.
4. Open **Project Settings → API** (or **API Keys**). Copy the Project URL and the anon/public or publishable key.
5. Never put a Supabase `service_role` key or secret key in this browser app.
6. In PocketFlow, open **Settings** and enter the Project URL and public/publishable key if they are not already configured.
7. Create an account or sign in using your email address and password.
8. Sign in on your other devices using the same account.

### Supabase authentication notes

- PocketFlow uses email + password authentication.
- New-account creation may require email confirmation if **Confirm email** is enabled in Supabase Auth settings.
- If confirmation is disabled, account creation can sign in immediately, depending on the Supabase project configuration.
- If password recovery is needed, use the password reset option in the app.
- In Supabase **Authentication → URL Configuration**, make sure the deployed app URL is included in the allowed redirect URLs if your authentication settings require it.

### Privacy and data isolation

- Enable RLS on the Supabase records table and use policies that restrict each record to its owning authenticated user.
- Run the supplied `supabase.sql` file before relying on cloud sync.
- The anon/public/publishable key is intended for client-side use only when RLS is correctly configured.
- Never publish a service-role or secret key.
- Keep your account password private.

## Run the project locally

You can run PocketFlow from a local web server, such as VS Code Live Server.

1. Download or clone this repository.
2. Open the project folder in your editor.
3. Start a local web server for the folder.
4. Open the local URL shown by the server.

Opening `index.html` directly may allow basic local use, but service workers and PWA installation require localhost or HTTPS.

## Deploy with GitHub Pages

This repository is configured for GitHub Pages.

1. Push your changes to the `main` branch.
2. Open the repository's **Actions** tab and wait for the Pages workflow to finish successfully.
3. Visit https://stevegit22.github.io/pocketflow/.
4. If the new version does not appear, use the force-refresh steps below.

## Android APK build and release

The repository includes an Android GitHub Actions workflow at `.github/workflows/android-release.yml`.

- The workflow builds the Android debug APK.
- It can run automatically for relevant changes or be started manually from **Actions** using **Run workflow**, if enabled.
- When the workflow completes successfully, check the run summary and the [Releases page](https://github.com/stevegit22/pocketflow/releases) for the APK.
- A workflow starting or showing a warning does not mean the APK is ready; wait for a successful completed run and confirm that the release asset is present.

## Troubleshooting: refresh and cached versions

PocketFlow uses a service worker so it can load cached app files when offline. Sometimes Chrome may continue displaying an older cached version after a deployment.

**Normal refresh:** Press `Ctrl + R` or click the browser refresh button.

**Force refresh (use when the app looks outdated or a normal refresh does not show the latest update):**

- **Windows / Linux Chrome:** Press `Ctrl + Shift + R`.
- **Mac Chrome:** Press `Cmd + Shift + R`.

A force refresh asks the browser to reload page resources instead of relying on its normal cached copies. It is a troubleshooting step, not something you should need after every visit.

If the app still looks old:

1. Confirm the latest GitHub Pages deployment completed successfully in the repository's **Actions** tab.
2. Open the web app and perform one force refresh.
3. Close the PocketFlow tab, open it again, and check the version.
4. Do not clear all browser data or site storage as a first step; that can remove locally saved records.

## Important notes and limitations

- Local records are stored per browser/device. They do not automatically move to another device unless cloud sync is configured and you are signed in.
- Before clearing browser data, changing browsers, or resetting a device, export a JSON backup.
- Keep a separate backup of important data; cloud sync is not a substitute for an independent backup.
- The Wi-Fi tracker is a manual usage log. It does not read router traffic or automatically connect to an ISP account.
- Supabase JS is loaded from jsDelivr. Google Fonts may also require an internet connection.
- Offline availability depends on the app having been loaded and cached previously; some features still require an internet connection.
- PocketFlow is a personal tracking tool, not a bank account or financial institution.
- iPhone installation is currently through Safari's **Add to Home Screen** PWA option; there is no native IPA release.

## Repository

Source code, issues, and updates: https://github.com/stevegit22/pocketflow
