# ML2 team space

A shared project space for the ML2 team, built on the same app as Corner.

- Everything is locked (encrypted) on each device with the **team passphrase** before it is saved.
  The database only ever holds locked text.
- Only accounts the owner approves (🔒 menu → Team list) can reach the team space at all.
- Webs and tasks are shared. Each person's Today, plans, notes, history, meeting prep, settings and
  "Only me" items stay in their own space, which only their own login can reach.
- No AI features. No uploads.

Files: `index.html` (the app), `team.js` (lock, sync, team list), `config.js` (where the locked data lives),
`supabase-setup-ml2.sql` (one-time database setup), `_tools/update_app.py` (refresh from Corner).
