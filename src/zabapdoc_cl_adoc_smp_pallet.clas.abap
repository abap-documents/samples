CLASS zabapdoc_cl_adoc_smp_pallet DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A pallet label of 105 x 148 mm as a PDF, everything at a fixed place:
    " sender and recipient, the pallet in large type, a Data Matrix with the
    " order and the delivery, and the serial shipping container code (SSCC)
    " as a GS1-128 that a scanner at the goods receipt books the pallet with.
    "
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_smp_pallet=>run( ).

    "! The SSCC one digit short: the GS1-128 adds the check digit
    CONSTANTS sscc TYPE string VALUE `(00)34012345000000001`.

    "! The pallet label as a PDF
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

  PRIVATE SECTION.

    "! What the Data Matrix holds
    CLASS-METHODS matrix_text
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS document
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS addresses
      IMPORTING
        page TYPE REF TO zabapdoc_cl_adoc_pdf_page
        pdf  TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS codes
      IMPORTING
        page TYPE REF TO zabapdoc_cl_adoc_pdf_page
        pdf  TYPE REF TO zabapdoc_cl_adoc_pdf.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_pallet IMPLEMENTATION.

  METHOD run.

    result = document( )->render( ).

  ENDMETHOD.

  METHOD matrix_text.

    result = |ORDER { zabapdoc_cl_adoc_smp_data=>order_number } | &&
             |DELIVERY { zabapdoc_cl_adoc_smp_delivery=>number } PALLET 1/2|.

  ENDMETHOD.

  METHOD document.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.

    " a page of the size of the label: width x height in mm
    result = zabapdoc_cl_adoc_pdf=>create( unit   = `mm`
                                           format = `105x148` ).
    result->set_info( title = |Pallet label { zabapdoc_cl_adoc_pdf_barcode=>gs1_text( sscc ) }| ).
    lo_page = result->add_page( ).

    " a frame and three lines divide the label into its fields
    lo_page->set_line_width( '0.4' ).
    lo_page->rect( x = 4 y = 4 w = 97 h = 140 ).
    lo_page->line( x1 = 4 y1 = 24  x2 = 101 y2 = 24 ).
    lo_page->line( x1 = 4 y1 = 62  x2 = 101 y2 = 62 ).
    lo_page->line( x1 = 4 y1 = 100 x2 = 101 y2 = 100 ).

    addresses( page = lo_page
               pdf  = result ).
    codes( page = lo_page
           pdf  = result ).

  ENDMETHOD.

  METHOD addresses.

    DATA ls_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA ls_buyer TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    ls_seller = zabapdoc_cl_adoc_smp_data=>seller( ).
    ls_buyer = zabapdoc_cl_adoc_smp_data=>buyer( ).

    page->set_font( font = pdf->font( )
                    size = 7 )->text( x = 7 y = 9 val = `FROM` ).
    page->set_font( font = pdf->font( )
                    size = 10 ).
    page->text( x = 7 y = 15 val = ls_seller-name ).
    page->text( x = 7 y = 20 val = |{ ls_seller-street }, { ls_seller-post_code } { ls_seller-city }| ).

    page->set_font( font = pdf->font( )
                    size = 7 )->text( x = 7 y = 29 val = `TO` ).
    page->set_font( font = pdf->font( `Helvetica-Bold` )
                    size = 16 ).
    page->text( x = 7 y = 38 val = ls_buyer-name ).
    page->set_font( font = pdf->font( )
                    size = 14 ).
    page->text( x = 7 y = 46 val = ls_buyer-street ).
    page->text( x = 7 y = 53 val = |{ ls_buyer-post_code } { ls_buyer-city }| ).

  ENDMETHOD.

  METHOD codes.

    " the pallet in large type, the order and the delivery beside the Data Matrix
    page->set_font( font = pdf->font( `Helvetica-Bold` )
                    size = 28 )->text( x = 7 y = 76 val = `PALLET 1/2` ).
    page->set_font( font = pdf->font( )
                    size = 10 ).
    page->text( x = 7 y = 86 val = |Order { zabapdoc_cl_adoc_smp_data=>order_number }| ).
    page->text( x = 7 y = 92 val = |Delivery { zabapdoc_cl_adoc_smp_delivery=>number }| ).
    zabapdoc_cl_adoc_pdf_barcode=>draw_symbol( page = page
                                               type = zabapdoc_cl_adoc_pdf_barcode=>cs_type-datamatrix
                                               val  = matrix_text( )
                                               x    = 74
                                               y    = 68
                                               w    = 24
                                               h    = 24 ).

    " the SSCC: the bars with ten modules of quiet zone on either side, its text below
    page->set_font( font = pdf->font( )
                    size = 8 )->text( x = 7 y = 105 val = `SSCC` ).
    zabapdoc_cl_adoc_pdf_barcode=>draw_symbol( page = page
                                               type = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128
                                               val  = sscc
                                               x    = 12
                                               y    = 109
                                               w    = 81
                                               h    = 24 ).
    page->set_font( font = pdf->font( )
                    size = 11 )->text( x     = '52.5'
                                       y     = 139
                                       val   = zabapdoc_cl_adoc_pdf_barcode=>gs1_text( sscc )
                                       align = `C` ).

  ENDMETHOD.

ENDCLASS.
