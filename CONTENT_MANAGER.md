# English Academy 6.0 — Content Manager

## Public lesson library

The existing `lessons.json` is the authoritative public curriculum. For new textbook lessons, extend its `lessons` array; keep schemaVersion and existing IDs unchanged. Each lesson can contain categories of words (`id`, `en`, `pl`, `emoji`, `difficulty`, `examples`), grammar topics with questions and hints, and review sets referencing word/question IDs. Never include pronunciation exercises unless the owner explicitly requests them. Preserve the existing lessons, especially their stable IDs, because progress references them. Validate JSON and run `node tests/unit.cjs` before publishing. Do not copy private collections into the public JSON.

## Private collections

In the app, sign in, choose a learner, open My Collections, and create or edit a collection. Enter one English–Polish pair per line using `English – polski`, tab, semicolon or pipe. Click Add to preview, correct the rows, and confirm. Existing pairs retain IDs when new words are added. Substantive changes to a pair create a new ID so the old mastery result is not misattributed. Screenshots may be selected in batches of four images (PNG, JPEG, WebP; 3 MB each). Add notes and exclusions before AI analysis. The result is a draft that must be reviewed before saving. Images are not stored in the database; AI sends them to the selected provider only on explicit request. Do not upload personal information. Existing private collections are not public GitHub content.

Signed-in collections, learner profiles and progress are protected by RLS. The local mode remains separate; use the explicit Import local progress action after signing in to create a cloud copy of a local profile. No local originals are deleted. If a cloud write conflicts with another device, the app refuses to overwrite a newer revision; use the recovery JSON export and reload, rather than blindly replacing cloud data. A local collection is only available in that browser until it is imported.

## Database and Edge Functions

Project: `uyulngjacyeygfjepedg`. The add-only collection migration is in `supabase/migrations`. Existing learner_profiles and learner_progress remain intact. The browser discovers the intentionally public anon key from `academy-config`; no API key is committed. `analyze-collection` validates the access token using Supabase Auth before handling images. It is disabled without explicit server-side configuration. The quota RPC is callable only by the service role. Global limits are 20 requests per UTC calendar month and 5/day. Failed provider requests also consume the quota. These are request limits, not an absolute provider billing cap.

To finish enabling the AI feature after owner approval, create a restricted project API key in OpenAI Platform (not ChatGPT), set the project budget alert to $2/month and disable unnecessary capabilities. In Supabase Edge Function Secrets add `OPENAI_API_KEY`, `ACADEMY_AI_ALLOWED_USERS` (comma-separated UUIDs of explicitly approved registered users) and `ACADEMY_AI_ENABLED=true`. Do not send the key in chat or commit it to GitHub. Set `ACADEMY_AI_ENABLED=false` to stop requests immediately. Review provider usage and pricing periodically; the provider budget may be an alert, not a hard cap. Model: gpt-5.4-mini, max 3000 completion tokens, max 4 images, max 20k input characters. Provider must be configured before real AI calls can be tested.

For signup/password reset, configure Supabase Authentication > URL Configuration: Site URL and allowed redirect `https://kochman-k.github.io/english/`. Email confirmation requires the account's inbox; test with an actual account. For production email volume consider SMTP, but do not enable paid services without owner approval.
