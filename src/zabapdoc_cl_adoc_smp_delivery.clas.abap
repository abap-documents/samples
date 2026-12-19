CLASS zabapdoc_cl_adoc_smp_delivery DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A delivery note with abap-pdf: the items of smp_data as a table that
    " runs over a page break with its header row repeated, the quantities
    " added up below it, and the delivery number as a Code 128 that the
    " goods receipt scans.
    "
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_smp_delivery=>run( ).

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
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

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
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title  = |Delivery note { number }|
                      author = zabapdoc_cl_adoc_smp_data=>seller( )-name ).

    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = result.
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

    DATA ls_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA ls_buyer TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    ls_seller = zabapdoc_cl_adoc_smp_data=>seller( ).
    ls_buyer = zabapdoc_cl_adoc_smp_data=>buyer( ).
    lo_page = layout->page( ).

    zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_smp_data=>logo( ) )->draw( pdf  = pdf
                                                                                    page = lo_page
                                                                                    x    = 20
                                                                                    y    = 20
                                                                                    h    = 12 ).

    " the number as bars and as text: the scanner reads one, a person the other.
    " The bars leave ten modules of quiet zone to the right margin
    zabapdoc_cl_adoc_pdf_barcode=>draw_symbol( page = lo_page
                                                type = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128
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
    layout->text( |Your order { zabapdoc_cl_adoc_smp_data=>order_number }, | &&
                  |delivered on { zabapdoc_cl_adoc_smp_data=>date DATE = ISO } by { ls_seller-name }| ).
    layout->add_space( 5 ).

  ENDMETHOD.

  METHOD items.

    DATA lt_row TYPE ty_t_row.

    DATA temp1 TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    DATA ls_item LIKE LINE OF temp1.
      DATA temp2 TYPE zabapdoc_cl_adoc_smp_delivery=>ty_s_row.
    DATA temp3 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp6 TYPE string_table.
    temp1 = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT temp1 INTO ls_item.
      CLEAR temp2.
      temp2-position = ls_item-position.
      temp2-number = ls_item-number.
      temp2-name = ls_item-name.
      temp2-quantity = ls_item-quantity.
      temp2-unit = ls_item-unit_text.
      INSERT temp2 INTO TABLE lt_row.
    ENDLOOP.

    " the header row comes back on the next page, the sum below the last row
    CLEAR temp3.
    CLEAR temp4.
    temp4-name = `POSITION`.
    temp4-title = `Pos.`.
    temp4-width = 14.
    temp4-align = `R`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-name = `NUMBER`.
    temp4-title = `Article`.
    temp4-width = 26.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-name = `NAME`.
    temp4-title = `Description`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-name = `QUANTITY`.
    temp4-title = `Quantity`.
    temp4-width = 24.
    temp4-align = `R`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-name = `UNIT`.
    temp4-title = `Unit`.
    temp4-width = 14.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp5.
    CLEAR temp6.
    INSERT `QUANTITY` INTO TABLE temp6.
    temp5-t_sum = temp6.
    temp5-total_text = `Total`.
    temp5-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    temp5-zebra = `F2F2F2`.
    layout->table( columns     = temp3
                   rows        = lt_row
                   header_font = pdf->font( `Helvetica-Bold` )
                   options     = temp5 ).

    signature( layout = layout
               pdf    = pdf ).

  ENDMETHOD.

  METHOD signature.
    DATA lv_y TYPE f.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.

    " two lines to sign on, side by side - drawn at fixed places below the table
    layout->add_space( 8 )->text( `Goods received in good order:` )->ensure_space( 20 )->add_space( 12 ).
    lv_y = layout->y( ).
    lo_page = layout->page( ).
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
