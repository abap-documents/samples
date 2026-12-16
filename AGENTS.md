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
- **0.3 Which file a sample writes** is found from its source: every public static method that
  returns something and needs no parameter (`.github/scripts/samples-write.mjs`); `run( )` is
  `<topic>.<ext>`, another method `<topic>-<method>.<ext>`, the extension is what the content
  is. What is no `xstring` or `string` is passed over.
- **0.3 veraPDF on a PDF that is not PDF/A** can only say that it parses the file to its end:
  its rules are those of PDF/A, and a file in a standard font breaks them by design. So every
  PDF has to be parsed (`jobEndStatus="normal"`, no `taskException`), a PDF that says it is
  PDF/A (`pdfaid:part` in its XMP) has to be compliant, and one that carries an invoice valid
  for Mustang as a whole. Mustang 2.27.0 as abap-einvoice pins it (abap-pdf pins 2.26.0): its
  report names a file it cannot parse, the older one reports zero assertions.
- **0.3 A second reader of the PDF files**: no workflow of the libraries reads a barcode back,
  so pdfium (pypdfium2) and zxing-cpp are pinned here by the sha256 of their wheels
  (`.github/validate/requirements.txt`). The barcodes a file has to carry are listed in
  `.github/validate/barcodes.json`; text outside of a page fails.
- **0.3 A check runs only when there is a file for it**, so that the DOCX check (docx-check.py
  of abap-docx at a pinned commit, without LibreOffice) is in the workflow before a DOCX
  sample exists. Every check that runs is given a file broken on purpose.
