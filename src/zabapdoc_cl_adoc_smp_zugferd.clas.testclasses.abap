CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS amount_due_on_the_page FOR TESTING RAISING cx_static_check.
    METHODS invoice_attached FOR TESTING RAISING cx_static_check.
    METHODS each_font_embedded_once FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabapdoc_cl_adoc_smp_zugferd DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD amount_due_on_the_page.

    " the amount the XML says is due, as the page writes it in the built-in bold font
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_due TYPE string.
    ls_invoice = zabapdoc_cl_adoc_einv=>read( zabapdoc_cl_adoc_einv=>write(
                                                       invoice = zabapdoc_cl_adoc_smp_einv=>invoice( )
                                                       profile = zabapdoc_cl_adoc_einv=>profiles-en16931 ) ).
    lo_pdf = zabapdoc_cl_adoc_smp_zugferd=>document( zabapdoc_cl_adoc_smp_einv=>invoice( ) ).
    lv_due = lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>bold( ) )->encode(
                     |{ ls_invoice-totals-due DECIMALS = 2 } EUR| ).

    " the hex codes without the brackets of the operand: the amount is a part of its line
    lv_due = substring( val = lv_due off = 1 len = strlen( lv_due ) - 2 ).
    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lv_due }*|
                                         act = lo_pdf->page( lo_pdf->page_count( ) )->content( ) ).

  ENDMETHOD.

  METHOD invoice_attached.

    DATA lv_pdf TYPE xstring.
    DATA lv_file TYPE string.
    lv_pdf = zabapdoc_cl_adoc_smp_zugferd=>run( ).
    lv_file = zabapdoc_cl_adoc_pdf_reader=>text_of( data = lv_pdf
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

  METHOD each_font_embedded_once.

    DATA lv_pdf TYPE xstring.
    DATA lv_file TYPE string.
    lv_pdf = zabapdoc_cl_adoc_smp_zugferd=>run( ).
    lv_file = zabapdoc_cl_adoc_pdf_reader=>text_of( data = lv_pdf
                                                           off  = 0
                                                           len  = xstrlen( lv_pdf ) ).

    " the regular and the bold cut of the built-in font - the logo shares the bold one
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_file
                                                     sub = `/FontFile2` ) ).

  ENDMETHOD.

ENDCLASS.
