CLASS zabapdoc_cl_adoc_smp_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The made-up data the samples share: who sells, who buys, what, and the
    " logo of the seller. Every name, address, number and account here is
    " invented and meant to look so - ACME GmbH, Example AG, the VAT id
    " DE123456789, the IBAN of the examples of the format.

    TYPES ty_amount TYPE p LENGTH 16 DECIMALS 2.
    TYPES ty_quantity TYPE p LENGTH 13 DECIMALS 3.
    TYPES ty_percent TYPE p LENGTH 5 DECIMALS 2.

    TYPES:
      BEGIN OF ty_s_party,
        name      TYPE string,
        street    TYPE string,
        post_code TYPE string,
        city      TYPE string,
        "! ISO 3166-1 alpha-2
        country   TYPE string,
        vat_id    TYPE string,
        email     TYPE string,
        phone     TYPE string,
        iban      TYPE string,
      END OF ty_s_party.

    TYPES:
      BEGIN OF ty_s_item,
        position  TYPE i,
        "! the article number of the seller
        number    TYPE string,
        name      TYPE string,
        quantity  TYPE ty_quantity,
        "! the unit as UN/ECE Recommendation 20 codes it: H87 piece, MTR metre, KGM kilogram
        unit      TYPE string,
        "! the unit as a person reads it
        unit_text TYPE string,
        "! the net price of one unit
        price     TYPE ty_amount,
        vat_rate  TYPE ty_percent,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.

    "! The currency of every price, ISO 4217
    CONSTANTS currency TYPE string VALUE `EUR`.
    "! The order the samples deliver, invoice and confirm
    CONSTANTS order_number TYPE string VALUE `4500012345`.
    "! The day of every document of the samples
    CONSTANTS date TYPE d VALUE '20270115'.

    "! Who sells: the sender of every document
    CLASS-METHODS seller
      RETURNING
        VALUE(result) TYPE ty_s_party.

    "! Who buys: the recipient of every document
    CLASS-METHODS buyer
      RETURNING
        VALUE(result) TYPE ty_s_party.

    "! The items of the order: bolts, nuts and washers in four sizes, and a
    "! few more - enough to run over a page break
    CLASS-METHODS items
      RETURNING
        VALUE(result) TYPE ty_t_item.

    "! A quantity or a rate as a person reads it: its decimals without the
    "! zeros at the end - 100 and 2.5, not 100.000 and not 3
    CLASS-METHODS number_text
      IMPORTING
        val           TYPE ty_quantity
      RETURNING
        VALUE(result) TYPE string.

    "! The logo of the seller, an SVG drawn for these samples
    CLASS-METHODS logo
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    CLASS-METHODS fasteners
      RETURNING
        VALUE(result) TYPE ty_t_item.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_data IMPLEMENTATION.

  METHOD seller.

    result = VALUE #( name      = `ACME GmbH`
                      street    = `Example Street 1`
                      post_code = `10115`
                      city      = `Berlin`
                      country   = `DE`
                      vat_id    = `DE123456789`
                      email     = `invoice@acme.example`
                      phone     = `+49 30 1234567`
                      iban      = `DE91100000000123456789` ).

  ENDMETHOD.

  METHOD buyer.

    result = VALUE #( name      = `Example AG`
                      street    = `Sample Road 2`
                      post_code = `20095`
                      city      = `Hamburg`
                      country   = `DE`
                      vat_id    = `DE987654321`
                      email     = `invoices@example.example` ).

  ENDMETHOD.

  METHOD items.

    result = fasteners( ).
    INSERT VALUE #( number = `C-315` name = `Cable 3 x 1.5 mm2` quantity = 50
                    unit = `MTR` unit_text = `m` price = `1.20` vat_rate = 19 ) INTO TABLE result.
    INSERT VALUE #( number = `L-100` name = `Lubricant` quantity = 2
                    unit = `KGM` unit_text = `kg` price = `12.50` vat_rate = 19 ) INTO TABLE result.
    INSERT VALUE #( number = `P-800` name = `Pallet, wooden` quantity = 2
                    unit = `H87` unit_text = `pc` price = `15.00` vat_rate = 19 ) INTO TABLE result.
    " a printed book has the reduced rate - a second row of the VAT breakdown
    INSERT VALUE #( number = `M-001` name = `Assembly manual, printed` quantity = 1
                    unit = `H87` unit_text = `pc` price = `24.00` vat_rate = 7 ) INTO TABLE result.

    LOOP AT result REFERENCE INTO DATA(lr_item).
      lr_item->position = sy-tabix * 10.
    ENDLOOP.

  ENDMETHOD.

  METHOD fasteners.

    DATA(lt_size) = VALUE string_table( ( `6` ) ( `8` ) ( `10` ) ( `12` ) ).

    LOOP AT lt_size INTO DATA(lv_size).
      DO 5 TIMES.
        DATA(lv_length) = 10 + sy-index * 10.
        INSERT VALUE #( number    = |B-{ lv_size }-{ lv_length }|
                        name      = |Hex bolt M{ lv_size } x { lv_length }, zinc plated|
                        quantity  = 100 * sy-index
                        unit      = `H87`
                        unit_text = `pc`
                        price     = CONV ty_amount( lv_size * lv_length / 1000 )
                        vat_rate  = 19 ) INTO TABLE result.
      ENDDO.
      INSERT VALUE #( number = |N-{ lv_size }| name = |Hex nut M{ lv_size }| quantity = 500
                      unit = `H87` unit_text = `pc` price = CONV ty_amount( lv_size / 100 )
                      vat_rate = 19 ) INTO TABLE result.
      INSERT VALUE #( number = |W-{ lv_size }| name = |Washer M{ lv_size }| quantity = 500
                      unit = `H87` unit_text = `pc` price = CONV ty_amount( lv_size / 200 )
                      vat_rate = 19 ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD number_text.
    result = shift_right( val = shift_right( val = |{ val }|
                                             sub = `0` )
                          sub = `.` ).
  ENDMETHOD.


  METHOD logo.

    " a blue square with a white roof, the name beside it
    result = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 40" width="160" height="40">` &&
             `<rect x="0" y="0" width="40" height="40" rx="6" fill="#1F4E79"/>` &&
             `<path d="M8 28 L20 10 L32 28 Z" fill="#FFFFFF"/>` &&
             `<rect x="17" y="21" width="6" height="7" fill="#1F4E79"/>` &&
             `<text x="48" y="27" font-family="Helvetica" font-size="20" font-weight="bold" ` &&
             `fill="#1F4E79">ACME GmbH</text>` &&
             `</svg>`.

  ENDMETHOD.

ENDCLASS.
