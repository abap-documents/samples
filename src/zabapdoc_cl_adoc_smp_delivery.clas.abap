CLASS zabapdoc_cl_adoc_smp_delivery DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A delivery note with abap-pdf: the items of smp_data as a table that
    " runs over a page break with its header row repeated, the quantities
    " added up per unit below it, and the delivery number as a Code 128 that
    " the goods receipt scans.
    "
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_smp_delivery=>run( ).

    CONSTANTS number TYPE string VALUE `80004711`.

    "! The delivery note as a PDF
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_row,
        position TYPE i,
        number   TYPE string,
        name     TYPE string,
        quantity TYPE string,
        unit     TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_total,
        unit     TYPE string,
        quantity TYPE zabapdoc_cl_adoc_smp_data=>ty_quantity,
      END OF ty_s_total.
    TYPES ty_t_total TYPE STANDARD TABLE OF ty_s_total WITH EMPTY KEY.

    CLASS-METHODS document
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS head
      IMPORTING
        layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        pdf    TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS items
      IMPORTING
        layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        pdf    TYPE REF TO zabapdoc_cl_adoc_pdf.

    "! The quantities added up, one sum per unit: `10003 pc, 50 m, 2 kg`
    CLASS-METHODS total_text
      IMPORTING
        items         TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS signature
      IMPORTING
        layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        pdf    TYPE REF TO zabapdoc_cl_adoc_pdf.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_delivery IMPLEMENTATION.

  METHOD run.

    result = document( )->render( ).

  ENDMETHOD.

  METHOD document.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title  = |Delivery note { number }|
                      author = zabapdoc_cl_adoc_smp_data=>seller( )-name ).

    DATA(lo_layout) = NEW zabapdoc_cl_adoc_pdf_layout( result ).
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

    DATA(ls_seller) = zabapdoc_cl_adoc_smp_data=>seller( ).
    DATA(ls_buyer) = zabapdoc_cl_adoc_smp_data=>buyer( ).
    DATA(lo_page) = layout->page( ).

    zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_smp_data=>logo( ) )->draw(
      pdf  = pdf
      page = lo_page
      x    = 20
      y    = 20
      h    = 12 ).

    " the number as bars and as text: the scanner reads one, a person the other.
    " The bars leave ten modules of quiet zone to the right margin
    zabapdoc_cl_adoc_pdf_barcode=>draw_symbol( page = lo_page
                                               type = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128
                                               val  = number
                                               x    = 139
                                               y    = 20
                                               w    = 45
                                               h    = 12 ).
    lo_page->set_text_color( `000000` ).
    lo_page->set_font( font = pdf->font( )
                       size = 9 ).
    lo_page->text( x     = '161.5'
                   y     = 37
                   val   = number
                   align = `C` ).

    layout->set_y( 45 ).
    layout->set_font( font = pdf->font( `Helvetica-Bold` )
                      size = 16 )->text( |Delivery note { number }| )->add_space( 4 ).
    layout->set_font( font = pdf->font( )
                      size = 10 )->text( |Ship to:\n{ ls_buyer-name }\n{ ls_buyer-street }\n| &&
                                         |{ ls_buyer-post_code } { ls_buyer-city }| )->add_space( 3 ).
    layout->text( |Your order { zabapdoc_cl_adoc_smp_data=>order_number }, | &&
                  |delivered on { zabapdoc_cl_adoc_smp_data=>date DATE = ISO } by { ls_seller-name }| ).
    layout->add_space( 5 ).

  ENDMETHOD.

  METHOD items.

    DATA lt_row TYPE ty_t_row.

    DATA(lt_item) = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT lt_item INTO DATA(ls_item).
      INSERT VALUE #( position = ls_item-position
                      number   = ls_item-number
                      name     = ls_item-name
                      quantity = zabapdoc_cl_adoc_smp_data=>number_text( ls_item-quantity )
                      unit     = ls_item-unit_text ) INTO TABLE lt_row.
    ENDLOOP.

    " the header row comes back on the next page
    layout->table( columns     = VALUE #( ( name = `POSITION` title = `Pos.`        width = 14 align = `R` )
                                          ( name = `NUMBER`   title = `Article`     width = 26 )
                                          ( name = `NAME`     title = `Description` )
                                          ( name = `QUANTITY` title = `Quantity`    width = 24 align = `R` )
                                          ( name = `UNIT`     title = `Unit`        width = 14 ) )
                   rows        = lt_row
                   header_font = pdf->font( `Helvetica-Bold` )
                   options     = VALUE #( border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows
                                          zebra  = `F2F2F2` ) ).

    " the sum below the last row. The items have several units, so it is not the
    " t_sum of the table, which would add metres to pieces
    layout->add_space( 2 )->ensure_space( 10 )->set_font( font = pdf->font( `Helvetica-Bold` )
                                                          size = 10 ).
    layout->text( |Total { total_text( lt_item ) }| )->set_font( font = pdf->font( )
                                                                 size = 10 ).

    signature( layout = layout
               pdf    = pdf ).

  ENDMETHOD.

  METHOD total_text.
    DATA lt_total TYPE ty_t_total.

    LOOP AT items INTO DATA(ls_item).
      IF NOT line_exists( lt_total[ unit = ls_item-unit_text ] ).
        INSERT VALUE #( unit = ls_item-unit_text ) INTO TABLE lt_total.
      ENDIF.
      DATA(lr_total) = REF #( lt_total[ unit = ls_item-unit_text ] ).
      lr_total->quantity = lr_total->quantity + ls_item-quantity.
    ENDLOOP.

    LOOP AT lt_total INTO DATA(ls_total).
      result = |{ result }{ COND #( WHEN sy-tabix > 1 THEN `, ` ) }| &&
               |{ zabapdoc_cl_adoc_smp_data=>number_text( ls_total-quantity ) } { ls_total-unit }|.
    ENDLOOP.
  ENDMETHOD.


  METHOD signature.

    " two lines to sign on, side by side - drawn at fixed places below the table,
    " on one page with the sentence above them
    layout->add_space( 8 )->ensure_space( 25 )->text( `Goods received in good order:` )->add_space( 12 ).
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
