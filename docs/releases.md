# Releases

Elenchus uses SemVer: `MAJOR.MINOR.PATCH`. Additive commands and modes bump MINOR;
bug fixes bump PATCH. Breaking command, hook, or persisted-state changes bump MAJOR
Never change an existing tag.

The core is one release across Claude Code, Codex, and Vibe. Keep `version` identical in:

- `plugins/elenchus/.claude-plugin/plugin.json`
- `plugins/elenchus/.codex-plugin/plugin.json`
- `plugins/elenchus/plugin.json`

Tags are `v<version>`.
The packaging tests reject mismatched core versions and invalid version numbers.

To release:

1. Update the affected manifests and add a dated entry to `CHANGELOG.md`. Include
   user-visible changes, migration steps, and checks that still need real hosts.
2. Run the checks below without piping away their exit codes. GitHub Actions runs the
   Python checks on pushes and pull requests. Manifest validation also runs locally when the Claude CLI is available.
3. Commit, push, wait for CI, and then create an annotated tag matching the manifest.
   Push that tag explicitly. Never force-push release history.

```sh
python3 plugins/elenchus/tests/test_plugin.py || exit 1
claude plugin validate . || exit 1
claude plugin validate plugins/elenchus || exit 1

# Example, after the matching manifests and changelog are committed and CI passes:
git tag -a v1.0.0 -m 'Elenchus 1.0.0'
git push origin v1.0.0
```

Codex caches installed plugins. Refresh the installed copy after a release using
`codex plugin remove elenchus@elenchus` and `codex plugin add elenchus@elenchus`.
Restart open host sessions. Trust prompts and the always-on flag remain the user's
choices; a release must not enable them automatically.
