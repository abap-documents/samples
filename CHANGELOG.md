# Changes

## 0.2.2

- The order confirmation gets the seller with the other data. Its template held the name and address, where Word markup is read: `<b>` in a name was swallowed and made the text bold. `ty_s_order` has the new fields `sender`, `company` and `place`, the first two as in the Word templates of [templates](https://github.com/abap-documents/templates).
- The delivery note adds its quantities up per unit - `10003 pc, 50 m, 2 kg`. It had one total, 10055, of pieces, metres and kilograms.
- A quantity or a VAT rate with decimals stays what it is on the ZUGFeRD invoice, the delivery note and the order confirmation. The page rounded it - 2.5 to 3 - while the XML of the same invoice had 2.5. `zabapdoc_cl_adoc_smp_data=>number_text( )` writes such a number.
- The first sentence of the letter and of the order confirmation begins with a capital letter.
- The libraries are taken at their current mains, among them abap-pdf 0.11.1 and abap-einvoice 0.7.1.

## 0.2.1

- The barcode of the delivery note has its ten modules of quiet zone to the right margin; it had less than nine.
- The lines to sign on in the delivery note stay on one page with the sentence above them.
- The comment on the SSCC of the shipping label says what adds the check digit: abap-label, not the printer.
- abaplint 2.120.154 with every rule named in `abaplint.jsonc`, on or off with a reason; transpiler and runtime 2.15.6.
- The libraries are taken at their current mains, among them abap-pdf 0.11.0 and abap-einvoice 0.7.0.

Build against the current mains of the five libraries: abap-pdf 0.11.0, abap-einvoice 0.7.0, abap-docx, abap-label and abap-chart 0.6.1. The samples and their expected output are unchanged.

## 0.2.0

Build the five format examples against the coordinated PDF, invoice, label, chart and Word releases.
