CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS valid_file FOR TESTING RAISING cx_static_check.
    METHODS file_with_error FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD valid_file.

    DATA lt_text TYPE string_table.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_text.
    DATA temp2 LIKE sy-tabix.
    lt_text = zabapdoc_cl_adoc_smp_einv_in=>run( ).

    " what was read, and no finding
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_text ) ).
    temp2 = sy-tabix.
    READ TABLE lt_text INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp( exp = `INV-2027-0001 of 2027-01-15 from ACME GmbH: 32 lines*`
                                         act = <temp1> ).

  ENDMETHOD.

  METHOD file_with_error.

    DATA lt_text TYPE string_table.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_text.
    DATA temp4 LIKE sy-tabix.
    lt_text = zabapdoc_cl_adoc_smp_einv_in=>run( abap_true ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_text ) ).
    temp4 = sy-tabix.
    READ TABLE lt_text INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp( exp = `BR-CO-16 (ERROR, BT-115 TOTALS-DUE)*`
                                         act = <temp3> ).

  ENDMETHOD.

ENDCLASS.
