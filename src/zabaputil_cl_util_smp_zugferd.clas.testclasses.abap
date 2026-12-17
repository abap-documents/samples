CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS amount_due_on_the_page FOR TESTING RAISING cx_static_check.
    METHODS invoice_attached FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabaputil_cl_util_smp_zugferd DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD amount_due_on_the_page.

    " the amount the XML says is due, as the page writes it in the built-in bold font
    DATA(ls_invoice) = zabaputil_cl_util_einv=>read( zabaputil_cl_util_einv=>write(
                                                       invoice = zabaputil_cl_util_smp_einv=>invoice( )
                                                       profile = zabaputil_cl_util_einv=>profiles-en16931 ) ).
    DATA(lo_pdf) = zabaputil_cl_util_smp_zugferd=>document( zabaputil_cl_util_smp_einv=>invoice( ) ).
    DATA(lv_due) = lo_pdf->font_ttf( zabaputil_cl_util_pdf_font_emb=>bold( ) )->encode(
                     |{ ls_invoice-totals-due DECIMALS = 2 } EUR| ).

    " the hex codes without the brackets of the operand: the amount is a part of its line
    lv_due = substring( val = lv_due off = 1 len = strlen( lv_due ) - 2 ).
    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lv_due }*|
                                         act = lo_pdf->page( lo_pdf->page_count( ) )->content( ) ).

  ENDMETHOD.

  METHOD invoice_attached.

    DATA(lv_pdf) = zabaputil_cl_util_smp_zugferd=>run( ).
    DATA(lv_file) = zabaputil_cl_util_pdf_reader=>text_of( data = lv_pdf
                                                           off  = 0
                                                           len  = xstrlen( lv_pdf ) ).

    " PDF/A-3 with the XML of Factur-X, the profile in the metadata
    cl_abap_unit_assert=>assert_char_cp( exp = `*<pdfaid:part>3</pdfaid:part>*`
                                         act = lv_file ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*factur-x.xml*`
                                         act = lv_file ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*ConformanceLevel>EN 16931<*`
                                         act = lv_file ).

  ENDMETHOD.

ENDCLASS.
