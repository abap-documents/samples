CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS title_and_quarters FOR TESTING RAISING cx_static_check.
    METHODS one_page FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabapdoc_cl_adoc_smp_chart DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD title_and_quarters.

    " a text is written as the hex codes of its font - the chart's in Helvetica
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    lo_pdf = zabapdoc_cl_adoc_smp_chart=>document( ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_font = lo_pdf->font( ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_font->encode( zabapdoc_cl_adoc_smp_chart=>title ) }*|
                                         act = lv_content ).
    DO 4 TIMES.
      cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_font->encode( |Q{ sy-index } 2026| ) }*|
                                           act = lv_content ).
    ENDDO.

  ENDMETHOD.

  METHOD one_page.

    DATA lo_file TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    CREATE OBJECT lo_file TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = zabapdoc_cl_adoc_smp_chart=>run( ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_file->page_count( ) ).

  ENDMETHOD.

ENDCLASS.
