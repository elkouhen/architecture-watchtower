---
name: radar
description: Generate today's weekly architecture radar with scripts/run_radar.rb, check the rendering, commit locally and push to origin/master
---
Apply `AGENTS.md` and `radar-architecture.md`. If this skill disagrees with them, they win.
Record the start time (`date +%s`) before step 1.

1. `ruby scripts/run_radar.rb prepare`: the repo must be clean.
2. Qualification: read `brief-qualification.md` once, then `digest.md` once (both are in `.cache/radar/<date>/`). Fill in the candidates in the manifest at `state/radar-runs/<date>.yaml`. Don't call any other model.
3. `ruby scripts/run_radar.rb select`: the selection is deterministic, with 5 to 7 topics as normal and never more than 10. If fewer than 5 topics are eligible, publish what's eligible and write down the factual reason. Never force a weak topic.
4. Writing: fill in the prose only for the selected candidates in the manifest.
   - `reperes` must be a plain string, never a YAML/JSON list.
   - Don't start `fact` or `analyse` with "Fait :" or "Analyse :". The renderer already adds those labels.
5. `ruby scripts/run_radar.rb publish --no-commit`: this renders the report, catalogue, signals and indexes, then runs the validation.
6. Check the rendering in `dist/<date>/radar-architecture.md`:
   - No `Repères de comparaison :` line shows a `[`…`]` array.
   - No label is duplicated (`grep -nE '(Fait|Analyse) :.*\1 :'` must return nothing).
   - The 12 AWS/GCP/IA lanes are all covered, or the incomplete coverage is stated. The open-source quota (50% from 2026-12-06, 33% before) is met, or the exception is explained.
   If anything is wrong: fix the manifest, run `ruby scripts/run_radar.rb replace --allow-dirty --no-commit`, and check again.
7. `ruby scripts/validate_watchtower.rb --report dist/<date>/radar-architecture.md`. If it fails, don't commit.
8. Commit the files listed by `publish` with the message `radar: publish <date> architecture watch` (the repo's existing convention).
9. `git push origin master`.
10. Report: the topics you kept, the commit hash, whether the push worked, and the elapsed time.
