CLASS zabapdoc_cl_adoc_smp_einv_in DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A received e-invoice with abap-einvoice: the XML read back into data
    " and checked against the rules of EN 16931 and XRechnung. The received
    " file is the invoice of smp_einv in UBL; with_error = abap_true takes
    " one whose amount due is a cent too high - and the finding says so.
    "
    "   DATA(lt_text) = zabapdoc_cl_adoc_smp_einv_in=>run( ).
    "
    " The first line says what was read, every further line is a finding.

    "! What was read from the received file, and its findings
    "!
    "! @parameter with_error | take the file whose amount due is wrong
    "! @parameter result | one text on the invoice, then one per finding
    CLASS-METHODS run
      IMPORTING
        with_error    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string_table.

  PRIVATE SECTION.

    CLASS-METHODS received
      IMPORTING
        with_error    TYPE abap_bool
      RETURNING
        VALUE(result) TYPE xstring.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_einv_in IMPLEMENTATION.

  METHOD run.

    DATA lv_xml TYPE xstring.
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA temp5 LIKE LINE OF result.
    DATA temp6 TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    DATA ls_finding LIKE LINE OF temp6.
      DATA temp7 LIKE LINE OF result.
    lv_xml = received( with_error ).

    " the syntax - CII or UBL - is told by the root element
    ls_invoice = zabapdoc_cl_adoc_einv=>read( lv_xml ).
    temp5 = |{ ls_invoice-number } of { ls_invoice-issue_date DATE = ISO } from { ls_invoice-seller-name }: | &&
|{ lines( ls_invoice-t_line ) } lines, { ls_invoice-totals-due } { ls_invoice-currency } due|.
    INSERT temp5
           INTO TABLE result.

    " the profile is taken from the specification identifier of the file
    temp6 = zabapdoc_cl_adoc_einv=>validate( lv_xml ).
    LOOP AT temp6 INTO ls_finding.
      temp7 = |{ ls_finding-rule } ({ ls_finding-severity }, { ls_finding-term } { ls_finding-path }): | &&
|{ ls_finding-text }|.
      INSERT temp7
             INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD received.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = zabapdoc_cl_adoc_smp_einv=>invoice( ).
    IF with_error = abap_true.
      " a cent too much: the amount due is no longer the total less what was paid
      ls_invoice-totals-due = ls_invoice-totals-due + `0.01`.
    ENDIF.
    result = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                           syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                           profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

  ENDMETHOD.

ENDCLASS.
