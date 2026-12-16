CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS name_of_the_buyer FOR TESTING RAISING cx_static_check.
    METHODS one_row_per_item FOR TESTING RAISING cx_static_check.
    METHODS no_placeholder_left FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD name_of_the_buyer.

    DATA(lv_text) = zabaputil_cl_util_docx=>read( zabaputil_cl_util_smp_docx=>run( ) )->text( ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ zabaputil_cl_util_smp_data=>buyer( )-name }*|
                                         act = lv_text ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*Note: The bolts M10*`
                                         act = lv_text ).

  ENDMETHOD.

  METHOD one_row_per_item.

    DATA(lt_table) = zabaputil_cl_util_docx=>read( zabaputil_cl_util_smp_docx=>run( ) )->tables( ).

    " the header row and a row per item
    cl_abap_unit_assert=>assert_equals( exp = 1 + lines( zabaputil_cl_util_smp_data=>items( ) )
                                        act = lines( lt_table[ 1 ] ) ).

  ENDMETHOD.

  METHOD no_placeholder_left.

    DATA(lo_log) = zabaputil_cl_util_docx=>fill_with_log( template = zabaputil_cl_util_smp_docx=>template( )
                                                          data     = zabaputil_cl_util_smp_docx=>order( ) ).

    cl_abap_unit_assert=>assert_initial( lo_log->missing( ) ).

  ENDMETHOD.

ENDCLASS.
