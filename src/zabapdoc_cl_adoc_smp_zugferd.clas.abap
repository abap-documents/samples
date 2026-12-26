CLASS zabapdoc_cl_adoc_smp_zugferd DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " An invoice as a ZUGFeRD file with abap-pdf and abap-einvoice: the PDF a
    " person reads, the XML a program reads, in one file. The invoice of
    " smp_einv is printed - letterhead, items, VAT breakdown, totals, payment
    " terms - in the font built into abap-pdf, and the same invoice written as
    " CII is embedded with attach_invoice( ), profile EN 16931, which makes
    " the file a PDF/A-3. Page and XML take their amounts from the same data.
    "
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_smp_zugferd=>run( ).

    "! The invoice as a PDF/A-3 with its XML inside
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

  PRIVATE SECTION.

    CLASS-METHODS document
      IMPORTING
        invoice       TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS letterhead
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        layout  TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        pdf     TYPE REF TO zabapdoc_cl_adoc_pdf
        bold    TYPE REF TO zabapdoc_if_adoc_pdf_font.

    CLASS-METHODS items
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        layout  TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        bold    TYPE REF TO zabapdoc_if_adoc_pdf_font.

    CLASS-METHODS totals
      IMPORTING
        invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice
        layout  TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        bold    TYPE REF TO zabapdoc_if_adoc_pdf_font.

    "! An amount as the page shows it: two decimals and the currency
    CLASS-METHODS amount
      IMPORTING
        val           TYPE zabapdoc_cl_adoc_einv=>ty_amount
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_zugferd IMPLEMENTATION.

  METHOD run.

    DATA(ls_invoice) = zabapdoc_cl_adoc_smp_einv=>invoice( ).
    DATA(lo_pdf) = document( ls_invoice ).

    " the XML of the same data; attach_invoice( ) makes the file PDF/A-3
    lo_pdf->attach_invoice(
      xml   = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                            syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                            profile = zabapdoc_cl_adoc_einv=>profiles-en16931 )
      level = `EN 16931` ).
    result = lo_pdf->render( ).

  ENDMETHOD.

  METHOD document.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title  = |Invoice { invoice-number }|
                      author = invoice-seller-name ).

    " PDF/A embeds every font: the one built into abap-pdf, no file
    DATA(lo_regular) = result->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).
    DATA(lo_bold) = result->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>bold( ) ).

    DATA(lo_layout) = NEW zabapdoc_cl_adoc_pdf_layout( result ).
    lo_layout->set_margins( left = 20 top = 20 right = 20 bottom = 20 ).
    lo_layout->set_font_styles( bold = lo_bold ).
    lo_layout->set_footer( |Invoice { invoice-number } - page \{page\} of \{pages\}| ).
    lo_layout->set_font( font = lo_regular
                         size = 9 ).

    letterhead( invoice = invoice
                layout  = lo_layout
                pdf     = result
                bold    = lo_bold ).
    items( invoice = invoice
           layout  = lo_layout
           bold    = lo_bold ).
    totals( invoice = invoice
            layout  = lo_layout
            bold    = lo_bold ).

    lo_layout->finish( ).

  ENDMETHOD.

  METHOD letterhead.

    DATA(ls_seller) = invoice-seller.
    DATA(ls_buyer) = invoice-buyer.

    " the logo with its text in the bold cut of the built-in font
    zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_smp_data=>logo( ) )->draw(
      pdf  = pdf
      page = layout->page( )
      x    = 20
      y    = 20
      h    = 12
      font = bold ).

    layout->set_y( 38 ).
    layout->text( |{ ls_seller-name }, { ls_seller-address-line1 }, | &&
                  |{ ls_seller-address-post_code } { ls_seller-address-city }, VAT id { ls_seller-vat_id }| ).
    layout->add_space( 3 ).
    layout->text( |{ ls_buyer-name }\n{ ls_buyer-address-line1 }\n| &&
                  |{ ls_buyer-address-post_code } { ls_buyer-address-city }| ).
    layout->add_space( 6 ).
    layout->rich_text( |<b>Invoice { invoice-number }</b>| ).
    layout->text( |Date { invoice-issue_date DATE = ISO } - your order { invoice-order_ref } - | &&
                  |your reference { invoice-buyer_reference } - delivered { invoice-delivery-date DATE = ISO }| ).
    layout->add_space( 4 ).

  ENDMETHOD.

  METHOD items.

    DATA lt_row TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.

    " the XML has the code of a unit (H87), the page the unit a person reads (pc)
    DATA(lt_item) = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT invoice-t_line INTO DATA(ls_line).
      DATA(lv_unit) = VALUE #( lt_item[ unit = ls_line-unit ]-unit_text DEFAULT ls_line-unit ).
      INSERT VALUE #( ( ls_line-id )
                      ( ls_line-name )
                      ( |{ zabapdoc_cl_adoc_smp_data=>number_text( CONV #( ls_line-quantity ) ) } { lv_unit }| )
                      ( amount( CONV #( ls_line-net_price ) ) )
                      ( |{ zabapdoc_cl_adoc_smp_data=>number_text( CONV #( ls_line-vat_rate ) ) } %| )
                      ( amount( ls_line-net_amount ) ) ) INTO TABLE lt_row.
    ENDLOOP.

    layout->table_text( columns     = VALUE #( ( title = `Pos.`        width = 12 align = `R` )
                                               ( title = `Description` )
                                               ( title = `Quantity`    width = 20 align = `R` )
                                               ( title = `Price`       width = 22 align = `R` )
                                               ( title = `VAT`         width = 12 align = `R` )
                                               ( title = `Net amount`  width = 26 align = `R` ) )
                        rows        = lt_row
                        header_font = bold
                        options     = VALUE #( border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows ) ).
    layout->add_space( 4 ).

  ENDMETHOD.

  METHOD totals.

    DATA lt_row TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.

    " the VAT breakdown, one row per category and rate
    LOOP AT invoice-t_vat INTO DATA(ls_vat).
      INSERT VALUE #( ( |VAT { zabapdoc_cl_adoc_smp_data=>number_text( CONV #( ls_vat-rate ) ) } % | &&
                        |on { amount( ls_vat-taxable_amount ) }| )
                      ( amount( ls_vat-tax_amount ) ) ) INTO TABLE lt_row.
    ENDLOOP.
    layout->ensure_space( 40 ).
    layout->table_text( columns     = VALUE #( ( title = `VAT breakdown` )
                                               ( title = `VAT` width = 30 align = `R` ) )
                        rows        = lt_row
                        header_font = bold
                        options     = VALUE #( border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows ) ).
    layout->add_space( 3 ).

    layout->text( val   = |Total without VAT { amount( invoice-totals-net_total ) }\n| &&
                          |VAT { amount( invoice-totals-vat_total ) }\n| &&
                          |Total with VAT { amount( invoice-totals-gross_total ) }|
                  align = `R` ).
    layout->rich_text( val   = |<b>Amount due { amount( invoice-totals-due ) }</b>|
                       align = `R` ).
    layout->add_space( 6 ).
    layout->text( |{ invoice-payment-terms }, by { invoice-due_date DATE = ISO }, to | &&
                  |{ invoice-payment-t_account[ 1 ]-name }, IBAN { invoice-payment-t_account[ 1 ]-id }, | &&
                  |with the invoice number as the reference.| ).

  ENDMETHOD.

  METHOD amount.

    result = |{ val DECIMALS = 2 } { zabapdoc_cl_adoc_smp_data=>currency }|.

  ENDMETHOD.

ENDCLASS.
