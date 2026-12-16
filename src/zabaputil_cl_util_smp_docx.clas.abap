CLASS zabaputil_cl_util_smp_docx DEFINITION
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
    "   DATA(lv_docx) = zabaputil_cl_util_smp_docx=>run( ).

    TYPES:
      BEGIN OF ty_s_item,
        position TYPE i,
        number   TYPE string,
        name     TYPE string,
        quantity TYPE string,
        amount   TYPE zabaputil_cl_util_smp_data=>ty_amount,
        currency TYPE c LENGTH 5,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.

    "! The data of the template: a component per placeholder
    TYPES:
      BEGIN OF ty_s_order,
        number    TYPE string,
        date      TYPE d,
        name      TYPE string,
        street    TYPE string,
        city      TYPE string,
        note      TYPE string,
        total     TYPE zabaputil_cl_util_smp_data=>ty_amount,
        currency  TYPE c LENGTH 5,
        t_items   TYPE ty_t_item,
      END OF ty_s_order.

    "! The order confirmation: the template filled with the order
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring
      RAISING
        zabaputil_cx_util_docx_error.

    "! The template with its placeholders
    CLASS-METHODS template
      RETURNING
        VALUE(result) TYPE xstring
      RAISING
        zabaputil_cx_util_docx_error.

    "! The order of smp_data as the template names it
    CLASS-METHODS order
      RETURNING
        VALUE(result) TYPE ty_s_order.

  PRIVATE SECTION.

    "! The row of the table of the template: a placeholder per column
    TYPES:
      BEGIN OF ty_s_row,
        position TYPE string,
        number   TYPE string,
        name     TYPE string,
        quantity TYPE string,
        amount   TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

ENDCLASS.


CLASS zabaputil_cl_util_smp_docx IMPLEMENTATION.

  METHOD run.

    result = zabaputil_cl_util_docx=>fill( template = template( )
                                           data     = order( ) ).

  ENDMETHOD.

  METHOD template.

    DATA(ls_seller) = zabaputil_cl_util_smp_data=>seller( ).
    DATA(lo_doc) = zabaputil_cl_util_docx=>create( ).

    lo_doc->header( text      = |{ ls_seller-name } - { ls_seller-street } - { ls_seller-post_code } { ls_seller-city }|
                    alignment = zabaputil_cl_util_docx_doc=>cs_alignment-right ).
    lo_doc->footer( text      = `Order confirmation {NUMBER} - page {PAGE} of {PAGES}`
                    alignment = zabaputil_cl_util_docx_doc=>cs_alignment-center ).
    " the address of the buyer: {NAME} and its neighbours, a line each
    lo_doc->paragraph( `{NAME}<br>{STREET}<br>{CITY}` ).
    lo_doc->paragraph( text      = |{ ls_seller-city }, \{DATE:date\}|
                       alignment = zabaputil_cl_util_docx_doc=>cs_alignment-right ).
    lo_doc->paragraph( text  = `Order confirmation {NUMBER}`
                       style = zabaputil_cl_util_docx_doc=>cs_style-title ).
    lo_doc->paragraph( `Dear Sir or Madam,<br>thank you for your order. We confirm the following <b>items</b>:` ).

    " one row of placeholders between {#T_ITEMS} and {/T_ITEMS}: fill( ) repeats it per item
    lo_doc->table( data       = VALUE ty_t_row( ( position = `{#T_ITEMS}{POSITION}`
                                                  number   = `{NUMBER}`
                                                  name     = `{NAME}`
                                                  quantity = `{QUANTITY}`
                                                  amount   = `{AMOUNT:amount:CURRENCY}{/T_ITEMS}` ) )
                   titles     = VALUE #( ( `Pos.` ) ( `Article` ) ( `Description` ) ( `Quantity` ) ( `Amount` ) )
                   widths     = VALUE #( ( 14 ) ( 22 ) ( 70 ) ( 22 ) ( 32 ) )
                   alignments = VALUE #( ( `right` ) ( `left` ) ( `left` ) ( `right` ) ( `right` ) ) ).
    lo_doc->paragraph( text      = `<b>Total net {TOTAL:amount:CURRENCY}</b>`
                       alignment = zabaputil_cl_util_docx_doc=>cs_alignment-right ).
    " kept only when the order has a note
    lo_doc->paragraph( `{?NOTE}<i>Note: {NOTE}</i>{/NOTE}` ).
    lo_doc->paragraph( |Kind regards<br>{ ls_seller-name }| ).
    result = lo_doc->render( ).

  ENDMETHOD.

  METHOD order.

    DATA(ls_buyer) = zabaputil_cl_util_smp_data=>buyer( ).

    result = VALUE #( number   = zabaputil_cl_util_smp_data=>order_number
                      date     = zabaputil_cl_util_smp_data=>date
                      name     = ls_buyer-name
                      street   = ls_buyer-street
                      city     = |{ ls_buyer-post_code } { ls_buyer-city }|
                      note     = `The bolts M10 and M12 follow nine days after the rest of the order.`
                      currency = zabaputil_cl_util_smp_data=>currency ).

    LOOP AT zabaputil_cl_util_smp_data=>items( ) INTO DATA(ls_item).
      " a quantity with its unit as a person reads it, the amount of quantity and price
      INSERT VALUE #( position = ls_item-position
                      number   = ls_item-number
                      name     = ls_item-name
                      quantity = |{ CONV i( ls_item-quantity ) } { ls_item-unit_text }|
                      amount   = ls_item-quantity * ls_item-price
                      currency = zabaputil_cl_util_smp_data=>currency ) INTO TABLE result-t_items.
      result-total = result-total + ls_item-quantity * ls_item-price.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
