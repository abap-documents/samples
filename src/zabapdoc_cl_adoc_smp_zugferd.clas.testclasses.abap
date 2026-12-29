CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS amount_due_on_the_page FOR TESTING RAISING cx_static_check.
    METHODS decimals_on_the_page FOR TESTING RAISING cx_static_check.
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

  METHOD decimals_on_the_page.

    " a quantity and a rate with decimals: the page says what the XML says
    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_invoice-t_line.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_invoice-t_line.
    DATA temp4 LIKE sy-tabix.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    ls_invoice = zabapdoc_cl_adoc_smp_einv=>invoice( ).
    temp2 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp1>-quantity = `2.5`.
    temp4 = sy-tabix.
    READ TABLE ls_invoice-t_line INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp3>-vat_rate = `5.5`.
    lo_pdf = zabapdoc_cl_adoc_smp_zugferd=>document( ls_invoice ).
    lo_font = lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_font->encode( `2.5 pc` ) }*|
                                         act = lo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_font->encode( `5.5 %` ) }*|
                                         act = lo_pdf->page( 1 )->content( ) ).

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
