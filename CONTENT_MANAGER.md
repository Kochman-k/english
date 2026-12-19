# English Academy 6.1 — Content Manager

## Workflow for ChatGPT / GitHub

Repository: Kochman-k/english, branch main. The public app is at https://kochman-k.github.io/english/.

When the owner sends new vocabulary, photos of a textbook, or a collection export in chat:
1. Read the current `lessons.json` from GitHub before editing.
2. Transcribe the requested English–Polish words, respect notes and exclusions, and keep the original lesson and category IDs. Do not duplicate existing pairs.
3. For textbook grammar, add original practice questions, clear hints in Polish, accepted answers and stable IDs. Do not add pronunciation unless explicitly requested.
4. Preserve all prior lessons and progress references. Validate the catalog and run `node tests/unit.cjs` before publishing. Commit the updated `lessons.json` to main and report what changed.
5. Never include a student's statistics, profile details, credentials or private data in the public repository. Publish a local collection only when the owner sends its vocabulary for publication.

## Public lesson library

The existing `lessons.json` is the authoritative public curriculum. For new textbook lessons, extend its `lessons` array; keep schemaVersion and existing IDs unchanged. Each lesson can contain categories of words (`id`, `en`, `pl`, `emoji`, `difficulty`, `examples`), grammar topics with questions and hints, and review sets referencing word/question IDs. Never include pronunciation exercises unless the owner explicitly requests them. Preserve the existing lessons, especially their stable IDs, because progress references them. Validate JSON and run `node tests/unit.cjs` before publishing. Do not copy private collections into the public JSON.

## Local learning and collections

Version 6.1 uses only the local Olek profile, with no login, AI, or cloud requests. An existing local profile named Olek (or Aleksander) retains its ID, collections and statistics. Other local profiles and Supabase records are not deleted. Cloud-only progress is not automatically transferred.

In My Collections, create or edit a named collection, enter one English–Polish pair per line using `English – polski`, tab, semicolon or pipe, add to preview, correct and save. Existing pairs retain IDs when new words are added. Substantive changes to a pair create a new ID so the old mastery result is not misattributed. Use “Pobierz słówka do publikacji” to download a vocabulary-only JSON file and send it in chat for a GitHub update. Local browser edits do not automatically update GitHub: do not embed a GitHub write token in HTML or local storage.

## Supabase / AI paused

The previous database and functions remain available for future development; the 6.1 frontend does not use them. To turn off old AI clients too, set `ACADEMY_AI_ENABLED=false` in Supabase secrets. Never expose API keys in GitHub or chat. Do not activate paid services without owner approval. Prior setup instructions are available in Git history.
