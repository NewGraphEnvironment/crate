# Code-check round 3, branch 88 (origin/main 733f871...HEAD cd21af4)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14; table rows and evidence skipped); from the standalone rules, "Percent-encode a URL at construction, not at consumption"; from Security, "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". The other standalone headings were not read (about 12), nor the Spreadsheets and PDFs headings (5).
- `code-check-r.md`: "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "A library call that dispatches on a global option is not a pure function"; "Cross-function consistency for label/string normalization"; "`cli` reads `{.name}` as a STYLE, not a variable, and a fold can swallow an interpolation"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other". The other headings were not read (about 125).
- `code-check-shell.md`, `code-check-spatial.md`: no heading names a tool or shape this diff uses, so none were read.

## What I ran (in a detached worktree at cd21af4, since removed)

- `test-crt_receipt_stac.R` and `test-crt_receipt_vectors.R` with `load_all()` and `NOT_CRAN=true`, under `en_US.UTF-8` and under `LC_ALL=C`: 0 failed, 0 errors, 0 skipped in each (19 and 9 tests).
- `Rscript data-raw/receipt_vectors.R`: the tree was clean afterwards, so v1.2.0 `stac.json` (213 cases) reproduces byte for byte at HEAD.
- `receipt_vectors_crosscheck.py` (stacs' venv, `-I`): 0 mismatches on mapping v1.1.0 (142) and v1.2.0 (213).
- Probes of `crt_receipt_stac()` on receipts built in memory: names and hrefs holding `{`, `}` and `{.emph b}` in every refusal that interpolates them (each kept its classed code); names in each encoding mark, matched across `recipe.inputs` and `context.inputs`, in both locales (finding 1); an href with userinfo and a signed query string (finding 2).

## Mechanism

Both readings are written from one prose and run on one file, the JSON that R wrote. So the
crosscheck can only find where the two readings differ in logic on values both parsers return
identically. It cannot see two kinds of thing. (a) What R does outside that shared value:
jsonlite's writer before the file, jsonlite's reader on the way in, and state that JSON cannot
carry, which is encoding marks, the session locale and `NA`. A receipt built or edited in memory
reaches `crt_receipt_stac()` with all three. (b) A property neither reading was told to check,
because two readings of one sentence agree by construction. The candidate in the brief is (a)
and holds. Rounds 1 and 2 were (a), except the `file:` URI, which was (b). This round finds one
more of each.

| place | holds? | evidence |
|---|---|---|
| link order, `order(keys, method = "radix")` (`R/crt_receipt_stac.R:199-203`) | holds | latin1 converted, all marked `"bytes"`; the native-encoding test passes under C and UTF-8. An `unknown` name in a native latin1 session would order by latin1 bytes; no such locale on this host, not measured |
| name lookup, `match(name, names(inputs))` (`:224`) | **no** | finding 1: it compares with locale-dependent translation, not the byte keys the order uses |
| href guard, NUL | holds as declared | jsonlite cuts at U+0000; README puts it outside the contract, the R class starts at `\x01`, #89 tracks the reader |
| href guard otherwise, PCRE `\z` vs `fullmatch` | holds | both refuse upper-case scheme, `file:`, space, newline, `https://`; both accept non-ASCII, which the README's "ASCII" wording allows |
| href guard, what it is for | **no** | finding 2: userinfo and signed query strings pass and are published |
| input `bytes`, writer at 2^53 | holds | state dropped for the input path; v1.1.0's parts case accepted as is |
| input `bytes`, reader | holds | both read numbers as doubles (`parse_int=float`), as `vectors/v1.0.0/README.md` prescribes; 1e400 is Inf in both and refused |
| input `sha256`, TRE `$` vs `fullmatch` | holds | the newline state is in the vectors and both refuse it |
| empty name `""` | holds | sentinel on write, positional read in R; case present, both give `input_not_in_recipe` |
| empty asset key, empty asset href (#65) | holds | sentinel on write; both cases present and both readings refuse |
| `NA` as absent for `href` and `bytes` (`stac_absent`) | holds | R only; JSON cannot carry it, and it behaves as `null` does |
| refusal messages interpolating a name or href (cli) | holds | probed with braces and a cli style in each; every refusal kept its class and code |
| writer: `crt_receipt_write()` passes `context.inputs` through, `publish = TRUE` included | holds | a bad href is refused when the item is built, before anything is published from it; the receipt itself is not checked (see finding 2's remedy) |
| prose: README `input_href_not_url` row and order sentence, `mapping.csv` note, roxygen "by code point", CHANGELOG "every v1.1.0 case gives the same item" | holds, except the URL wording finding 2 names | regenerated vectors identical; crosscheck 0 on 142 and 213 |

## Findings

- **[severity: fragile]** `R/crt_receipt_stac.R:224` (`at <- match(name, names(inputs))`). Round 2 fixed the link order by normalising names into byte keys: latin1 converted to UTF-8, everything marked `"bytes"`. The lookup that pairs a `context.inputs` name with its `recipe.inputs` entry does not use those keys. It calls `match()` on the names as given, and `match()` translates through the session's locale. Measured with é as `c3 a9` marked `UTF-8` (as jsonlite gives it) on one side and the same bytes marked `unknown` (as `basename()`/`list.files()` give it) on the other. Under `LC_ALL=C` the input is refused `input_not_in_recipe` in both directions. Under `en_US.UTF-8` it is linked. A latin1-marked é against the `unknown` é is refused under C as well. So reading a receipt from disk and adding a `context.inputs` (or `recipe.inputs`) entry named from a file name, which is the in-memory shape the roxygen example and the tests use, gives a refusal in a C-locale CI container and a link on a laptop. Two sides of one comparison normalise differently. Neither the vectors nor the crosscheck can show this, because a JSON name carries no encoding mark. Remedy: build the byte keys once for both `names(cin)` and `names(inputs)` (the same latin1 conversion, then `"bytes"`) and `match()` on those. Add a test where one side is read from disk and the other is `unknown`-marked, run under `LC_ALL=C`.
  - **Rule:** code-check-r.md "Cross-function consistency for label/string normalization" ; code-check-r.md "A library call that dispatches on a global option is not a pure function"

- **[severity: security]** `R/crt_receipt_stac.R:217`, `data-raw/receipt_vectors_crosscheck.py:96` (`URL`), `inst/extdata/receipt/mapping/v1.2.0/README.md:47` (`input_href_not_url` row), the `links[via].href` note in `mapping.csv:45`. The href guard checks the scheme and refuses ASCII whitespace and control characters. It accepts credentials. Measured: `https://user:secret@example.org/a.jpg?X-Amz-Signature=abc` is published unchanged as the link's `href` on the item. A pre-signed S3 or GCS URL is a common answer to "where was the input fetched from" (`X-Amz-Credential`/`X-Amz-Signature`, `X-Goog-Signature`, a SAS `sig=`), and so is userinfo in an internal mirror's URL. Each publishes a live credential on a public item. The README's privacy rule, "a writer that must not publish an input's location leaves its `href` out", is about location, not secrets, and nothing tells the writer that the URL it was handed for the fetch is a secret. The guard's own comment justifies refusals by what an href publishes ("publishes the writer's machine"), and the round 1 fix stopped at the scheme axis. This is (b) of the mechanism: both readings agree because both were written from the same sentence, so the crosscheck cannot raise it. Two remedies, for the owner. (i) Refuse userinfo in both readings: an `@` in the authority, i.e. before the first `/`, `?` or `#` after `://`. This is cheap and shape-decidable, and RFC 3986 §3.2.1 deprecates `user:password`. Add a state for it. (ii) Query-string signatures cannot be told apart from ordinary query parameters by shape. State in the README, the `mapping.csv` note and `crt_receipt_write()`'s `context$inputs` roxygen that the href is published verbatim and must be the input's public, unsigned URL. v1.2.0 is unreleased, so the note and the vectors can still change.
  - **Rule:** none

index, diff and changed files read from file
