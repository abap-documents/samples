CLASS zabapdoc_cl_adoc_smp_docx DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " An order confirmation as a Word document with abap-docx. template( )
    " builds the template with create( ) - in a system it is written in Word
    " by the department, a sample reads no file. run( ) fills it with the
    " order of smp_data: values, a date in the user's format, a table row
    " repeated per item and a paragraph kept because its value is there.
    "
    "   DATA(lv_docx) = zabapdoc_cl_adoc_smp_docx=>run( ).

    TYPES:
      BEGIN OF ty_s_item,
        position TYPE i,
        number   TYPE string,
        name     TYPE string,
        quantity TYPE string,
        amount   TYPE zabapdoc_cl_adoc_smp_data=>ty_amount,
        currency TYPE c LENGTH 5,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.

    TYPES:
      "! The data of the template: a component per placeholder
      BEGIN OF ty_s_order,
        sender   TYPE string,
        company  TYPE string,
        place    TYPE string,
        number   TYPE string,
        date     TYPE d,
        name     TYPE string,
        street   TYPE string,
        city     TYPE string,
        note     TYPE string,
        total    TYPE zabapdoc_cl_adoc_smp_data=>ty_amount,
        currency TYPE c LENGTH 5,
        t_items  TYPE ty_t_item,
      END OF ty_s_order.

    "! The order confirmation: the template filled with the order
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

    "! The template with its placeholders
    CLASS-METHODS template
      RETURNING
        VALUE(result) TYPE xstring.

    "! The order of smp_data as the template names it
    CLASS-METHODS order
      RETURNING
        VALUE(result) TYPE ty_s_order.

  PRIVATE SECTION.

    TYPES:
      "! The row of the table of the template: a placeholder per column
      BEGIN OF ty_s_row,
        position TYPE string,
        number   TYPE string,
        name     TYPE string,
        quantity TYPE string,
        amount   TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_docx IMPLEMENTATION.

  METHOD run.

    result = zabapdoc_cl_adoc_docx=>fill( template = template( )
                                          data     = order( ) ).

  ENDMETHOD.

  METHOD template.

    " header( ), paragraph( ) and table( ) read their text as markup, so no data goes in here:
    " fill( ) writes a value as it stands, also one with < or & in it
    DATA(lo_doc) = zabapdoc_cl_adoc_docx=>create( ).

    lo_doc->header( text      = `{SENDER}`
                    alignment = zabapdoc_cl_adoc_docx_doc=>cs_alignment-right ).
    lo_doc->footer( text      = `Order confirmation {NUMBER} - page {PAGE} of {PAGES}`
                    alignment = zabapdoc_cl_adoc_docx_doc=>cs_alignment-center ).
    " the address of the buyer: {NAME} and its neighbours, a line each
    lo_doc->paragraph( `{NAME}<br>{STREET}<br>{CITY}` ).
    lo_doc->paragraph( text      = `{PLACE}, {DATE:date}`
                       alignment = zabapdoc_cl_adoc_docx_doc=>cs_alignment-right ).
    lo_doc->paragraph( text  = `Order confirmation {NUMBER}`
                       style = zabapdoc_cl_adoc_docx_doc=>cs_style-title ).
    lo_doc->paragraph( `Dear Sir or Madam,<br>Thank you for your order. We confirm the following <b>items</b>:` ).

    " one row of placeholders between {#T_ITEMS} and {/T_ITEMS}: fill( ) repeats it per item
    lo_doc->table( data       = VALUE ty_t_row( ( position = `{#T_ITEMS}{POSITION}`
                                                  number   = `{NUMBER}`
                                                  name     = `{NAME}`
                                                  quantity = `{QUANTITY}`
                                                  amount   = `{AMOUNT:amount:CURRENCY}{/T_ITEMS}` ) )
                   titles     = VALUE #( ( `Pos.` ) ( `Article` ) ( `Description` ) ( `Quantity` ) ( `Amount` ) )
                   widths     = VALUE #( ( `14` ) ( `22` ) ( `70` ) ( `22` ) ( `32` ) )
                   alignments = VALUE #( ( `right` ) ( `left` ) ( `left` ) ( `right` ) ( `right` ) ) ).
    lo_doc->paragraph( text      = `<b>Total net {TOTAL:amount:CURRENCY}</b>`
                       alignment = zabapdoc_cl_adoc_docx_doc=>cs_alignment-right ).
    " kept only when the order has a note
    lo_doc->paragraph( `{?NOTE}<i>Note: {NOTE}</i>{/NOTE}` ).
    lo_doc->paragraph( `Kind regards<br>{COMPANY}` ).
    result = lo_doc->render( ).

  ENDMETHOD.

  METHOD order.

    DATA(ls_seller) = zabapdoc_cl_adoc_smp_data=>seller( ).
    DATA(ls_buyer) = zabapdoc_cl_adoc_smp_data=>buyer( ).

    result = VALUE #( sender   = |{ ls_seller-name } - { ls_seller-street } - | &&
                                 |{ ls_seller-post_code } { ls_seller-city }|
                      company  = ls_seller-name
                      place    = ls_seller-city
                      number   = zabapdoc_cl_adoc_smp_data=>order_number
                      date     = zabapdoc_cl_adoc_smp_data=>date
                      name     = ls_buyer-name
                      street   = ls_buyer-street
                      city     = |{ ls_buyer-post_code } { ls_buyer-city }|
                      note     = `The bolts M10 and M12 follow nine days after the rest of the order.`
                      currency = zabapdoc_cl_adoc_smp_data=>currency ).

    LOOP AT zabapdoc_cl_adoc_smp_data=>items( ) INTO DATA(ls_item).
      " a quantity with its unit as a person reads it, the amount of quantity and price
      DATA(lv_amount) = CONV zabapdoc_cl_adoc_smp_data=>ty_amount( ls_item-quantity * ls_item-price ).
      INSERT VALUE #( position = ls_item-position
                      number   = ls_item-number
                      name     = ls_item-name
                      quantity = |{ zabapdoc_cl_adoc_smp_data=>number_text( ls_item-quantity ) } { ls_item-unit_text }|
                      amount   = lv_amount
                      currency = zabapdoc_cl_adoc_smp_data=>currency ) INTO TABLE result-t_items.
      result-total = result-total + lv_amount.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
