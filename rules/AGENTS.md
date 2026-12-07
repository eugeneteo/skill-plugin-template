# Plugin rules (optional)

Behavioral rules that apply whenever any skill in this plugin is active.
Delete this file if the plugin has no cross-skill rules.

- State the precedence order between skills, if one exists.
- **Canonical corpus layout**:
  - `sources/` (or `sources/<topic>/`): Raw upstream source documents (PDF, DOCX, HTML, MD).
  - `extracts/` (or `extracts/<topic>/`): Folio extracts with anchors (`## [PDF p. N]` or `## [section N]`). Extracts MUST always live at the repository root `extracts/` (or `extracts/<topic>/` mirroring `sources/<topic>/`); never nest `extracts/` inside `sources/`. Extracts are committed deliverables: ignore only the scratch dirs (`extracts/.ocr/`, `extracts/.rendered/`, `extracts/.wrapped/`) and extract paths derived from copyrighted/licensed/paid sources.
  - **Licensed-source carve-outs are path-specific, never repo-wide** (unless every extract in the repo derives from licensed works). Each carve-out needs an explicit `.gitignore` comment naming the licensed work (e.g. licensed standards, commercial books).
  - **Overlay provenance**: every extract carries an overlay header block (`overlay base:` / `unique-to:`) produced by `folio_overlay.py --sources sources/`, plus per-page `<!-- overlay: shared with <base-slug> p. N -->` comments on pages sharing verbatim text with another corpus source. Extraction order: the oldest source is extracted first and becomes the overlay base. Skills cite the base slug when a fact is carried over from it, and the source's own slug when the fact is unique to it.
  - `coverage/` (or `coverage/<topic>/`): Passage coverage files concluding with `Coverage:` footers.
  - `alt-index/`: Alternate index (`ideas.md`, `keywords.md`, `stories.md`).
- **Folio by default (corpus ingestion & citation)**:
  - For a webpage source, first retain a faithful browser-rendered PDF of
    the fully loaded original page in `sources/`, then extract the full PDF
    with Folio into `extracts/`. Capture relevant tabs and detail panels.
    A summary or Markdown-generated PDF does not qualify.
  - Record original/final URLs, capture time, render method and PDF hash.
    Validate rendered pages and every extraction page. Label webpage PDFs
    distinctly from issuer PDFs; cite their derived snapshot pagination.
    Missing or blocked content must remain explicitly incomplete.
  - All source document ingestion (`sources/` -> `extracts/`) must default to the
    **`folio`** skill (`python3 <path-to-folio>/scripts/folio_extract.py --sources sources/ --out extracts/`).
    Extracts must strictly follow folio standards (`## [PDF p. N]` anchors and
    `<!-- Provenance ... -->` headers).
  - Every source added to `sources/` must be paired with its rendered folio extract in
    `extracts/` before committing.
  - All page-cited quote verification and locator checking must use the **`folio`**
    skill (`folio_cite.py find / page / list`) as the normative citation interface.
- **Two-stage retrieval and index funnel** (when `alt-index/` is present):
  - **Stage 1 (Triage via index)**: Query `alt-index/` first (`ideas.md`,
    `keywords.md`, `stories.md`) to rapidly locate relevant through-lines,
    source abbreviations, and exact folio anchors (`source §p. N` or
    `§section`). Jump directly to those anchors in `extracts/` to read the
    substantive context.
  - **Stage 2 (Escalation to deep search)**: `alt-index/` is an accelerator,
    never the exhaustive verdict. Absence from `alt-index/` NEVER means absence
    from the corpus. When an index lookup misses, or when the prompt demands
    fine-grained detail (specific sub-clauses, parameters, numerical thresholds,
    or procedural edge cases), escalate immediately to targeted grep across
    `extracts/` or direct chapter reads.
  - **Grounding contract**: Never cite `alt-index/` itself as primary authority.
    All claims and quotes must be grounded in and cited to the underlying source
    document, statutory rule, or folio page.
  - **Exhaustive Alt-Index Generation Contract**:
    When creating or updating `alt-index/`, agents must NEVER write superficial
    summaries or token sample rows:
    1. `keywords.md`: Systematically mined across all extracts with zero singletons
       (every term must have $\ge 2$ distinct locators).
    2. `ideas.md`: Must cover all primary thematic domains with Popova-style
       hooks (concise synthesis, never copy-pasted source text).
    3. `stories.md`: Must exhaustively capture all formal Case Studies, Case in
       Point features, and named enterprise scenarios present in the text (both
       commercial books and research notes).
    4. Validation: Must pass `check_alt_index.py` with zero singletons and zero
       unresolved locators.
- **Post-Refresh Quality Gate**: Every refresh run must pass `refresh/post-refresh.sh` (`skills-plumbing/tools/post_refresh_gate.py`) across all four pillars:
  1. **`/folio` sync**: `sources/` → `extracts/` + `coverage/` with zero unextracted or out-of-sync sources.
  2. **Skill & `alt-index/` enrichment**: `alt-index/` passes strict validation and new/updated extracts are enriched into skills/coverage (or logged as an explicit `pending-enrichment` entry in `refresh/reports/`).
  3. **Progressive disclosure & token optimisation**: `SKILL.md` body ≤5 KB, `description:` ≤400 chars, zero broken relative routes, and `factinv.py` zero-loss check on refactors.
  4. **Defensibility & zero-confabulation**: `quote_style_check.py` passes on `skills/`, verbatim claims carry folio page cites, and repo-native verifiers pass.
- Quote typography is a fidelity contract: text inside quotation
  marks is verbatim from an original source and carries a cite
  (page cite when the source is paginated). The skill's own named
  heuristics and coined phrases wear italics, never quotation marks.
  Never fix a quote against its source by editing the quote; correct
  it to the source text, never the reverse.
- **Work tracking**: do not use `TODO.md`. Actionable work is filed as
  GitHub issues on this repo (title ≤70 chars; body carries background,
  evidence, and cross-references). Always apply one or more appropriate
  labels by default (`gh label list` + `--label` on `gh issue create`);
  never leave a GitHub issue unlabelled. In-flight changes ship as PRs or
  commits — never parked in a TODO list. Docs that describe scope or
  status (`README.md`, `AGENTS.md`) stay current instead of
  accumulating TODO sections.
- **Holistic documentation updates**: when making any change in a repo,
  update ALL relevant `.md` files in the same change — `README.md`,
  `AGENTS.md`, `rules/AGENTS.md`, skill `SKILL.md` descriptions, docs —
  so nothing goes stale after a code or content change.
- Keep rules short; deep knowledge belongs in skills.
