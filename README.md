____________STILL IN PROGRESS____________

# PocketFlow — Money & Wi-Fi tracker

A responsive, installable web app (PWA) for monthly income, payments and manually entered Wi-Fi usage.

## Features
- Monthly income, payments, net total and activity chart
- Add, edit and delete money records
- Manual Wi-Fi logs in GB or MB, monthly totals and optional data cap
- Currency preference (EGP by default)
- Local storage works immediately, including offline after first load
- Optional private cloud sync across phone and computer using Supabase Auth + Postgres + Row Level Security
- JSON backup export

## Run locally
For a service-worker-enabled preview, serve this folder over localhost (for example, VS Code Live Server). Opening `index.html` directly still runs the tracker, but browser PWA installation and service worker require localhost or HTTPS.

## Enable cloud sync (free Supabase project)
1. Create a project at https://supabase.com/.
2. Open **SQL Editor**, paste all of `supabase.sql`, and run it.
3. Open **Project Settings → API** (or API Keys). Copy the Project URL and the anon/public or publishable key. Never use a `service_role` or secret key in this browser app.
4. Deploy this folder to an HTTPS static host such as GitHub Pages, Netlify, or Cloudflare Pages.
5. Open PocketFlow → Settings, paste the Project URL and anon/publishable key, choose **Connect & sign in**, then enter your email to receive a sign-in link.
6. Open the link on the same browser/device where you started sign-in. Repeat on your phone using the same deployed app URL and email account.

Supabase Auth may require adding your deployed app URL to **Authentication → URL Configuration → Site URL / Redirect URLs**. Add the exact HTTPS origin used by the app.

## Important notes
- Without cloud setup, records stay in that browser/device's local storage.
- With cloud enabled, records are private per signed-in Supabase user (RLS policies in `supabase.sql`).
- Keep your Supabase anon/publishable key public; it is designed for browser use with RLS. Never put a service-role/secret key in the app.
- The Wi-Fi tracker is manual. It does not inspect router traffic or automatically read your ISP account.
- The app uses Supabase JS from jsDelivr and Google Fonts; those online resources may not load while offline, but core app files are cached.
