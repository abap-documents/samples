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
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_total,
        unit     TYPE string,
        quantity TYPE zabapdoc_cl_adoc_smp_data=>ty_quantity,
      END OF ty_s_total.
    TYPES ty_t_total TYPE STANDARD TABLE OF ty_s_total WITH DEFAULT KEY.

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

    DATA lt_item TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    DATA ls_item LIKE LINE OF lt_item.
      DATA temp1 TYPE zabapdoc_cl_adoc_smp_delivery=>ty_s_row.
    DATA temp2 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp3 LIKE LINE OF temp2.
    DATA temp4 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    lt_item = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT lt_item INTO ls_item.
      CLEAR temp1.
      temp1-position = ls_item-position.
      temp1-number = ls_item-number.
      temp1-name = ls_item-name.
      temp1-quantity = zabapdoc_cl_adoc_smp_data=>number_text( ls_item-quantity ).
      temp1-unit = ls_item-unit_text.
      INSERT temp1 INTO TABLE lt_row.
    ENDLOOP.

    " the header row comes back on the next page
    CLEAR temp2.
    CLEAR temp3.
    temp3-name = `POSITION`.
    temp3-title = `Pos.`.
    temp3-width = 14.
    temp3-align = `R`.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-name = `NUMBER`.
    temp3-title = `Article`.
    temp3-width = 26.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-name = `NAME`.
    temp3-title = `Description`.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-name = `QUANTITY`.
    temp3-title = `Quantity`.
    temp3-width = 24.
    temp3-align = `R`.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-name = `UNIT`.
    temp3-title = `Unit`.
    temp3-width = 14.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp4.
    temp4-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    temp4-zebra = `F2F2F2`.
    layout->table( columns     = temp2
                   rows        = lt_row
                   header_font = pdf->font( `Helvetica-Bold` )
                   options     = temp4 ).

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

    DATA ls_item LIKE LINE OF items.
      DATA temp4 LIKE sy-subrc.
      DATA temp5 LIKE sy-tabix.
        DATA temp6 TYPE zabapdoc_cl_adoc_smp_delivery=>ty_s_total.
      FIELD-SYMBOLS <temp7> TYPE zabapdoc_cl_adoc_smp_delivery=>ty_s_total.
DATA lr_total LIKE REF TO <temp7>.
    DATA ls_total LIKE LINE OF lt_total.
      DATA temp8 TYPE string.
    LOOP AT items INTO ls_item.
      temp5 = sy-tabix.
      READ TABLE lt_total WITH KEY unit = ls_item-unit_text TRANSPORTING NO FIELDS.
      temp4 = sy-subrc.
      sy-tabix = temp5.
      IF NOT temp4 = 0.
        CLEAR temp6.
        temp6-unit = ls_item-unit_text.
        INSERT temp6 INTO TABLE lt_total.
      ENDIF.
      READ TABLE lt_total WITH KEY unit = ls_item-unit_text ASSIGNING <temp7>.
IF sy-subrc <> 0.
  ASSERT 1 = 0.
ENDIF.
GET REFERENCE OF <temp7> INTO lr_total.
      lr_total->quantity = lr_total->quantity + ls_item-quantity.
    ENDLOOP.

    LOOP AT lt_total INTO ls_total.
      IF sy-tabix > 1.
        temp8 = `, `.
      ELSE.
        CLEAR temp8.
      ENDIF.
      result = |{ result }{ temp8 }| &&
               |{ zabapdoc_cl_adoc_smp_data=>number_text( ls_total-quantity ) } { ls_total-unit }|.
    ENDLOOP.
  ENDMETHOD.


  METHOD signature.
    DATA lv_y TYPE f.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.

    " two lines to sign on, side by side - drawn at fixed places below the table,
    " on one page with the sentence above them
    layout->add_space( 8 )->ensure_space( 25 )->text( `Goods received in good order:` )->add_space( 12 ).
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
