CLASS zabaputil_cl_util_smp_einv DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " An e-invoice with abap-einvoice: the order of smp_data as the data of
    " EN 16931, the amounts calculated from quantities and prices, written as
    " an XRechnung - in the syntax CII by run( ), in UBL by ubl( ).
    "
    "   DATA(lv_xml) = zabaputil_cl_util_smp_einv=>run( ).

    CONSTANTS number TYPE string VALUE `INV-2027-0001`.

    "! The invoice as XML: XRechnung, CII
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

    "! The same invoice as XML: XRechnung, UBL
    CLASS-METHODS ubl
      RETURNING
        VALUE(result) TYPE xstring.

    "! The invoice as data, with its amounts - for the samples that print it
    CLASS-METHODS invoice
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_einv=>ty_s_invoice.

  PRIVATE SECTION.

    CLASS-METHODS party
      IMPORTING
        val           TYPE zabaputil_cl_util_smp_data=>ty_s_party
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_einv=>ty_s_party.

ENDCLASS.


CLASS zabaputil_cl_util_smp_einv IMPLEMENTATION.

  METHOD run.

    result = zabaputil_cl_util_einv=>write( invoice = invoice( )
                                            syntax  = zabaputil_cl_util_einv=>syntaxes-cii
                                            profile = zabaputil_cl_util_einv=>profiles-xrechnung ).

  ENDMETHOD.

  METHOD ubl.

    result = zabaputil_cl_util_einv=>write( invoice = invoice( )
                                            syntax  = zabaputil_cl_util_einv=>syntaxes-ubl
                                            profile = zabaputil_cl_util_einv=>profiles-xrechnung ).

  ENDMETHOD.

  METHOD invoice.

    DATA(ls_seller) = zabaputil_cl_util_smp_data=>seller( ).

    result = VALUE #(
      number          = number
      issue_date      = zabaputil_cl_util_smp_data=>date
      type_code       = zabaputil_cl_util_einv=>type_codes-invoice
      currency        = zabaputil_cl_util_smp_data=>currency
      due_date        = zabaputil_cl_util_smp_data=>date + 30
      " the Leitweg-ID of a German buyer; made up, as everything here
      buyer_reference = `04011000-12345-34`
      order_ref       = zabaputil_cl_util_smp_data=>order_number
      seller          = party( ls_seller )
      buyer           = party( zabaputil_cl_util_smp_data=>buyer( ) )
      delivery        = VALUE #( date = zabaputil_cl_util_smp_data=>date )
      payment         = VALUE #( means_code = `58`
                                 t_account  = VALUE #( ( id = ls_seller-iban name = ls_seller-name ) )
                                 terms      = `Payable within 30 days net` ) ).
    " XRechnung asks for a contact at the seller
    result-seller-contact = VALUE #( name  = `Accounts receivable`
                                     phone = ls_seller-phone
                                     email = ls_seller-email ).

    LOOP AT zabaputil_cl_util_smp_data=>items( ) INTO DATA(ls_item).
      INSERT VALUE #( id             = |{ ls_item-position }|
                      name           = ls_item-name
                      seller_item_id = ls_item-number
                      quantity       = ls_item-quantity
                      unit           = ls_item-unit
                      net_price      = ls_item-price
                      vat_category   = `S`
                      vat_rate       = ls_item-vat_rate ) INTO TABLE result-t_line.
    ENDLOOP.

    " the line amounts, the VAT breakdown and the totals - computed, not typed in
    result = zabaputil_cl_util_einv=>calculate( result ).

  ENDMETHOD.

  METHOD party.

    result = VALUE #( name               = val-name
                      vat_id             = val-vat_id
                      electronic_address = VALUE #( id = val-email scheme = `EM` )
                      address            = VALUE #( line1     = val-street
                                                    post_code = val-post_code
                                                    city      = val-city
                                                    country   = val-country ) ).

  ENDMETHOD.

ENDCLASS.
