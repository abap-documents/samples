CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS last_item_on_page_2 FOR TESTING RAISING cx_static_check.
    METHODS total_per_unit FOR TESTING RAISING cx_static_check.
    METHODS two_pages FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabapdoc_cl_adoc_smp_delivery DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD last_item_on_page_2.

    DATA(lo_pdf) = zabapdoc_cl_adoc_smp_delivery=>document( ).
    DATA(lt_item) = zabapdoc_cl_adoc_smp_data=>items( ).
    " a text is written as the hex codes of its font
    DATA(lv_last) = lo_pdf->font( )->encode( lt_item[ lines( lt_item ) ]-name ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lv_last }*|
                                         act = lo_pdf->page( 2 )->content( ) ).
    cl_abap_unit_assert=>assert_char_np( exp = |*{ lv_last }*|
                                         act = lo_pdf->page( 1 )->content( ) ).

  ENDMETHOD.

  METHOD total_per_unit.

    " metres and kilograms are not added to pieces
    cl_abap_unit_assert=>assert_equals(
      exp = `10003 pc, 50 m, 2 kg`
      act = zabapdoc_cl_adoc_smp_delivery=>total_text( zabapdoc_cl_adoc_smp_data=>items( ) ) ).

  ENDMETHOD.

  METHOD two_pages.

    DATA(lo_file) = NEW zabapdoc_cl_adoc_pdf_reader( zabapdoc_cl_adoc_smp_delivery=>run( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_file->page_count( ) ).

  ENDMETHOD.

ENDCLASS.
