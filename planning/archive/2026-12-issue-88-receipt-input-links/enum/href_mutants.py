"""Run weaker href patterns against mapping v1.2.0's stac.json through a patched copy of
data-raw/receipt_vectors_crosscheck.py; each must give at least one mismatch.
Run from the package root: uv run --with rfc8785 python -I planning/archive/2026-12-issue-88-receipt-input-links/enum/href_mutants.py"""
import subprocess
import tempfile

src = open("data-raw/receipt_vectors_crosscheck.py").read()
good = 'URL = re.compile(r"(https?|s3)://[^/?#@\\x00-\\x20\\x7f]+([/?#][^\\x00-\\x20\\x7f]*)?")'
assert good in src
mutants = {
    "scheme only (round 1's)": 'URL = re.compile(r"[A-Za-z][A-Za-z0-9+.-]+:.*", re.S)',
    "no userinfo check": 'URL = re.compile(r"(https?|s3)://[^/?#\\x00-\\x20\\x7f]+([/?#][^\\x00-\\x20\\x7f]*)?")',
    "user:password@ only": 'URL = re.compile(r"(https?|s3)://(?![^/?#]*:[^/?#]*@)[^/?#\\x00-\\x20\\x7f]+([/?#][^\\x00-\\x20\\x7f]*)?")',
    "@ refused up to / only": 'URL = re.compile(r"(https?|s3)://[^/@\\x00-\\x20\\x7f]+([/][^\\x00-\\x20\\x7f]*)?")',
    "empty host allowed": 'URL = re.compile(r"(https?|s3)://[^/?#@\\x00-\\x20\\x7f]*([/?#][^\\x00-\\x20\\x7f]*)?")',
    "spaces allowed in path": 'URL = re.compile(r"(https?|s3)://[^/?#@\\x00-\\x20\\x7f]+([/?#][^\\x00-\\x1f\\x7f]*)?")',
    "upper-case scheme allowed": 'URL = re.compile(r"(https?|s3)://[^/?#@\\x00-\\x20\\x7f]+([/?#][^\\x00-\\x20\\x7f]*)?", re.I)',
    "file: scheme allowed": 'URL = re.compile(r"(https?|s3|file)://[^/?#@\\x00-\\x20\\x7f]*([/?#][^\\x00-\\x20\\x7f]*)?")',
    "tab allowed": 'URL = re.compile(r"(https?|s3)://[^/?#@\\x00-\\x08\\x0a-\\x20\\x7f]+([/?#][^\\x00-\\x08\\x0a-\\x20\\x7f]*)?")',
}
for name, m in mutants.items():
    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False) as f:
        f.write(src.replace(good, m, 1))
    out = subprocess.run(["python", "-I", f.name, "inst/extdata/receipt/mapping/v1.2.0"],
                         capture_output=True, text=True).stdout
    print(f"{name:32s} {[l for l in out.splitlines() if l.endswith('mismatch(es)')][-1]}")
