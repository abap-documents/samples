CLASS zabaputil_cl_util_smp_einv_in DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A received e-invoice with abap-einvoice: the XML read back into data
    " and checked against the rules of EN 16931 and XRechnung. The received
    " file is the invoice of smp_einv in UBL; with_error = abap_true takes
    " one whose amount due is a cent too high - and the finding says so.
    "
    "   DATA(lt_text) = zabaputil_cl_util_smp_einv_in=>run( ).
    "
    " The first line says what was read, every further line is a finding.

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


CLASS zabaputil_cl_util_smp_einv_in IMPLEMENTATION.

  METHOD run.

    DATA(lv_xml) = received( with_error ).

    " the syntax - CII or UBL - is told by the root element
    DATA(ls_invoice) = zabaputil_cl_util_einv=>read( lv_xml ).
    INSERT |{ ls_invoice-number } of { ls_invoice-issue_date DATE = ISO } from { ls_invoice-seller-name }: | &&
           |{ lines( ls_invoice-t_line ) } lines, { ls_invoice-totals-due } { ls_invoice-currency } due|
           INTO TABLE result.

    " the profile is taken from the specification identifier of the file
    LOOP AT zabaputil_cl_util_einv=>validate( lv_xml ) INTO DATA(ls_finding).
      INSERT |{ ls_finding-rule } ({ ls_finding-severity }, { ls_finding-term } { ls_finding-path }): { ls_finding-text }|
             INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD received.

    DATA(ls_invoice) = zabaputil_cl_util_smp_einv=>invoice( ).
    IF with_error = abap_true.
      " a cent too much: the amount due is no longer the total less what was paid
      ls_invoice-totals-due = ls_invoice-totals-due + `0.01`.
    ENDIF.
    result = zabaputil_cl_util_einv=>write( invoice = ls_invoice
                                            syntax  = zabaputil_cl_util_einv=>syntaxes-ubl
                                            profile = zabaputil_cl_util_einv=>profiles-xrechnung ).

  ENDMETHOD.

ENDCLASS.
