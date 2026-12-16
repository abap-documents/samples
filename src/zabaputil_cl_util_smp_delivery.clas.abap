CLASS zabaputil_cl_util_smp_delivery DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A delivery note with abap-pdf: the items of smp_data as a table that
    " runs over a page break with its header row repeated, the quantities
    " added up below it, and the delivery number as a Code 128 that the
    " goods receipt scans.
    "
    "   DATA(lv_pdf) = zabaputil_cl_util_smp_delivery=>run( ).

    CONSTANTS number TYPE string VALUE `80004711`.

    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_row,
        position TYPE i,
        number   TYPE string,
        name     TYPE string,
        quantity TYPE i,
        unit     TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    CLASS-METHODS document
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf.

    CLASS-METHODS head
      IMPORTING
        layout TYPE REF TO zabaputil_cl_util_pdf_layout
        pdf    TYPE REF TO zabaputil_cl_util_pdf.

    CLASS-METHODS items
      IMPORTING
        layout TYPE REF TO zabaputil_cl_util_pdf_layout
        pdf    TYPE REF TO zabaputil_cl_util_pdf.

    CLASS-METHODS signature
      IMPORTING
        layout TYPE REF TO zabaputil_cl_util_pdf_layout
        pdf    TYPE REF TO zabaputil_cl_util_pdf.

ENDCLASS.


CLASS zabaputil_cl_util_smp_delivery IMPLEMENTATION.

  METHOD run.

    result = document( )->render( ).

  ENDMETHOD.

  METHOD document.

    result = zabaputil_cl_util_pdf=>create( unit = `mm` ).
    result->set_info( title  = |Delivery note { number }|
                      author = zabaputil_cl_util_smp_data=>seller( )-name ).

    DATA(lo_layout) = NEW zabaputil_cl_util_pdf_layout( result ).
    lo_layout->set_margins( left = 20 top = 20 right = 20 bottom = 20 ).
    lo_layout->set_header( |Delivery note { number }| ).
    lo_layout->set_footer( `Page {page} of {pages}` ).

    head( layout = lo_layout
          pdf    = result ).
    items( layout = lo_layout
           pdf    = result ).

    lo_layout->finish( ).

  ENDMETHOD.

  METHOD head.

    DATA(ls_seller) = zabaputil_cl_util_smp_data=>seller( ).
    DATA(ls_buyer) = zabaputil_cl_util_smp_data=>buyer( ).

    zabaputil_cl_util_pdf_svg=>create( zabaputil_cl_util_smp_data=>logo( ) )->draw( pdf  = pdf
                                                                                    page = layout->page( )
                                                                                    x    = 20
                                                                                    y    = 20
                                                                                    h    = 12 ).

    " the number as bars and as text: the scanner reads one, a person the other.
    " The bars leave ten modules of quiet zone to the right margin
    DATA(lo_page) = layout->page( ).
    zabaputil_cl_util_pdf_barcode=>draw_symbol( page = lo_page
                                                type = zabaputil_cl_util_pdf_barcode=>cs_type-code128
                                                val  = number
                                                x    = 140
                                                y    = 20
                                                w    = 45
                                                h    = 12 ).
    lo_page->set_text_color( `000000` ).
    lo_page->set_font( font = pdf->font( )
                       size = 9 ).
    lo_page->text( x     = '162.5'
                   y     = 37
                   val   = number
                   align = `C` ).

    layout->set_y( 45 ).
    layout->set_font( font = pdf->font( `Helvetica-Bold` )
                      size = 16 )->text( |Delivery note { number }| )->add_space( 4 ).
    layout->set_font( font = pdf->font( )
                      size = 10 )->text( |Ship to:\n{ ls_buyer-name }\n{ ls_buyer-street }\n| &&
                                         |{ ls_buyer-post_code } { ls_buyer-city }| )->add_space( 3 ).
    layout->text( |Your order { zabaputil_cl_util_smp_data=>order_number }, | &&
                  |delivered on { zabaputil_cl_util_smp_data=>date DATE = ISO } by { ls_seller-name }| ).
    layout->add_space( 5 ).

  ENDMETHOD.

  METHOD items.

    DATA lt_row TYPE ty_t_row.

    LOOP AT zabaputil_cl_util_smp_data=>items( ) INTO DATA(ls_item).
      INSERT VALUE #( position = ls_item-position
                      number   = ls_item-number
                      name     = ls_item-name
                      quantity = ls_item-quantity
                      unit     = ls_item-unit_text ) INTO TABLE lt_row.
    ENDLOOP.

    " the header row comes back on the next page, the sum below the last row
    layout->table( columns     = VALUE #( ( name = `POSITION` title = `Pos.`        width = 14 align = `R` )
                                          ( name = `NUMBER`   title = `Article`     width = 26 )
                                          ( name = `NAME`     title = `Description` )
                                          ( name = `QUANTITY` title = `Quantity`    width = 24 align = `R` )
                                          ( name = `UNIT`     title = `Unit`        width = 14 ) )
                   rows        = lt_row
                   header_font = pdf->font( `Helvetica-Bold` )
                   options     = VALUE #( t_sum      = VALUE #( ( `QUANTITY` ) )
                                          total_text = `Total`
                                          border     = zabaputil_cl_util_pdf_layout=>cs_border-rows
                                          zebra      = `F2F2F2` ) ).

    signature( layout = layout
               pdf    = pdf ).

  ENDMETHOD.

  METHOD signature.

    " two lines to sign on, side by side - drawn at fixed places below the table
    layout->add_space( 8 )->text( `Goods received in good order:` )->ensure_space( 20 )->add_space( 12 ).
    DATA(lv_y) = layout->y( ).
    DATA(lo_page) = layout->page( ).
    lo_page->line( x1 = 20  y1 = lv_y x2 = 90  y2 = lv_y ).
    lo_page->line( x1 = 110 y1 = lv_y x2 = 180 y2 = lv_y ).
    lo_page->set_font( font = pdf->font( )
                       size = 8 ).
    lo_page->text( x   = 20
                   y   = lv_y + 4
                   val = `Date, signature` ).
    lo_page->text( x   = 110
                   y   = lv_y + 4
                   val = `Name in capitals` ).

  ENDMETHOD.

ENDCLASS.
