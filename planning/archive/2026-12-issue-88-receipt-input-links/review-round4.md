# Code-check round 4, branch 88 (origin/main 733f871...HEAD 17a7963)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14; table rows and evidence blocks skipped). No standalone, Security or Spreadsheet headings read (about 22 not read).
- `code-check-r.md`: "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "A library call that dispatches on a global option is not a pure function"; "Cross-function consistency for label/string normalization"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "jsonlite writes an empty name as the element's position"; "`cli` reads `{.name}` as a STYLE, not a variable, and a fold can swallow an interpolation". The other headings were not read (about 140).
- `code-check-shell.md`, `code-check-spatial.md`: no heading names a tool or shape this diff uses, so none were read.

index, diff and changed files read from file

## What I ran (detached worktree at 17a7963, removed afterwards)

- `test-crt_receipt_stac.R` (20) and `test-crt_receipt_vectors.R` (9) with `load_all()`, `NOT_CRAN=true`, under `en_US.UTF-8` and `LC_ALL=C`: 0 failed, 0 error, 0 skipped in each.
- `Rscript data-raw/receipt_vectors.R`: tree clean afterwards, so `stac.json` (215 cases) reproduces.
- `receipt_vectors_crosscheck.py` (stacs venv, `-I`) on v1.2.0: 0 mismatches.
- `planning/active/enum/names_marks_locales.R` under both locales: 9 of 9 OK in each (the "18").
- Probes: mixed marks inside one `context.inputs`; the published title of an `unknown`-marked name through crate's JCS and through jsonlite; empty-authority and backslash hrefs in R and Python; mutations of the crosscheck's `USERINFO` and `URL` patterns, each run against the 215 vectors.

## Enumeration audit

**Is the candidate set every operation on a name?** No, one is missing; it does not hide a defect in `crt_receipt_stac()`.

| operation on an input name | in the enumeration? | holds? | evidence |
|---|---|---|---|
| order: `order(stac_name_bytes(names(cin)), method = "radix")` | yes | yes | probe 9/9 per locale |
| lookup: `match()` on `stac_name_bytes()` both sides | yes | yes | probe; a failed lookup would show as an error, so the probe tests it |
| positional reads `cin[[k]]`, `inputs[[at]]` | yes | yes | mark-independent |
| `!nzchar(name)` | no | yes | counts bytes, mark-independent |
| `title = name`: the name is published | **no** | holds by the checklist's rule, writer-dependent | Returned as given, mark included. Under `LC_ALL=C`, an `unknown`-marked é (`c3 a9`) is written as `c3 a9` by `crt_receipt_jcs()`, and as the text `<c3><a9>` by `jsonlite::toJSON()`. This is jsonlite translating through the native locale, in the caller's writer. `code-check-r.md`, "Cross-function consistency…", says to return a stored value as given, so this is not a defect in the function. But "nothing else reads a name" is wrong, and the probe compares hrefs, never titles |
| refusal text (`cli` messages, `paste0` field paths) | yes, as text | yes | round 3 probed braces and styles |

**Does the probe test what it claims?** Mostly. Three limits, none hiding a defect:

1. Each side's names all carry one mark, so the order is never taken over **mixed marks within one `context.inputs`**. I measured latin1 é, UTF-8 Ā and ASCII z in one block. Both locales give z, é, Ā, which is code-point order. Holds.
2. With latin1 on either side, only A, z and é are representable, so 6 of the 18 combinations compare three names, not six.
3. An `unknown` name in a native latin1 session is untested (no such locale here; round 3 already noted it).

The href half covers only UTF-8-marked hrefs from the test source. An `unknown` href holding invalid UTF-8 in a UTF-8 session makes PCRE warn and return FALSE, so it is refused `input_href_not_url` (classed): it fails toward refusal.

## Properties of a published link

| property | stated? | checked? | by what |
|---|---|---|---|
| `rel` is `via` | yes (README, roxygen, mapping row) | yes | vectors, both readings |
| `href` is a URL a reader can fetch | in part. The README pins a shape: lower-case http/https/s3, one or more characters, no ASCII space or control character, no `@` before the first `/ ? #`. No row requires a host | shape only, both readings | vectors pin each refused shape except the empty authority. `https:///Users/someone/a.jpg`, `https://?x` and `s3:///key` are linked by both readings (finding 2). Fetchability itself cannot be checked |
| no credentials in `href` | yes (userinfo refused; signed query documented, owner-accepted) | userinfo by both readings; signed query not (by decision) | vectors pin only the `user:password@` form (finding 1) |
| `href` published verbatim | yes | yes | both readings publish as given |
| `file:checksum` names the bytes the href serves | yes, as a writer's obligation (README l.75, roxygen, research) | no (cannot be without fetching) | The same `mapping.csv` maps a content digest, "not of its file bytes", into the key it reads (finding 3) |
| `file:checksum` present iff `recipe.inputs.<name>` has `sha256` | yes | yes | vectors, both readings |
| `file:size` is the size of those bytes | stated as "its size" | whole number ≥ 0 only; not tied to the bytes | vectors, both readings |
| `title` is the input's name | yes | yes, vectors; R mark: returned as given | see the enumeration audit (title row) |
| order by code point | yes | yes | vectors (astral vs BMP, case), both readings; R marks probed |
| link names an input of the recipe | yes | yes | vectors, both readings |

## Findings

- **[severity: security]** `inst/extdata/receipt/mapping/v1.2.0/stac.json` (written by `data-raw/receipt_vectors.R:507-508`); the claim at `R/crt_receipt_stac.R:9`. The userinfo refusal is right in both readings (`R/crt_receipt_stac.R:213-214`, `data-raw/receipt_vectors_crosscheck.py:98`), but the vectors pin one form of it: `https://user:secret@…`, refused, and `@` in a path, accepted. Measured by mutating the crosscheck's `USERINFO` and running all 215 cases:
  - `[a-z0-9]+://[^/?#@:]*:[^/?#]*@` refuses only `user:password@`, and passes 215/215. Such a reading publishes `https://<token>@host/…`, the common token-in-userinfo form.
  - `[a-z0-9]+://[^/]*@` ignores the `?`/`#` boundary, and passes 215/215. It wrongly refuses `https://h/a?q=a@b`, which the README accepts.

  stacs runs the vectors, not crate's R tests, which carry `s3://key@bucket/a.tif` and `?q=a@b`. So the sentence "every implementation … runs the vectors …, so two of them agree on every item" does not hold on this guard, and the direction that diverges publishes a credential. Remedy: add the R test's two states to `href` in `receipt_vectors.R`, plus `https://token@host/a.jpg` and an `@` after `#` (v1.2.0 is unreleased).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `R/crt_receipt_stac.R:213`, `data-raw/receipt_vectors_crosscheck.py:96`, `inst/extdata/receipt/mapping/v1.2.0/README.md:47`. The URL guard accepts an empty authority. `https:///Users/someone/a.jpg`, `https://?x`, `https://#f` and `s3:///key` are all linked by both readings (measured). The README row calls a refused href "not a URL a reader can fetch", and the R comment justifies the guard by a local path that "publishes the writer's machine". `https:///Users/someone/a.jpg` is a host-less URL with nothing to fetch, and it publishes exactly such a path. A scheme-plus-characters shape stands in for "fetchable", and no vector pins either answer: a reading that refuses the empty authority (`(https?|s3)://[^/?#\x00-\x20\x7f][^\x00-\x20\x7f]*`) also passes 215/215. So two readings that disagree on it both conform. Remedy: require a non-empty authority (the first character after `://` not `/`, `?` or `#`) in both readings, the README row and the mapping note, with a vector.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `inst/extdata/receipt/mapping/v1.2.0/mapping.csv:21` against `:46` and `README.md:75`. One mapping file gives `recipe.inputs.<name>.sha256` two meanings. Row 21, carried unchanged from v1.1.0, tells floodplains to write its `inputs.{name}_content_sha256` there: "a digest of the input's content (a DEM's cells, a network's segments), not of its file bytes". The new link row 46 publishes that key as the link's `file:checksum`, and README l.75 says it "names exactly the bytes the `href` serves". `crt_receipt_migrate()` writes no `context.inputs`, so no migrated receipt is affected today. A floodplains writer converging forward by this mapping (`provenance.md` rule 10), and recording where it fetched its DEM as `href`, would publish a `file:checksum` that no download of that URL matches, which a reader verifying the file reads as corruption. Remedy, for the owner: map the content digest elsewhere for a non-migrated writer, or state in the link row and README that an input whose `sha256` is a content digest must carry no `href`.
  - **Rule:** code-check.md "Written data outlives the fix"
