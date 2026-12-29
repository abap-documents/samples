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

    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lt_item TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    DATA lv_last TYPE string.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_item.
    DATA temp2 LIKE sy-tabix.
    lo_pdf = zabapdoc_cl_adoc_smp_delivery=>document( ).
    lt_item = zabapdoc_cl_adoc_smp_data=>items( ).
    " a text is written as the hex codes of its font
    temp2 = sy-tabix.
    READ TABLE lt_item INDEX lines( lt_item ) ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = lo_pdf->font( )->encode( <temp1>-name ).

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

    DATA lo_file TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    CREATE OBJECT lo_file TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = zabapdoc_cl_adoc_smp_delivery=>run( ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_file->page_count( ) ).

  ENDMETHOD.

ENDCLASS.
