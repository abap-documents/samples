CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS one_page_of_the_label FOR TESTING RAISING cx_static_check.
    METHODS sscc_with_check_digit FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabapdoc_cl_adoc_smp_pallet DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD one_page_of_the_label.

    DATA lo_file TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    CREATE OBJECT lo_file TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = zabapdoc_cl_adoc_smp_pallet=>run( ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_file->page_count( ) ).
    " 105 x 148 mm in points
    cl_abap_unit_assert=>assert_equals( exp = 298
                                        act = round( val = lo_file->width( ) dec = 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 420
                                        act = round( val = lo_file->height( ) dec = 0 ) ).

  ENDMETHOD.

  METHOD sscc_with_check_digit.

    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_smp_pallet=>document( ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lo_pdf->font( )->encode( `(00)340123450000000017` ) }*|
                                         act = lo_pdf->page( 1 )->content( ) ).

  ENDMETHOD.

ENDCLASS.
