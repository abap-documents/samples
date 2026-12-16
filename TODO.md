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
4. **One public method `run( )`** that returns the file as an `xstring`; no parameters that are
   mandatory.
5. **Made-up data only**, and recognisable as made up: `ACME GmbH`, `Example AG`, the VAT id
   `DE123456789`, an IBAN from the examples of the format. No real person, company, address or
   account. No form or text of SAP or of a customer.
6. A method fits on a screen. What does not is split into methods with speaking names.
7. String literals use backticks; `xsdbool( )`; `NEW #( )`.

## 0 - The repository

- [ ] **0.1 Build setup.** Take the setup of
  [abap-util/abap-pdf](https://github.com/abap-util/abap-pdf) as the template: `package.json`
  with its scripts, `abaplint.jsonc`, `.github/abaplint/` (ABAP Cloud, 7.02), `node/setup/`,
  `.abapgit.xml`, `.gitignore`. abaplint resolves abap-pdf and abap-einvoice as dependencies
  from their `main`, for the 7.02 lint from their branches `702`. The unit tests take both at
  commits pinned in `.github/upstream.json`; a script checks them out and transpiles them
  together with `src/`.
  *Done when:* `npm ci && npm test` is green with one placeholder class under `src/` that names
  a class of abap-pdf.
- [ ] **0.2 Workflows.** The lints for Standard ABAP and ABAP Cloud, the transpiled unit tests
  as `main` ships and after the downport, the push of the downport to the branch `702`. Every
  action pinned to a commit sha with the tag as a comment.
- [ ] **0.3 Workflow `validate`.** A script writes the file of every sample into a folder with
  the transpiled classes. PDF files are checked by veraPDF and, where they carry an invoice, by
  Mustang; XML files by the KoSIT validator with the configuration of XRechnung. Each tool at a
  pinned version with its sha256. A sample added later is picked up without a change to the
  workflow.
  *Done when:* the workflow is green, and a file broken on purpose in a test run makes it red.
- [ ] **0.4 `AGENTS.md` and `CLAUDE.md`.** `AGENTS.md` is the single source of truth: what the
  repository is, what a sample is, the rules above, build and validation. `CLAUDE.md` only
  points to it.

## 1 - The samples of abap-pdf

- [ ] **1.1 `zabaputil_cl_util_smp_data`.** The made-up data the samples share: a seller, a
  buyer, a list of items with quantities and prices, a logo as a small SVG drawn for this
  repository.
- [ ] **1.2 `zabaputil_cl_util_smp_letter`.** A letter of two pages: address field, date,
  subject, text that wraps, header with the logo, footer with page x of y.
  *Done when:* a test finds two pages and the subject in the text of the file.
- [ ] **1.3 `zabaputil_cl_util_smp_delivery`.** A delivery note: a table of items that runs over
  a page break with its header repeated, a sum, a Code 128 with the delivery number.
  *Done when:* a test finds the last item on the second page; the barcode is read back in the
  workflow.
- [ ] **1.4 `zabaputil_cl_util_smp_label`.** A pallet label of 105 x 148 mm at fixed positions:
  a GS1-128 with an SSCC, a Data Matrix, large text.
  *Done when:* both codes are read back in the workflow with the content that went in.

## 2 - The samples of abap-einvoice

Each task starts once abap-einvoice has what it shows.

- [ ] **2.1 `zabaputil_cl_util_smp_einv`.** The invoice of `smp_data` as data, written as an
  XRechnung in the CII syntax. A second method writes the same as UBL.
  *Done when:* both files are valid for the KoSIT validator in the workflow.
- [ ] **2.2 `zabaputil_cl_util_smp_zugferd`.** The same invoice printed as a PDF with abap-pdf -
  letterhead, items, VAT breakdown, totals, payment terms - and its XML embedded with
  `attach_invoice( )`, profile `EN 16931`. The amounts on the page and in the XML come from the
  same data.
  *Done when:* Mustang reports the file valid as a whole in the workflow.
- [ ] **2.3 `zabaputil_cl_util_smp_einv_read`.** An XML read back into data and validated; the
  method returns the findings as a table of texts. A second file with an error built in shows
  a finding.
  *Done when:* a test gets no finding for the first file and the expected rule for the second.

## 3 - Documentation

- [ ] **3.1 README.** Replace the plan by the list of the samples that exist, each with one
  sentence, its class and a picture of the first page of its file.
- [ ] **3.2 A section per library that is added later**, with its samples, as its tasks are
  written here.
