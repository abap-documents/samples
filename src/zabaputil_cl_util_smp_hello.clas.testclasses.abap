CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS a_pdf FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD a_pdf.

    DATA lv_pdf TYPE xstring.
    DATA temp1 TYPE string.
    lv_pdf = zabaputil_cl_util_smp_hello=>run( ).

    temp1 = lv_pdf(5).
    cl_abap_unit_assert=>assert_equals( exp = `255044462D`
                                        act = temp1 ).

  ENDMETHOD.

ENDCLASS.
