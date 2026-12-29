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

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    ls_invoice = zabapdoc_cl_adoc_smp_einv=>invoice( ).
    lo_pdf = document( ls_invoice ).

    " the XML of the same data; attach_invoice( ) makes the file PDF/A-3
    lo_pdf->attach_invoice(
      xml   = zabapdoc_cl_adoc_einv=>write( invoice = ls_invoice
                                            syntax  = zabapdoc_cl_adoc_einv=>syntaxes-cii
                                            profile = zabapdoc_cl_adoc_einv=>profiles-en16931 )
      level = `EN 16931` ).
    result = lo_pdf->render( ).

  ENDMETHOD.

  METHOD document.
    DATA lo_regular TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lo_bold TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title  = |Invoice { invoice-number }|
                      author = invoice-seller-name ).

    " PDF/A embeds every font: the one built into abap-pdf, no file
    lo_regular = result->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).
    lo_bold = result->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>bold( ) ).

    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = result.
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

    DATA ls_seller LIKE invoice-seller.
    DATA ls_buyer LIKE invoice-buyer.
    ls_seller = invoice-seller.
    ls_buyer = invoice-buyer.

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
    DATA lt_item TYPE zabapdoc_cl_adoc_smp_data=>ty_t_item.
    DATA ls_line LIKE LINE OF invoice-t_line.
      DATA temp5 TYPE zabapdoc_cl_adoc_einv=>ty_s_line-unit.
      DATA temp6 TYPE zabapdoc_cl_adoc_smp_data=>ty_s_item.
      DATA lv_unit LIKE temp5.
      DATA temp7 TYPE string_table.
      DATA temp1 TYPE zabapdoc_cl_adoc_smp_data=>ty_quantity.
      DATA temp8 LIKE LINE OF temp7.
      DATA temp2 TYPE zabapdoc_cl_adoc_einv=>ty_amount.
      DATA temp3 TYPE zabapdoc_cl_adoc_smp_data=>ty_quantity.
      DATA temp11 LIKE LINE OF temp7.
    DATA temp9 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp4 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    lt_item = zabapdoc_cl_adoc_smp_data=>items( ).
    LOOP AT invoice-t_line INTO ls_line.
      CLEAR temp5.
      READ TABLE lt_item INTO temp6 WITH KEY unit = ls_line-unit.
      IF sy-subrc = 0.
        temp5 = temp6-unit_text.
      ELSE.
        temp5 = ls_line-unit.
      ENDIF.
      lv_unit = temp5.
      CLEAR temp7.
      INSERT ls_line-id INTO TABLE temp7.
      INSERT ls_line-name INTO TABLE temp7.
      temp1 = ls_line-quantity.
      temp8 = |{ zabapdoc_cl_adoc_smp_data=>number_text( temp1 ) } { lv_unit }|.
      INSERT temp8 INTO TABLE temp7.
      temp2 = ls_line-net_price.
      INSERT amount( temp2 ) INTO TABLE temp7.
      temp3 = ls_line-vat_rate.
      temp11 = |{ zabapdoc_cl_adoc_smp_data=>number_text( temp3 ) } %|.
      INSERT temp11 INTO TABLE temp7.
      INSERT amount( ls_line-net_amount ) INTO TABLE temp7.
      INSERT temp7 INTO TABLE lt_row.
    ENDLOOP.

    CLEAR temp9.
    CLEAR temp10.
    temp10-title = `Pos.`.
    temp10-width = 12.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-title = `Description`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-title = `Quantity`.
    temp10-width = 20.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-title = `Price`.
    temp10-width = 22.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-title = `VAT`.
    temp10-width = 12.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-title = `Net amount`.
    temp10-width = 26.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp4.
    temp4-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    layout->table_text( columns     = temp9
                        rows        = lt_row
                        header_font = bold
                        options     = temp4 ).
    layout->add_space( 4 ).

  ENDMETHOD.

  METHOD totals.

    DATA lt_row TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.

    " the VAT breakdown, one row per category and rate
    DATA ls_vat LIKE LINE OF invoice-t_vat.
      DATA temp11 TYPE string_table.
      DATA temp5 TYPE zabapdoc_cl_adoc_smp_data=>ty_quantity.
      DATA temp12 LIKE LINE OF temp11.
    DATA temp13 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp6 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    FIELD-SYMBOLS <temp15> LIKE LINE OF invoice-payment-t_account.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF invoice-payment-t_account.
    DATA temp8 LIKE sy-tabix.
    LOOP AT invoice-t_vat INTO ls_vat.
      CLEAR temp11.
      temp5 = ls_vat-rate.
      temp12 = |VAT { zabapdoc_cl_adoc_smp_data=>number_text( temp5 ) } % | &&
|on { amount( ls_vat-taxable_amount ) }|.
      INSERT temp12 INTO TABLE temp11.
      INSERT amount( ls_vat-tax_amount ) INTO TABLE temp11.
      INSERT temp11 INTO TABLE lt_row.
    ENDLOOP.
    layout->ensure_space( 40 ).
    CLEAR temp13.
    CLEAR temp14.
    temp14-title = `VAT breakdown`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-title = `VAT`.
    temp14-width = 30.
    temp14-align = `R`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp6.
    temp6-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    layout->table_text( columns     = temp13
                        rows        = lt_row
                        header_font = bold
                        options     = temp6 ).
    layout->add_space( 3 ).

    layout->text( val   = |Total without VAT { amount( invoice-totals-net_total ) }\n| &&
                          |VAT { amount( invoice-totals-vat_total ) }\n| &&
                          |Total with VAT { amount( invoice-totals-gross_total ) }|
                  align = `R` ).
    layout->rich_text( val   = |<b>Amount due { amount( invoice-totals-due ) }</b>|
                       align = `R` ).
    layout->add_space( 6 ).
    temp16 = sy-tabix.
    READ TABLE invoice-payment-t_account INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp8 = sy-tabix.
    READ TABLE invoice-payment-t_account INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    layout->text( |{ invoice-payment-terms }, by { invoice-due_date DATE = ISO }, to | &&
                  |{ <temp15>-name }, IBAN { <temp7>-id }, | &&
                  |with the invoice number as the reference.| ).

  ENDMETHOD.

  METHOD amount.

    result = |{ val DECIMALS = 2 } { zabapdoc_cl_adoc_smp_data=>currency }|.

  ENDMETHOD.

ENDCLASS.
