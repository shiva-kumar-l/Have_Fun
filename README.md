# Secret Task

A mobile-first secret mission game starter. Participants already picked their person on paper; they privately register that person in the app, send an anonymous task, and use a room-wide group chat.

## Run locally

```bash
npm install
cp .env.example .env.local
npm run dev
```

The app currently includes a **browser-local demo mode** so you can explore the UI immediately. Room state is stored in localStorage and is not shared across devices.

## Connect Supabase for multiplayer

1. Create a Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL Editor.
3. Copy the Project URL and anon/public key into `.env.local`.
4. Implement the secure data access layer and RLS policies before enabling real multi-device data access.

Environment variables:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

## Deploy to Vercel

1. Push this project to GitHub.
2. In Vercel, choose **Add New → Project** and import the repository.
3. Framework preset: Vite.
4. Build command: `npm run build`
5. Output directory: `dist`
6. Add the two Supabase environment variables in Vercel Project Settings.
7. Deploy.

`vercel.json` contains the SPA rewrite so direct room links load correctly.

## Important implementation note

The included UI is an interactive local demo, not yet a secure production multiplayer backend. It uses localStorage, so different participants/devices will not share rooms or messages. The Supabase client and starter schema are included, but secure guest sessions, RLS policies, database queries, realtime subscriptions, anonymous mission delivery, and final-reveal authorization still need to be implemented before public multiplayer launch. Never expose a Supabase service-role key in browser code.
