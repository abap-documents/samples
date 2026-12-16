# TODO

The tasks this repository is built by, in their order. [README.md](README.md) says what the
result is; this file says how to get there. It is written so that it can be worked through
without further questions.

## How to work with this list

- **One task, one pull request.** Tick the task in the same change.
- **In the order given.** A task may rely on everything above it.
- **Everything is in English**: code, comments, commit messages, documentation.
- **A task is done when its "Done when" holds and `npm test` is green.** Say which checks ran.
  What runs without an SAP system proves that the code parses, lints and runs under the
  transpiler - not that a system activates it.
- **Where a task leaves a choice open**, take the simplest that meets "Done when" and write the
  decision into `AGENTS.md`.
- **A sample only uses what its library has.** If a library lacks something a sample needs, that
  is a task of the library - never a workaround here.

## Names

| Object | Name |
| --- | --- |
| A sample | `zabaputil_cl_util_smp_<topic>`, at most 30 characters |
| The data shared by samples | `zabaputil_cl_util_smp_data` |

## Rules that hold for every task

1. `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is generated. Never
   commit to `702`, never commit downported source to `main`.
2. Never `RETURNING` together with `EXPORTING` or `CHANGING` in one method.
3. **No SAP API in a sample**: no table, no function module, no released API. A sample names
   the classes of the libraries and nothing else.
4. **One public method `run( )`** that returns the file - an `xstring`, or a `string` where the
   format is a text (the program for a label printer, an SVG); no parameters that are mandatory.
   A sample that shows a second file has a second method for it.
5. **Made-up data only**, and recognisable as made up: `ACME GmbH`, `Example AG`, the VAT id
   `DE123456789`, an IBAN from the examples of the format. No real person, company, address or
   account. No form or text of SAP or of a customer.
6. A method fits on a screen. What does not is split into methods with speaking names.
7. String literals use backticks; `xsdbool( )`; `NEW #( )`.

## 0 - The repository

- [x] **0.1 Build setup.** Take the setup of
  [abap-util/abap-pdf](https://github.com/abap-util/abap-pdf) as the template: `package.json`
  with its scripts, `abaplint.jsonc`, `.github/abaplint/` (ABAP Cloud, 7.02), `node/setup/`,
  `.abapgit.xml`, `.gitignore`. abaplint resolves the libraries the samples need - abap-pdf,
  abap-einvoice, abap-docx, abap-label, abap-chart - as dependencies from their `main`, for the
  7.02 lint from their branches `702`. The unit tests take them at commits pinned in
  `.github/upstream.json`; a script checks them out and transpiles them together with `src/`. A
  library is added to both when its first sample is written.
  *Done when:* `npm ci && npm test` is green with one placeholder class under `src/` that names
  a class of abap-pdf.
- [x] **0.2 Workflows.** The lints for Standard ABAP and ABAP Cloud, the transpiled unit tests
  as `main` ships and after the downport, the push of the downport to the branch `702`. Every
  action pinned to a commit sha with the tag as a comment.
- [x] **0.3 Workflow `validate`.** A script writes the file of every sample into a folder with
  the transpiled classes. PDF files are checked by veraPDF and, where they carry an invoice, by
  Mustang; XML files by the KoSIT validator with the configuration of XRechnung; DOCX files
  against the schema of the format and read back by a second program; SVG files parsed as XML
  and drawn by a renderer. Each tool at a pinned version with its sha256, each taken over from
  the workflow of the library whose files it checks. A sample added later is picked up without
  a change to the workflow.
  *Done when:* the workflow is green, and a file broken on purpose in a test run makes it red.
- [x] **0.4 `AGENTS.md` and `CLAUDE.md`.** `AGENTS.md` is the single source of truth: what the
  repository is, what a sample is, the rules above, build and validation. `CLAUDE.md` only
  points to it.

## 1 - The samples of abap-pdf

- [x] **1.1 `zabaputil_cl_util_smp_data`.** The made-up data the samples share: a seller, a
  buyer, a list of items with quantities and prices, a logo as a small SVG drawn for this
  repository.
- [x] **1.2 `zabaputil_cl_util_smp_letter`.** A letter of two pages: address field, date,
  subject, text that wraps, header with the logo, footer with page x of y.
  *Done when:* a test finds two pages and the subject in the text of the file.
- [x] **1.3 `zabaputil_cl_util_smp_delivery`.** A delivery note: a table of items that runs over
  a page break with its header repeated, a sum, a Code 128 with the delivery number.
  *Done when:* a test finds the last item on the second page; the barcode is read back in the
  workflow.
- [x] **1.4 `zabaputil_cl_util_smp_pallet`.** A pallet label of 105 x 148 mm as a PDF, at fixed
  positions: a GS1-128 with an SSCC, a Data Matrix, large text.
  *Done when:* both codes are read back in the workflow with the content that went in.

## 2 - The samples of abap-einvoice

Each task starts once abap-einvoice has what it shows.

- [x] **2.1 `zabaputil_cl_util_smp_einv`.** The invoice of `smp_data` as data, written as an
  XRechnung in the CII syntax. A second method writes the same as UBL.
  *Done when:* both files are valid for the KoSIT validator in the workflow.
- [ ] **2.2 `zabaputil_cl_util_smp_zugferd`.** The same invoice printed as a PDF with abap-pdf -
  letterhead, items, VAT breakdown, totals, payment terms - and its XML embedded with
  `attach_invoice( )`, profile `EN 16931`. The amounts on the page and in the XML come from the
  same data.
  *Done when:* Mustang reports the file valid as a whole in the workflow.
  *Waits for abap-pdf*, not for abap-einvoice: `attach_invoice( )` makes the file PDF/A, PDF/A
  embeds every font, and abap-pdf embeds only a TrueType font it is handed as bytes - which a
  sample, reading no file, does not have. Needed in abap-pdf: a font that can be embedded
  without a file. abap-einvoice's workflow `zugferd_pdf` prints such files that Mustang accepts,
  but it reads DejaVuSans.ttf from the disk of the runner and hands its bytes to abap-pdf - a
  sample cannot do that.
- [x] **2.3 `zabaputil_cl_util_smp_einv_in`.** An XML read back into data and validated; the
  method returns the findings as a table of texts. A second file with an error built in shows
  a finding.
  *Done when:* a test gets no finding for the first file and the expected rule for the second.

## 3 - The sample of abap-docx

Starts once [abap-docx](https://github.com/abap-documents/abap-docx) creates a document without
a template: a sample reads no file, so it builds its template itself.

- [x] **3.1 `zabaputil_cl_util_smp_docx`.** An order confirmation as a Word document. A first
  method builds the template with `create( )`: the address of the buyer as `{NAME}` and its
  neighbours, the date as `{DATE:date}`, a table with one row between `{#T_ITEMS}` and
  `{/T_ITEMS}`, a paragraph between `{?NOTE}` and `{/NOTE}`. `run( )` fills it with the order of
  `smp_data` and returns the document.
  *Done when:* in the workflow the file is valid against the schema, and the text read back
  holds the name of the buyer and one row per item.

## 4 - The sample of abap-label

Starts once [abap-label](https://github.com/abap-documents/abap-label) has what it shows.

- [x] **4.1 `zabaputil_cl_util_smp_label`.** A shipping label of 100 x 150 mm for a printer of
  8 dots per millimetre: sender and recipient of `smp_data`, a GS1-128 with an SSCC, a QR code
  with a tracking address, boxes and lines that divide the label. `run( )` returns the program
  for the printer, `preview( )` the same label as SVG.
  *Done when:* a test compares the program with an expected file, and the workflow parses the
  SVG as XML and draws it.

## 5 - The sample of abap-chart

Starts once [abap-chart](https://github.com/abap-documents/abap-chart) has what it shows.

- [x] **5.1 `zabaputil_cl_util_smp_chart`.** A report of one page: the revenue per quarter of two
  companies as a table of numbers and as a grouped bar chart of the same table. `svg( )` returns
  the chart alone; `run( )` places it on a page of a PDF with abap-pdf, under a heading and
  above the table.
  *Done when:* a test finds the title of the chart and every quarter in the text of the PDF,
  and the workflow parses the SVG as XML and draws it.

## 6 - Documentation

- [x] **6.1 README.** Replace the plan by the list of the samples that exist, each with one
  sentence, its class and a picture of the first page of its file.
- [ ] **6.2 A section per library that is added later**, with its samples, as its tasks are
  written here.
