# PocketFlow — Money & Wi-Fi Tracker

PocketFlow is a responsive personal finance and Wi-Fi usage tracker. It works in a desktop browser and on mobile, with optional Supabase cloud sync so the same account can be used across devices.

> **Project status:** In active development. Features and setup instructions may change as the app is improved.

## Open PocketFlow

- **Web app:** https://stevegit22.github.io/pocketflow/
- **Android APK releases:** https://github.com/stevegit22/pocketflow/releases

For the latest Android APK, open the Releases page and download the APK attached to the newest release.

## Features

### Money tracker
- Record income and payments/expenses.
- Add, edit, and delete entries.
- View monthly income, payments, and net balance.
- Browse activity and monthly summaries.
- Choose your preferred currency (EGP is the default).
- Add an optional description to a transaction.

### Wi-Fi / data tracker
- Manually log data usage.
- Enter usage in GB or MB.
- View monthly usage totals.
- Set an optional monthly data limit.

### Storage, accounts, and backup
- Local mode saves records in the current browser/device.
- Optional Supabase authentication and cloud database sync.
- Sign in with an email address and password.
- Use the same account on your PC and phone to access synced records.
- Export a JSON backup of your records.

### App experience
- Responsive layout for desktop and mobile screens.
- Installable web app (PWA) on supported browsers.
- Core app files can be cached for offline use after the app has loaded.
- Android APK wrapper is available from GitHub Releases.

## Getting started

1. Open the [PocketFlow web app](https://stevegit22.github.io/pocketflow/).
2. Use the navigation to open Overview, Income & Payments, Wi-Fi Tracker, or Settings.
3. Add your records. In Local mode, they are saved in that browser on that device.
4. To use cloud sync, configure Supabase as described below, then sign in with the same email and password on each device.

## Cloud sync setup (Supabase)

PocketFlow uses Supabase Auth and a Postgres table for optional cross-device sync.

1. Create a project at [Supabase](https://supabase.com/).
2. In the Supabase dashboard, open **SQL Editor**.
3. Paste the full contents of `supabase.sql` and run it. This creates the records table and its Row Level Security (RLS) policies.
4. Open **Project Settings → API** (or **API Keys**). Copy the Project URL and the anon/public or publishable key.
5. Never use a Supabase `service_role` key or secret key in this browser app.
6. In PocketFlow, open **Settings** and enter the Project URL and public/publishable key if they are not already configured.
7. Use the email and password fields to create an account or sign in.
8. Repeat sign-in on your phone using the same account.

### Supabase authentication notes

- PocketFlow uses email + password sign-in.
- New-account creation may require email confirmation if **Confirm email** is enabled in Supabase Auth settings.
- If confirmation is disabled, account creation can sign in immediately (depending on the Supabase project configuration).
- If password recovery is needed, use the password reset option in the app.
- In Supabase **Authentication → URL Configuration**, make sure the deployed app URL is included in the allowed redirect URLs if your authentication settings require it.

### Privacy and data isolation

- The Supabase table should have RLS enabled and policies that restrict each record to its owning authenticated user.
- Run the supplied `supabase.sql` file before relying on cloud sync.
- The public/anon/publishable key is intended for client-side use only when RLS is correctly configured.
- Never publish a service-role or secret key.
- Keep your account password private.

## Run the project locally

You can run the project from a local web server, such as VS Code Live Server.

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

## Troubleshooting: refresh and cached versions

PocketFlow uses a service worker so it can load cached app files when offline. Sometimes Chrome may continue displaying an older cached version after a deployment.

**Normal refresh:** Press `Ctrl + R` or click the browser refresh button.

**Force refresh (use when the app looks outdated or a normal refresh does not show the latest update):**

- **Windows / Linux Chrome:** Press `Ctrl + Shift + R`.
- **Mac Chrome:** Press `Cmd + Shift + R`.

A force refresh tells the browser to reload the page resources rather than relying on its normal cached copies. It is a troubleshooting step, not something you should need after every visit. The service worker is configured to check the network first and use cached files when offline.

If the app still looks old:
1. Confirm the latest GitHub Pages deployment completed successfully in the repository's **Actions** tab.
2. Open the web app and perform one force refresh.
3. Close the PocketFlow tab, open it again, and check the version.
4. Do not clear all browser data or site storage as a first step; that can remove locally saved records.

## Important notes

- Local records are stored per browser/device. They do not automatically move to another device unless cloud sync is configured and you are signed in.
- Before clearing browser data, changing browsers, or resetting a device, export a JSON backup.
- The Wi-Fi tracker is a manual usage log. It does not read router traffic or automatically connect to an ISP account.
- Supabase JS is loaded from jsDelivr. Google Fonts may also require an internet connection.
- Offline availability depends on the app having been loaded and cached previously.
- PocketFlow is a personal tracking tool, not a bank account or financial institution.

## Repository

Source code, issues, and updates: https://github.com/stevegit22/pocketflow
