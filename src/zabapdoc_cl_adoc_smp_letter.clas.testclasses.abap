CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS two_pages FOR TESTING RAISING cx_static_check.
    METHODS subject_on_page_1 FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS zabapdoc_cl_adoc_smp_letter DEFINITION LOCAL FRIENDS ltcl_test.

CLASS ltcl_test IMPLEMENTATION.

  METHOD two_pages.

    DATA lo_file TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    CREATE OBJECT lo_file TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = zabapdoc_cl_adoc_smp_letter=>run( ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_file->page_count( ) ).

  ENDMETHOD.

  METHOD subject_on_page_1.

    " a text is written as the hex codes of its font: the subject in bold
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_subject TYPE string.
    lo_pdf = zabapdoc_cl_adoc_smp_letter=>document( ).
    lv_subject = lo_pdf->font( `Helvetica-Bold` )->encode( zabapdoc_cl_adoc_smp_letter=>subject ).

    cl_abap_unit_assert=>assert_char_cp( exp = |*{ lv_subject }*|
                                         act = lo_pdf->page( 1 )->content( ) ).

  ENDMETHOD.

ENDCLASS.
