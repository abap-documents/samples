CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS valid_file FOR TESTING RAISING cx_static_check.
    METHODS file_with_error FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD valid_file.

    DATA(lt_text) = zabaputil_cl_util_smp_einv_in=>run( ).

    " what was read, and no finding
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_text ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `INV-2027-0001 of 2027-01-15 from ACME GmbH: 32 lines*`
                                         act = lt_text[ 1 ] ).

  ENDMETHOD.

  METHOD file_with_error.

    DATA(lt_text) = zabaputil_cl_util_smp_einv_in=>run( abap_true ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_text ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = `BR-CO-16 (ERROR, BT-115 TOTALS-DUE)*`
                                         act = lt_text[ 2 ] ).

  ENDMETHOD.

ENDCLASS.
