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
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    "! The currency of every price, ISO 4217
    CONSTANTS currency TYPE string VALUE `EUR`.
    "! The order the samples deliver, invoice and confirm
    CONSTANTS order_number TYPE string VALUE `4500012345`.
    "! The day of every document of the samples
    CONSTANTS date TYPE d VALUE '20270115'.

    CLASS-METHODS seller
      RETURNING
        VALUE(result) TYPE ty_s_party.

    CLASS-METHODS buyer
      RETURNING
        VALUE(result) TYPE ty_s_party.

    "! The items of the order: bolts, nuts and washers in four sizes, and a
    "! few more - enough to run over a page break
    CLASS-METHODS items
      RETURNING
        VALUE(result) TYPE ty_t_item.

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

    CLEAR result.
    result-name = `ACME GmbH`.
    result-street = `Example Street 1`.
    result-post_code = `10115`.
    result-city = `Berlin`.
    result-country = `DE`.
    result-vat_id = `DE123456789`.
    result-email = `invoice@acme.example`.
    result-phone = `+49 30 1234567`.
    result-iban = `DE91100000000123456789`.

  ENDMETHOD.

  METHOD buyer.

    CLEAR result.
    result-name = `Example AG`.
    result-street = `Sample Road 2`.
    result-post_code = `20095`.
    result-city = `Hamburg`.
    result-country = `DE`.
    result-vat_id = `DE987654321`.
    result-email = `invoices@example.example`.

  ENDMETHOD.

  METHOD items.
    DATA temp5 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
    DATA temp6 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
    DATA temp7 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
    DATA temp8 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
    DATA temp9 LIKE LINE OF result.
    DATA lr_item LIKE REF TO temp9.

    result = fasteners( ).
    CLEAR temp5.
    temp5-number = `C-315`.
    temp5-name = `Cable 3 x 1.5 mm2`.
    temp5-quantity = 50.
    temp5-unit = `MTR`.
    temp5-unit_text = `m`.
    temp5-price = `1.20`.
    temp5-vat_rate = 19.
    INSERT temp5 INTO TABLE result.
    CLEAR temp6.
    temp6-number = `L-100`.
    temp6-name = `Lubricant`.
    temp6-quantity = 2.
    temp6-unit = `KGM`.
    temp6-unit_text = `kg`.
    temp6-price = `12.50`.
    temp6-vat_rate = 19.
    INSERT temp6 INTO TABLE result.
    CLEAR temp7.
    temp7-number = `P-800`.
    temp7-name = `Pallet, wooden`.
    temp7-quantity = 2.
    temp7-unit = `H87`.
    temp7-unit_text = `pc`.
    temp7-price = `15.00`.
    temp7-vat_rate = 19.
    INSERT temp7 INTO TABLE result.
    " a printed book has the reduced rate - a second row of the VAT breakdown
    CLEAR temp8.
    temp8-number = `M-001`.
    temp8-name = `Assembly manual, printed`.
    temp8-quantity = 1.
    temp8-unit = `H87`.
    temp8-unit_text = `pc`.
    temp8-price = `24.00`.
    temp8-vat_rate = 7.
    INSERT temp8 INTO TABLE result.

    LOOP AT result REFERENCE INTO lr_item.
      lr_item->position = sy-tabix * 10.
    ENDLOOP.

  ENDMETHOD.

  METHOD fasteners.

    DATA temp10 TYPE string_table.
    DATA lt_size LIKE temp10.
    DATA lv_size LIKE LINE OF lt_size.
        DATA lv_length TYPE i.
        DATA temp12 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
        DATA temp1 TYPE ty_amount.
      DATA temp13 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
      DATA temp2 TYPE ty_amount.
      DATA temp14 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
      DATA temp3 TYPE ty_amount.
    CLEAR temp10.
    INSERT `6` INTO TABLE temp10.
    INSERT `8` INTO TABLE temp10.
    INSERT `10` INTO TABLE temp10.
    INSERT `12` INTO TABLE temp10.
    lt_size = temp10.

    LOOP AT lt_size INTO lv_size.
      DO 5 TIMES.
        lv_length = 10 + sy-index * 10.
        CLEAR temp12.
        temp12-number = |B-{ lv_size }-{ lv_length }|.
        temp12-name = |Hex bolt M{ lv_size } x { lv_length }, zinc plated|.
        temp12-quantity = 100 * sy-index.
        temp12-unit = `H87`.
        temp12-unit_text = `pc`.
        temp1 = lv_size * lv_length / 1000.
        temp12-price = temp1.
        temp12-vat_rate = 19.
        INSERT temp12 INTO TABLE result.
      ENDDO.
      CLEAR temp13.
      temp13-number = |N-{ lv_size }|.
      temp13-name = |Hex nut M{ lv_size }|.
      temp13-quantity = 500.
      temp13-unit = `H87`.
      temp13-unit_text = `pc`.
      temp2 = lv_size / 100.
      temp13-price = temp2.
      temp13-vat_rate = 19.
      INSERT temp13 INTO TABLE result.
      CLEAR temp14.
      temp14-number = |W-{ lv_size }|.
      temp14-name = |Washer M{ lv_size }|.
      temp14-quantity = 500.
      temp14-unit = `H87`.
      temp14-unit_text = `pc`.
      temp3 = lv_size / 200.
      temp14-price = temp3.
      temp14-vat_rate = 19.
      INSERT temp14 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD logo.

    " a blue square with a white roof, the name beside it
    result = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 40" width="160" height="40">` &&
             `<rect x="0" y="0" width="40" height="40" rx="6" fill="#1F4E79"/>` &&
             `<path d="M8 28 L20 10 L32 28 Z" fill="#FFFFFF"/>` &&
             `<rect x="17" y="21" width="6" height="7" fill="#1F4E79"/>` &&
             `<text x="48" y="27" font-family="Helvetica" font-size="20" font-weight="bold" fill="#1F4E79">ACME GmbH</text>` &&
             `</svg>`.

  ENDMETHOD.

ENDCLASS.
