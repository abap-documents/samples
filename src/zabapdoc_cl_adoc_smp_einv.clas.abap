CLASS zabapdoc_cl_adoc_smp_einv DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " An e-invoice with abap-einvoice: the order of smp_data as the data of
    " EN 16931, the amounts calculated from quantities and prices, written as
    " an XRechnung - in the syntax CII by run( ), in UBL by ubl( ).
    "
    "   DATA(lv_xml) = zabapdoc_cl_adoc_smp_einv=>run( ).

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
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.

  PRIVATE SECTION.

    CLASS-METHODS party
      IMPORTING
        val           TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_einv=>ty_s_party.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_einv IMPLEMENTATION.

  METHOD run.

    result = zabapdoc_cl_adoc_einv=>write( invoice = invoice( )
                                            syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                            profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

  ENDMETHOD.

  METHOD ubl.

    result = zabapdoc_cl_adoc_einv=>write( invoice = invoice( )
                                            syntax  = zabapdoc_cl_adoc_einv=>syntaxes-ubl
                                            profile = zabapdoc_cl_adoc_einv=>profiles-xrechnung ).

  ENDMETHOD.

  METHOD invoice.

    DATA ls_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA temp3 TYPE zabapdoc_cl_adoc_einv=>ty_t_account.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp1 TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    DATA ls_item LIKE LINE OF temp1.
      DATA temp2 TYPE zabapdoc_cl_adoc_einv=>ty_s_line.
    ls_seller = zabapdoc_cl_adoc_smp_data=>seller( ).

    CLEAR result.
    result-number = number.
    result-issue_date = zabapdoc_cl_adoc_smp_data=>date.
    result-type_code = zabapdoc_cl_adoc_einv=>type_codes-invoice.
    result-currency = zabapdoc_cl_adoc_smp_data=>currency.
    result-due_date = zabapdoc_cl_adoc_smp_data=>date + 30.
    result-buyer_reference = `04011000-12345-34`.
    result-order_ref = zabapdoc_cl_adoc_smp_data=>order_number.
    result-seller = party( ls_seller ).
    result-buyer = party( zabapdoc_cl_adoc_smp_data=>buyer( ) ).
    CLEAR result-delivery.
    result-delivery-date = zabapdoc_cl_adoc_smp_data=>date.
    CLEAR result-payment.
    result-payment-means_code = `58`.
    CLEAR temp3.
    temp4-id = ls_seller-iban.
    temp4-name = ls_seller-name.
    INSERT temp4 INTO TABLE temp3.
    result-payment-t_account = temp3.
    result-payment-terms = `Payable within 30 days net`.
    " XRechnung asks for a contact at the seller
    CLEAR result-seller-contact.
    result-seller-contact-name = `Accounts receivable`.
    result-seller-contact-phone = ls_seller-phone.
    result-seller-contact-email = ls_seller-email.

    temp1 = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT temp1 INTO ls_item.
      CLEAR temp2.
      temp2-id = |{ ls_item-position }|.
      temp2-name = ls_item-name.
      temp2-seller_item_id = ls_item-number.
      temp2-quantity = ls_item-quantity.
      temp2-unit = ls_item-unit.
      temp2-net_price = ls_item-price.
      temp2-vat_category = `S`.
      temp2-vat_rate = ls_item-vat_rate.
      INSERT temp2 INTO TABLE result-t_line.
    ENDLOOP.

    " the line amounts, the VAT breakdown and the totals - computed, not typed in
    result = zabapdoc_cl_adoc_einv=>calculate( result ).

  ENDMETHOD.

  METHOD party.

    CLEAR result.
    result-name = val-name.
    result-vat_id = val-vat_id.
    CLEAR result-electronic_address.
    result-electronic_address-id = val-email.
    result-electronic_address-scheme = `EM`.
    CLEAR result-address.
    result-address-line1 = val-street.
    result-address-post_code = val-post_code.
    result-address-city = val-city.
    result-address-country = val-country.

  ENDMETHOD.

ENDCLASS.
