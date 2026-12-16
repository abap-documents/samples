# samples

Sample programs for the libraries of [abap-documents](https://github.com/abap-documents): how a
PDF is printed, how an e-invoice is written and read, how a Word template is filled, a label
is sent to a label printer and a chart is drawn - each a small class to copy from.

> **Status: plan.** Nothing is built yet. This file says what the repository is going to be;
> [TODO.md](TODO.md) is the list of tasks it is built by, in their order.

## Why a repository of its own

The libraries stay lean: no demo program, no sample data and no dependency on each other. What
shows them at work - and what needs two of them at once, like an invoice as a ZUGFeRD file - is
here.

## What a sample is

One class, one thing shown:

```abap
" an invoice as a ZUGFeRD file: the PDF a person reads, the XML a program reads
DATA(lv_pdf) = zabaputil_cl_util_smp_zugferd=>run( ).
```

- `run( )` returns the file: an `xstring`, or a `string` where the format is a text - the
  program for a label printer, an SVG. What happens to it - download, mail, spool - is not the
  sample's business.
- The method is short enough to read in one go, and its comments say why, not what.
- The data is made up in the class itself. No table is read, so a sample runs on every system
  right after the pull.
- Every sample has a unit test, and the file it writes is checked by the reference validator of
  its format in a workflow.

## The samples

| Sample | Shows | Needs |
| --- | --- | --- |
| A letter | Text that wraps, header and footer, a logo | abap-pdf |
| A delivery note | A table over several pages with sums, a barcode | abap-pdf |
| A pallet label as a PDF | Fixed positions, a GS1-128 and a Data Matrix code | abap-pdf |
| An invoice as XML | The invoice as data, written as XRechnung, validated | abap-einvoice |
| An invoice as a ZUGFeRD file | The same invoice printed as a PDF with the XML embedded | abap-pdf, abap-einvoice |
| A received invoice | An XML read back into data, its findings listed | abap-einvoice |
| A letter from a Word template | Placeholders, a table row repeated per item, a condition | abap-docx |
| A shipping label for a label printer | The program for the printer and the same label as a preview | abap-label |
| A report with a chart | A bar chart computed from a table, placed on a page of a PDF | abap-chart, abap-pdf |

More follow with every library that is added.

## Installation

With [abapGit](https://abapgit.org), after the libraries the samples need:
[abap-pdf](https://github.com/abap-util/abap-pdf),
[abap-einvoice](https://github.com/abap-documents/abap-einvoice),
[abap-docx](https://github.com/abap-documents/abap-docx),
[abap-label](https://github.com/abap-documents/abap-label) and
[abap-chart](https://github.com/abap-documents/abap-chart).

## What is not here

- **No forms of SAP** and none of a customer: every form and every text is written for this
  repository.
- **No real data**: names, addresses, tax numbers and bank accounts are made up and recognisable
  as such.
- **No user interface.**

## License

MIT - see [LICENSE](LICENSE).
