# Findings — Read form history through mm (#87)

## Issue context

**If we do it:** `data-raw/forms_read-history.R` reads Mergin Maps through [mm](https://github.com/NewGraphEnvironment/mm), a public R client for Mergin Maps, and no longer reaches into another package's internals with `:::`. **If we never do:** the script stops running when the functions it calls are removed from the package that holds them now, which follows once their callers have switched to mm.

## Problem

The script calls eight Mergin functions, each of which now has an mm counterpart. Three are internals reached with `:::`, because the exported functions did not return what the script needed:

| line | the call today does | in mm (>= 0.2.0) |
|---|---|---|
| 102-103, 131 | runs the client's Python helper for the raw version record: `user_agent`, `changes$updated[].diff`, `changesets[[path]]$summary` | `mm::mm_changeset()`: `user_agent`, `author` and `created` are attributes, and the `diff` and `geodiff` columns say which updates were pushed as a geodiff and carry that diff's summary |
| 163 | downloads a GeoPackage the server rebuilt from geodiffs, without the checksum check | `mm::mm_file_get(version =)` returns such a file for a version that changed it (mm 0.1.0) |
| 302, 304, 311, 329, 363 | workspaces, list, history, changeset, file_get | `mm::mm_workspaces()`, `mm_list()`, `mm_history()`, `mm_changeset()`, `mm_file_get()` |

Each exported call keeps its arguments; only the name changes (`<prefix>_mergin_<name>()` to `mm::mm_<name>()`).

## Proposed

- Swap the five exported calls for their mm names.
- Build the raw-record fields the script reads from `mm::mm_changeset()`'s attributes and columns, and drop the helper call and the `py_bin`/`py_script` lookups.
- Fetch rebuilt files with `mm::mm_file_get()`, keeping the script's own `PRAGMA integrity_check`, and drop the unverified download.
- Check the result against the cached history: the client string, the geodiff flags and summaries, and every rebuilt file the cache holds should come back the same. Measured on a sample when mm 0.1.0 was built, 12 of 12 rebuilt fetches returned and the client string matched the raw read.

## Errors Encountered

| Error | Resolution |
|-------|------------|
