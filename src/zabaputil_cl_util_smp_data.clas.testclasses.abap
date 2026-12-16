CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS items_numbered FOR TESTING RAISING cx_static_check.
    METHODS logo_is_svg FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD items_numbered.

    DATA(lt_item) = zabaputil_cl_util_smp_data=>items( ).

    cl_abap_unit_assert=>assert_equals( exp = 32
                                        act = lines( lt_item ) ).
    cl_abap_unit_assert=>assert_equals( exp = 320
                                        act = lt_item[ 32 ]-position ).
    cl_abap_unit_assert=>assert_equals( exp = `0.32`
                                        act = |{ lt_item[ number = `B-8-40` ]-price }| ).

  ENDMETHOD.

  METHOD logo_is_svg.

    DATA(lo_svg) = zabaputil_cl_util_pdf_svg=>create( zabaputil_cl_util_smp_data=>logo( ) ).

    cl_abap_unit_assert=>assert_equals( exp = 160
                                        act = lo_svg->width( ) ).
    cl_abap_unit_assert=>assert_initial( lo_svg->skipped( ) ).

  ENDMETHOD.

ENDCLASS.
