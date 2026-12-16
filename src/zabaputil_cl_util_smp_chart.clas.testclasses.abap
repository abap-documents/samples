CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS title_and_quarters FOR TESTING RAISING cx_static_check.
    METHODS one_page FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabaputil_cl_util_smp_chart DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD title_and_quarters.

    " a text is written as the hex codes of its font - the chart's in Helvetica
    DATA(lo_pdf) = zabaputil_cl_util_smp_chart=>document( ).
    DATA(lv_content) = lo_pdf->page( 1 )->content( ).
    DATA(lo_font) = lo_pdf->font( ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_font->encode( zabaputil_cl_util_smp_chart=>title ) }*|
                                         act = lv_content ).
    DO 4 TIMES.
      cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_font->encode( |Q{ sy-index } 2026| ) }*|
                                           act = lv_content ).
    ENDDO.

  ENDMETHOD.

  METHOD one_page.

    DATA(lo_file) = NEW zabaputil_cl_util_pdf_reader( zabaputil_cl_util_smp_chart=>run( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_file->page_count( ) ).

  ENDMETHOD.

ENDCLASS.
