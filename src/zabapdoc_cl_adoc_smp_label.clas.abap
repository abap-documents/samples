CLASS zabapdoc_cl_adoc_smp_label DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A shipping label of 100 x 150 mm for a label printer of 8 dots per
    " millimetre, with abap-label: sender and recipient of smp_data, a QR
    " code with the tracking address, the SSCC as a GS1-128, and a frame and
    " lines that divide the label. run( ) returns the program for the
    " printer, preview( ) the same label as SVG for a browser.
    "
    "   DATA(lv_program) = zabapdoc_cl_adoc_smp_label=>run( ).

    "! The SSCC one digit short: the printer adds the check digit
    CONSTANTS sscc TYPE string VALUE `(00)34012345000000002`.
    CONSTANTS tracking TYPE string VALUE `https://track.example/80004711`.

    "! The program for the printer
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE string.

    "! The same label as SVG
    CLASS-METHODS preview
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    CLASS-METHODS label
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS addresses
      IMPORTING
        label TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS codes
      IMPORTING
        label TYPE REF TO zabapdoc_cl_adoc_label.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_label IMPLEMENTATION.

  METHOD run.

    result = label( )->render( ).

  ENDMETHOD.

  METHOD preview.

    result = label( )->preview( ).

  ENDMETHOD.

  METHOD label.

    " every position and size in millimetres: the class computes the dots
    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                              height     = 150
                                              resolution = zabapdoc_cl_adoc_label=>cs_resolution-dpmm8 ).

    result->box( x = 2 y = 2 width = 96 height = 146 thickness = '0.5' ).
    result->line( x1 = 2 y1 = 24 x2 = 98 y2 = 24 thickness = '0.5' ).
    result->line( x1 = 2 y1 = 62 x2 = 98 y2 = 62 thickness = '0.5' ).
    result->line( x1 = 2 y1 = 96 x2 = 98 y2 = 96 thickness = '0.5' ).

    addresses( result ).
    codes( result ).

  ENDMETHOD.

  METHOD addresses.

    DATA ls_seller TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    DATA ls_buyer TYPE zabapdoc_cl_adoc_smp_data=>ty_s_party.
    ls_seller = zabapdoc_cl_adoc_smp_data=>seller( ).
    ls_buyer = zabapdoc_cl_adoc_smp_data=>buyer( ).

    label->text( x = 5 y = 5  height = 2 text = `FROM` ).
    label->text( x = 5 y = 10 height = 3 text = ls_seller-name ).
    label->text( x = 5 y = 15 height = 3 text = |{ ls_seller-street }, { ls_seller-post_code } { ls_seller-city }| ).

    label->text( x = 5 y = 27 height = 2 text = `TO` ).
    label->text( x = 5 y = 32 height = 7 text = ls_buyer-name ).
    label->text( x = 5 y = 42 height = 5 text = ls_buyer-street ).
    label->text( x = 5 y = 50 height = 5 text = |{ ls_buyer-post_code } { ls_buyer-city }| ).

  ENDMETHOD.

  METHOD codes.

    " the tracking address as a QR code, the delivery beside it
    label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-qr
                    x      = 5
                    y      = 66
                    module = '0.75'
                    data   = tracking ).
    label->text( x = 40 y = 68 height = 3 text = |Order { zabapdoc_cl_adoc_smp_data=>order_number }| ).
    label->text( x = 40 y = 74 height = 3 text = |Delivery { zabapdoc_cl_adoc_smp_delivery=>number }| ).
    label->text( x = 40 y = 82 height = 6 text = `PARCEL 1/1` ).

    " the SSCC, its text with the check digit below the bars
    label->text( x = 5 y = 99 height = 2 text = `SSCC` ).
    label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                    x      = 11
                    y      = 104
                    height = 28
                    module = '0.5'
                    data   = sscc ).
    label->text( x = 26 y = 136 height = 4 text = zabapdoc_cl_adoc_label=>gs1_text( sscc ) ).

  ENDMETHOD.

ENDCLASS.
