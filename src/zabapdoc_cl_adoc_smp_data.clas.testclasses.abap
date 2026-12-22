CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS items_numbered FOR TESTING RAISING cx_static_check.
    METHODS logo_is_svg FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD items_numbered.

    DATA lt_item TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_item.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_item.
    DATA temp4 LIKE sy-tabix.
    lt_item = zabapdoc_cl_adoc_smp_data=>items( ).

    cl_abap_unit_assert=>assert_equals( exp = 32
                                        act = lines( lt_item ) ).
    temp2 = sy-tabix.
    READ TABLE lt_item INDEX 32 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 320
                                        act = <temp1>-position ).
    temp4 = sy-tabix.
    READ TABLE lt_item WITH KEY number = `B-8-40` ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.32`
                                        act = |{ <temp3>-price }| ).

  ENDMETHOD.

  METHOD logo_is_svg.

    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_smp_data=>logo( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 160
                                        act = lo_svg->width( ) ).
    cl_abap_unit_assert=>assert_initial( lo_svg->skipped( ) ).

  ENDMETHOD.

ENDCLASS.
