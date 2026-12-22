# samples

Sample programs for the libraries of [abap-documents](https://github.com/abap-documents) and
[abap-pdf](https://github.com/abap-documents/abap-pdf): a letter and a delivery note as PDF, a pallet
label, an e-invoice written, printed as a ZUGFeRD file and read, an order confirmation from a
Word template, a label for a label printer and a report with a chart - each a small class to copy
from.

```abap
" a letter of two pages, as a PDF
DATA(lv_pdf) = zabapdoc_cl_adoc_smp_letter=>run( ).
```

## What a sample is

- **One class, one thing shown.** `run( )` returns the file: an `xstring`, or a `string` where the
  format is a text - the program for a label printer, an SVG. A second file has a method of its
  own. What happens to the file - download, mail, spool - is not the sample's business.
- **Short enough to read in one go**, and its comments say why, not what.
- **The data is made up** in the class itself or in `zabapdoc_cl_adoc_smp_data`. No table is
  read, so a sample runs on every system right after the pull.
- **Every sample has a unit test**, and the file it writes is checked in a workflow by programs
  other than the library that wrote it: veraPDF, pdfium and zxing-cpp for a PDF, the KoSIT
  validator for an e-invoice, the schemas of the format, python-docx and LibreOffice for a Word
  document, an XML parser and a renderer for an SVG.

## The samples

### A letter - abap-pdf

`zabapdoc_cl_adoc_smp_letter` - two pages with the address field, the date, the subject, text
that wraps and runs on to the next page, the logo in the header and "Page x of y" in the footer.

<img width="300" alt="The first page of the letter" src="docs/letter.png" />

### A delivery note - abap-pdf

`zabapdoc_cl_adoc_smp_delivery` - the items as a table that runs over a page break with its
header row repeated, the quantities added up, the delivery number as a Code 128.

<img width="300" alt="The first page of the delivery note" src="docs/delivery.png" />

### A pallet label as a PDF - abap-pdf

`zabapdoc_cl_adoc_smp_pallet` - a page of 105 x 148 mm, every field at a fixed place, the SSCC as
a GS1-128 and a Data Matrix.

<img width="210" alt="The pallet label" src="docs/pallet.png" />

### An invoice as XML - abap-einvoice

`zabapdoc_cl_adoc_smp_einv` - the order as an invoice of EN 16931, its amounts calculated from
quantities and prices, written as an XRechnung: `run( )` in the syntax CII, `ubl( )` in UBL. An
XML file has no page to show; the KoSIT validator with the configuration of XRechnung accepts
both files in the workflow - valid for that validator, which is no assurance that an invoice
meets the law.

### An invoice as a ZUGFeRD file - abap-pdf, abap-einvoice

`zabapdoc_cl_adoc_smp_zugferd` - the same invoice printed as a PDF a person reads, in the font
built into abap-pdf, with the XML embedded by `attach_invoice( )` (profile EN 16931); the file is
a PDF/A-3, and page and XML take their amounts from the same data. Mustang accepts it as a whole
in the workflow - valid for Mustang, no assurance that an invoice meets the law.

<img width="300" alt="The first page of the ZUGFeRD invoice" src="docs/zugferd.png" />

### A received invoice - abap-einvoice

`zabapdoc_cl_adoc_smp_einv_in` - an XML read back into data and checked against the rules of
EN 16931 and XRechnung; `run( )` returns what was read and one text per finding, and
`run( with_error = abap_true )` shows the finding of an amount due that is a cent too high. It
returns texts, not a file.

### An order confirmation from a Word template - abap-docx

`zabapdoc_cl_adoc_smp_docx` - `template( )` builds the template with `create( )`: the address as
`{NAME}` and its neighbours, the date as `{DATE:date}`, a table row between `{#T_ITEMS}` and
`{/T_ITEMS}`, a note between `{?NOTE}` and `{/NOTE}`. `run( )` fills it with the order - one row
per item. The picture is the first page as LibreOffice lays the document out.

<img width="300" alt="The first page of the order confirmation" src="docs/docx.png" />

### A shipping label for a label printer - abap-label

`zabapdoc_cl_adoc_smp_label` - 100 x 150 mm for a printer of 8 dots per millimetre: `run( )`
returns the program for the printer, `preview( )` the same label as SVG. The picture is the
preview, which is for the layout - not a proof of print.

<img width="250" alt="The preview of the shipping label" src="docs/label-preview.png" />

### A report with a chart - abap-chart, abap-pdf

`zabapdoc_cl_adoc_smp_chart` - the revenue per quarter of two companies as a grouped bar chart
and as the table it is drawn from, on one page of a PDF; `svg( )` returns the chart alone.

<img width="300" alt="The page of the report" src="docs/chart.png" />

## Installation

With [abapGit](https://abapgit.org), after the libraries the samples need:
[abap-pdf](https://github.com/abap-documents/abap-pdf),
[abap-einvoice](https://github.com/abap-documents/abap-einvoice),
[abap-docx](https://github.com/abap-documents/abap-docx),
[abap-label](https://github.com/abap-documents/abap-label) and
[abap-chart](https://github.com/abap-documents/abap-chart) - `main` on ABAP Cloud and Standard
ABAP from 7.50 on, the branch `702` of each on older releases.

How the repository is built and checked: [AGENTS.md](AGENTS.md).

## What is not here

- **No forms of SAP** and none of a customer: every form and every text is written for this
  repository.
- **No real data**: names, addresses, tax numbers and bank accounts are made up and recognisable
  as such.
- **No user interface.**

## License

MIT - see [LICENSE](LICENSE).

The scheduled and manual runs of `validate` resolve each library to its current main commit and log the revisions before testing. Pushes and pull requests keep the checked-in revisions for reproducible output.

## 0.2.0

Build the five format examples against the coordinated PDF, invoice, label, chart and Word releases.


