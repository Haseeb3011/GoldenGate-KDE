# Template: an entry in docs/issues.md

Copy this into `docs/issues.md` under the right section, give it the next free id (`GG-0NN` for the theme
and installer, `DEV-NN` for testing), and add a row to the index table at the top. Keep the
`<a id="..."></a>` line: other docs link to it.

```markdown
<a id="gg-0nn"></a>
### GG-0NN Short title: the symptom, not the fix

- **Found:** date, and how (user report, review, test).
- **Symptom:** what was seen, with the app or screen it happened in.
- **Cause:** why. If unknown, say "not found" and what was ruled out.
- **Fix:** what changed and where (files, functions). Link the decision if one was made.
- **Verified:** how you know it works (render, round trip, the user confirmed).
- **Lesson:** only if it changes how the next change should be made.
- **Related:** other ids.
```

Status goes in the index: **fixed**, **open**, **not a theme bug**, **won't fix**, or **notes**.
