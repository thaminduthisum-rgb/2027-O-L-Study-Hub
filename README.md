# O/L STUDY HUB

Sinhala-first, mobile-first O/L study companion built with Next.js, TypeScript, Tailwind CSS and Supabase-ready architecture.

## Included in this delivery

- Responsive dashboard and mobile bottom navigation
- Local demo login flow, profile editing and browser persistence
- Daily tasks with completion, XP and stars
- Focus timer with study/break modes
- Smart timetable generation algorithm and server API fallback
- Grade 10/11 subject catalogue UI (content is intentionally not fabricated)
- Progress, achievements, settings, WhatsApp admin contact
- Supabase SQL schema for profiles, subjects, lessons, resources, timetables, tasks, sessions, goals, rewards, achievements, calendar, bookmarks, notes, announcements and admin roles
- Supabase email/password sign-in when configured

## Requirements

- Node.js 20.9+
- A Supabase project for online accounts and persistent multi-device data

## Run locally

1. Extract the ZIP.
2. Install Node.js 20.9 or newer.
3. In the project folder run `npm install`.
4. Copy `.env.example` to `.env.local`.
5. Add your Supabase project URL and anon key.
6. In Supabase SQL Editor, run `supabase/schema.sql`.
7. Run `npm run dev` and open `http://localhost:3000`.

If Supabase environment variables are absent, the UI runs in local demo mode. Demo data is stored in that browser only and is not a real cloud account.

## Supabase authentication setup

- Enable Email provider in Supabase Authentication.
- Configure Site URL and allowed redirect URLs.
- Add Google OAuth credentials in Supabase Authentication > Providers > Google.
- For phone OTP, enable Phone provider and configure an SMS provider in Supabase. Do not hardcode OTPs or provider secrets.
- Create a profile row after signup using a trusted server-side trigger or authenticated server action.

## AI timetable

`POST /api/timetable` accepts JSON such as:

```json
{
  "availableFrom":"16:00",
  "availableTo":"20:00",
  "busy":[{"start":"17:00","end":"18:00","label":"Tuition"}],
  "subjects":["Mathematics","Science"],
  "sessionMinutes":30,
  "breakMinutes":5
}
```

Without an AI key it uses `lib/scheduler.ts`. An optional server-only `AI_API_KEY` and `AI_API_URL` may be configured. Review provider model compatibility and output validation before production use.

## Important production work still required

This is a complete project foundation and functional interactive MVP, not a claim that every requested production feature is finished or security-audited. Before public launch:

- Connect every screen's read/write operations to Supabase tables (the current demo task/profile state is browser-local).
- Implement Google OAuth, phone OTP verification, password reset, account deletion and secure profile provisioning.
- Add a trusted admin invitation/provisioning flow; never let users grant themselves admin roles.
- Add full onboarding forms and save all timetable constraints.
- Persist calendar events, study sessions, rewards and lesson progress to Supabase.
- Add real verified syllabus data, lesson names, notes and resource links through the admin content tools.
- Add file storage policies, backups, privacy policy and terms reviewed for your deployment.
- Add automated tests, accessibility checks, rate limits, server-side input validation and security review.
- Configure PWA service worker/offline caching and push notifications if required.

## Deployment

Deploy to Vercel or another Node-compatible host. Set all `.env.example` variables in the host's server environment. Never expose `SUPABASE_SERVICE_ROLE_KEY` or `AI_API_KEY` in `NEXT_PUBLIC_*` variables. Run `npm run build` before deployment.

Developer credit: **O/L STUDY HUB Developer**
