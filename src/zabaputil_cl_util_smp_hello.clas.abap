CLASS zabaputil_cl_util_smp_hello DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A placeholder until the first sample is written: one page, one line.
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

ENDCLASS.


CLASS zabaputil_cl_util_smp_hello IMPLEMENTATION.

  METHOD run.

    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    lo_pdf = zabaputil_cl_util_pdf=>create( unit = `mm` ).
    lo_pdf->add_page( )->set_font( font = lo_pdf->font( )
                                   size = 12 )->text( x   = 300
                                                      y   = 30
                                                      val = `Hello` ).
    result = lo_pdf->render( ).

  ENDMETHOD.

ENDCLASS.
