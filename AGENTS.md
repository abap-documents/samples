# AGENTS.md

## Decisions

Where a task of [TODO.md](TODO.md) left a choice open, what was taken and why.

- **0.1 No rename check, no sync.** The libraries carry `npm run rename` for whoever vendors
  their classes under a prefix of their own, and `sync` for their copies of the context class.
  A sample is copied by hand and renamed with it; this repository has no copy of a context
  class. Both are left out.
- **0.1 The libraries in the unit tests** are checked out at the commits of
  `.github/upstream.json` by `.github/scripts/upstream.mjs` into `node/upstream/` and copied
  beside `src/` without their unit tests and without their package - only the tests of the
  samples run.
- **0.1 The placeholder** `zabaputil_cl_util_smp_hello` prints one line with abap-pdf; it goes
  when the first sample is written.
- **0.2 The downport is committed as `samples`** with `noreply@example.com`, no account of a
  person or of a bot.
