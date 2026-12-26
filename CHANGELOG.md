# Changes

## Unreleased

- The barcode of the delivery note has its ten modules of quiet zone to the right margin; it had less than nine.
- The lines to sign on in the delivery note stay on one page with the sentence above them.
- The comment on the SSCC of the shipping label says what adds the check digit: abap-label, not the printer.
- abaplint 2.120.154 with every rule named in `abaplint.jsonc`, on or off with a reason; transpiler and runtime 2.15.6.
- The libraries are taken at their current mains, among them abap-pdf 0.11.0 and abap-einvoice 0.7.0.

## 0.2.1

Build against the current mains of the five libraries: abap-pdf 0.11.0, abap-einvoice 0.7.0, abap-docx, abap-label and abap-chart 0.6.1. The samples and their expected output are unchanged.

## 0.2.0

Build the five format examples against the coordinated PDF, invoice, label, chart and Word releases.
