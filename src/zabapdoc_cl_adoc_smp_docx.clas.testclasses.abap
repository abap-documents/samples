CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS name_of_the_buyer FOR TESTING RAISING cx_static_check.
    METHODS one_row_per_item FOR TESTING RAISING cx_static_check.
    METHODS no_placeholder_left FOR TESTING RAISING cx_static_check.
    METHODS data_is_no_markup FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD name_of_the_buyer.

    DATA lv_text TYPE string.
    lv_text = zabapdoc_cl_adoc_docx=>read( zabapdoc_cl_adoc_smp_docx=>run( ) )->text( ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ zabapdoc_cl_adoc_smp_data=>buyer( )-name }*|
                                         act = lv_text ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*Note: The bolts M10*`
                                         act = lv_text ).

  ENDMETHOD.

  METHOD one_row_per_item.

    DATA lt_table TYPE zabapdoc_cl_adoc_docx_reader=>ty_t_tables.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_table.
    DATA temp2 LIKE sy-tabix.
    lt_table = zabapdoc_cl_adoc_docx=>read( zabapdoc_cl_adoc_smp_docx=>run( ) )->tables( ).

    " the header row and a row per item
    temp2 = sy-tabix.
    READ TABLE lt_table INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1 + lines( zabapdoc_cl_adoc_smp_data=>items( ) )
                                        act = lines( <temp1> ) ).

  ENDMETHOD.

  METHOD no_placeholder_left.

    DATA lo_log TYPE REF TO zabapdoc_cl_adoc_docx_tpl.
    lo_log = zabapdoc_cl_adoc_docx=>fill_with_log( template = zabapdoc_cl_adoc_smp_docx=>template( )
                                                         data     = zabapdoc_cl_adoc_smp_docx=>order( ) ).

    cl_abap_unit_assert=>assert_initial( lo_log->missing( ) ).

  ENDMETHOD.

  METHOD data_is_no_markup.

    " no data of the seller in the template, and what fill( ) gets it writes as it stands
    DATA lv_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party-name.
    DATA lv_template TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA ls_order TYPE zabapdoc_cl_adoc_smp_docx=>ty_s_order.
    DATA lv_text TYPE string.
    lv_seller = zabapdoc_cl_adoc_smp_data=>seller( )-name.
    lv_template = zabapdoc_cl_adoc_docx=>read( zabapdoc_cl_adoc_smp_docx=>template( ) )->text( ).
    temp1 = boolc( lv_template CS lv_seller ).
    cl_abap_unit_assert=>assert_false( temp1 ).

    ls_order = zabapdoc_cl_adoc_smp_docx=>order( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_seller
                                        act = ls_order-company ).
    ls_order-company = `<b>Pump</b> & Sons`.
    lv_text = zabapdoc_cl_adoc_docx=>read( zabapdoc_cl_adoc_docx=>fill(
        template = zabapdoc_cl_adoc_smp_docx=>template( )
        data     = ls_order ) )->text( ).
    cl_abap_unit_assert=>assert_char_cp( exp = `*<b>Pump</b> & Sons*`
                                         act = lv_text ).

  ENDMETHOD.

ENDCLASS.
