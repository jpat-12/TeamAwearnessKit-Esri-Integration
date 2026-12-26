# CLAUDE.md: TeamAwearnessKit-Esri-Integration

Facts the code can't show. Install, settings and update steps: README.md. This repo is kept for
existing installs and gets fixes only; new setups use infra-TAK.

## Framework
Work here follows the TAK-Template-AgentWorkspace framework: its root CLAUDE.md plus
`templates/claude/CLAUDE.infra.md`. Run the template's secret-scan preflight and stage files
by name before every commit. Pull requests go into `dev`, never `main`. Branch names: `feat/`,
`fix/`, `bug/`, `sec/` or `req/` plus 1 to 4 words.

## Shape
- Targets Ubuntu 24.04 and Rocky Linux 8 or 9. Scripts expect the clone in `/tmp`.
- Tests need only Python 3, not ArcGIS or a TAK Server: `python3 -m unittest discover -s tests`.
  They don't run the install scripts; `bash -n <script>` checks syntax only.
- The two installers differ: Ubuntu installs `csv-cot.py`, Rocky installs `csv-cot2.py` under
  the same name. Make each fix in both, and in both `scripts/ubuntu/` and `scripts/rpm/`.
- The ArcGIS scripts that run on a host (`push.py`, `append.py`, `sign-in.py`) are written by
  heredocs in `scripts/`. The files in `feature-layer/` are not installed.
- Working files stay in `TAK_ESRI_DATA_DIR`, never the web root. New ArcGIS layers stay private
  by default. Credentials stay in `/etc/tak-esri/`, never in generated scripts.
- Icon paths in the CoT scripts use the TAK-ICONS incident iconset UID and file names. Don't
  change them.

## Versioning
- None: no version number or tags. If one is added, bump PATCH only unless Jon asks otherwise.

## Never run without Jon asking
- Any script in `scripts/` on a real host: they install packages, services and users as root.
- Anything that pushes, tags or publishes.
- Never commit real ArcGIS or TAK Server details: URLs, layer IDs, accounts, certificates, or
  survey and CoT data. A flow exported from Node-RED can carry them. Test data is synthetic.

## Done means
- Tests pass, and `bash -n` passes on every changed script.
- Anything not tried on a real host is listed as untested.
- Secret-scan preflight clean.
