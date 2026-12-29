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
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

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
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_docx IMPLEMENTATION.

  METHOD run.

    result = zabapdoc_cl_adoc_docx=>fill( template = template( )
                                          data     = order( ) ).

  ENDMETHOD.

  METHOD template.

    " header( ), paragraph( ) and table( ) read their text as markup, so no data goes in here:
    " fill( ) writes a value as it stands, also one with < or & in it
    DATA lo_doc TYPE REF TO zabapdoc_cl_adoc_docx_doc.
    DATA temp3 TYPE ty_t_row.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp1 TYPE string_table.
    DATA temp2 TYPE zabapdoc_cl_adoc_docx_doc=>ty_t_mm.
    DATA temp5 TYPE string_table.
    lo_doc = zabapdoc_cl_adoc_docx=>create( ).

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
    CLEAR temp3.
    temp4-position = `{#T_ITEMS}{POSITION}`.
    temp4-number = `{NUMBER}`.
    temp4-name = `{NAME}`.
    temp4-quantity = `{QUANTITY}`.
    temp4-amount = `{AMOUNT:amount:CURRENCY}{/T_ITEMS}`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp1.
    INSERT `Pos.` INTO TABLE temp1.
    INSERT `Article` INTO TABLE temp1.
    INSERT `Description` INTO TABLE temp1.
    INSERT `Quantity` INTO TABLE temp1.
    INSERT `Amount` INTO TABLE temp1.
    CLEAR temp2.
    INSERT `14` INTO TABLE temp2.
    INSERT `22` INTO TABLE temp2.
    INSERT `70` INTO TABLE temp2.
    INSERT `22` INTO TABLE temp2.
    INSERT `32` INTO TABLE temp2.
    CLEAR temp5.
    INSERT `right` INTO TABLE temp5.
    INSERT `left` INTO TABLE temp5.
    INSERT `left` INTO TABLE temp5.
    INSERT `right` INTO TABLE temp5.
    INSERT `right` INTO TABLE temp5.
    lo_doc->table( data       = temp3
                   titles     = temp1
                   widths     = temp2
                   alignments = temp5 ).
    lo_doc->paragraph( text      = `<b>Total net {TOTAL:amount:CURRENCY}</b>`
                       alignment = zabapdoc_cl_adoc_docx_doc=>cs_alignment-right ).
    " kept only when the order has a note
    lo_doc->paragraph( `{?NOTE}<i>Note: {NOTE}</i>{/NOTE}` ).
    lo_doc->paragraph( `Kind regards<br>{COMPANY}` ).
    result = lo_doc->render( ).

  ENDMETHOD.

  METHOD order.

    DATA ls_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA ls_buyer TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA temp5 TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    DATA ls_item LIKE LINE OF temp5.
      DATA temp6 TYPE zabapdoc_cl_adoc_smp_data=>ty_amount.
      DATA lv_amount LIKE temp6.
      DATA temp7 TYPE zabapdoc_cl_adoc_smp_docx=>ty_s_item.
    ls_seller = zabapdoc_cl_adoc_smp_data=>seller( ).
    ls_buyer = zabapdoc_cl_adoc_smp_data=>buyer( ).

    CLEAR result.
    result-sender = |{ ls_seller-name } - { ls_seller-street } - | &&
|{ ls_seller-post_code } { ls_seller-city }|.
    result-company = ls_seller-name.
    result-place = ls_seller-city.
    result-number = zabapdoc_cl_adoc_smp_data=>order_number.
    result-date = zabapdoc_cl_adoc_smp_data=>date.
    result-name = ls_buyer-name.
    result-street = ls_buyer-street.
    result-city = |{ ls_buyer-post_code } { ls_buyer-city }|.
    result-note = `The bolts M10 and M12 follow nine days after the rest of the order.`.
    result-currency = zabapdoc_cl_adoc_smp_data=>currency.

    temp5 = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT temp5 INTO ls_item.
      " a quantity with its unit as a person reads it, the amount of quantity and price
      temp6 = ls_item-quantity * ls_item-price.
      lv_amount = temp6.
      CLEAR temp7.
      temp7-position = ls_item-position.
      temp7-number = ls_item-number.
      temp7-name = ls_item-name.
      temp7-quantity = |{ zabapdoc_cl_adoc_smp_data=>number_text( ls_item-quantity ) } { ls_item-unit_text }|.
      temp7-amount = lv_amount.
      temp7-currency = zabapdoc_cl_adoc_smp_data=>currency.
      INSERT temp7 INTO TABLE result-t_items.
      result-total = result-total + lv_amount.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
