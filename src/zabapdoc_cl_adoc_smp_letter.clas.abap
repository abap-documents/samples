CLASS zabapdoc_cl_adoc_smp_letter DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A letter of two pages with abap-pdf: the address field, the date, the
    " subject, text that wraps and runs on to the next page, the logo in the
    " header and "Page x of y" in the footer.
    "
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_smp_letter=>run( ).

    CONSTANTS subject TYPE string VALUE `Your order 4500012345: delivery in two parts`.

    "! The letter as a PDF
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

  PRIVATE SECTION.

    CLASS-METHODS document
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS address_field
      IMPORTING
        layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        pdf    TYPE REF TO zabapdoc_cl_adoc_pdf.

    CLASS-METHODS paragraphs
      RETURNING
        VALUE(result) TYPE string_table.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_letter IMPLEMENTATION.

  METHOD run.

    result = document( )->render( ).

  ENDMETHOD.

  METHOD document.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA temp1 TYPE string_table.
    DATA lv_paragraph LIKE LINE OF temp1.
    DATA lo_logo TYPE REF TO zabapdoc_cl_adoc_pdf_svg.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title  = subject
                      author = zabapdoc_cl_adoc_smp_data=>seller( )-name ).

    " the top margin leaves room for the logo, the bottom one for the footer
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = result.
    lo_layout->set_margins( left = 25 top = 30 right = 20 bottom = 25 ).
    lo_layout->set_header( val   = zabapdoc_cl_adoc_smp_data=>seller( )-email
                           align = `R` ).
    lo_layout->set_footer( `Page {page} of {pages}` ).

    address_field( layout = lo_layout
                   pdf    = result ).

    lo_layout->set_font( font = result->font( `Helvetica-Bold` )
                         size = 12 )->text( subject )->add_space( 4 ).
    lo_layout->set_font( font = result->font( )
                         size = 11 )->set_paragraph_spacing( after = 3 ).
    temp1 = paragraphs( ).
    LOOP AT temp1 INTO lv_paragraph.
      lo_layout->text( val   = lv_paragraph
                       align = `J` ).
    ENDLOOP.
    lo_layout->add_space( 8 )->text( |Kind regards\n\n{ zabapdoc_cl_adoc_smp_data=>seller( )-name }| ).

    " header and footer once the number of pages is known, the logo on every page
    lo_layout->finish( ).
    lo_logo = zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_smp_data=>logo( ) ).
    DO result->page_count( ) TIMES.
      lo_logo->draw( pdf  = result
                     page = result->page( sy-index )
                     x    = 25
                     y    = 10
                     h    = 12 ).
    ENDDO.

  ENDMETHOD.

  METHOD address_field.

    DATA ls_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA ls_buyer TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    ls_seller = zabapdoc_cl_adoc_smp_data=>seller( ).
    ls_buyer = zabapdoc_cl_adoc_smp_data=>buyer( ).

    " the return address in small type above the recipient, as a window envelope shows it
    layout->set_y( 45 ).
    layout->set_font( font = pdf->font( )
                      size = 7 )->text( |{ ls_seller-name }, { ls_seller-street }, | &&
                                        |{ ls_seller-post_code } { ls_seller-city }| ).
    layout->add_space( 2 ).
    layout->set_font( font = pdf->font( )
                      size = 11 )->text( |{ ls_buyer-name }\nPurchasing department\n{ ls_buyer-street }\n| &&
                                         |{ ls_buyer-post_code } { ls_buyer-city }| ).

    layout->set_y( 100 ).
    layout->text( val   = |{ ls_seller-city }, { zabapdoc_cl_adoc_smp_data=>date DATE = ISO }|
                  align = `R` ).
    layout->add_space( 6 ).

  ENDMETHOD.

  METHOD paragraphs.

    DATA temp2 TYPE string_table.
    DATA temp1 LIKE LINE OF temp2.
    DATA temp3 LIKE LINE OF temp2.
    DATA temp4 LIKE LINE OF temp2.
    DATA temp5 LIKE LINE OF temp2.
    DATA temp6 LIKE LINE OF temp2.
    DATA temp7 LIKE LINE OF temp2.
    DATA temp8 LIKE LINE OF temp2.
    DATA temp9 LIKE LINE OF temp2.
    CLEAR temp2.
    INSERT `Dear Sir or Madam,` INTO TABLE temp2.
    temp1 = `Thank you for your order 4500012345 of fasteners, cable and accessories. We are glad to confirm it ` &&
`in full. As the bolts in the sizes M10 and M12 are being plated this week, we deliver the order in ` &&
`two parts: everything in stock leaves our warehouse on Monday, the rest follows nine days later. ` &&
`The second part is sent at our cost.`.
    INSERT temp1 INTO TABLE temp2.
    temp3 = `The first delivery is packed on two wooden pallets. Each pallet carries a label with its serial ` &&
`shipping container code, so that your goods receipt can scan it and book the whole pallet at once. ` &&
`The delivery note lists every item with its quantity and our article number; the items of the ` &&
`second part are marked as open.`.
    INSERT temp3 INTO TABLE temp2.
    temp4 = `Please check the goods on arrival. A damage of the packing that can be seen from the outside should ` &&
`be noted on the receipt of the carrier before you sign it - that is the only way the carrier ` &&
`accepts a claim. A shortage or a damage that is found when unpacking can be reported to us within ` &&
`eight days; a photograph of the label and of the damage helps us to settle it quickly.`.
    INSERT temp4 INTO TABLE temp2.
    temp5 = `The invoice follows the second delivery as an electronic invoice. It is sent as an XML file to the ` &&
`address you named for invoices, together with a PDF that can be read by a person. Both carry the ` &&
`same amounts; the XML file is the invoice that counts for your accounting.`.
    INSERT temp5 INTO TABLE temp2.
    temp6 = `Payment is due within 30 days of the invoice, net. If you pay within ten days, you may deduct two ` &&
`per cent of the amount of goods. Our bank details are on every invoice; please give the invoice ` &&
`number as the reference of the transfer so that we can match your payment without asking.`.
    INSERT temp6 INTO TABLE temp2.
    temp7 = `The assembly manual is printed and comes with the first delivery. It describes the torque for every ` &&
`size of bolt and the order in which a flange is tightened. A copy as a file is available on request ` &&
`- please write to the address in the header of this letter.`.
    INSERT temp7 INTO TABLE temp2.
    temp8 = `Should the date of the second delivery not suit your schedule, please let us know by Friday. We can ` &&
`hold the goods for up to four weeks or deliver them to another site of yours; a change after the ` &&
`goods have left our warehouse is no longer possible.`.
    INSERT temp8 INTO TABLE temp2.
    temp9 = `We look forward to working with you on this order and on the next ones. If you have any question ` &&
`about the delivery, the invoice or the products, our customer service is there for you on working ` &&
`days from eight to five.`.
    INSERT temp9 INTO TABLE temp2.
    result = temp2.

  ENDMETHOD.

ENDCLASS.
