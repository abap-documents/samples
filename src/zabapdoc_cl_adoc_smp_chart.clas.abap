CLASS zabapdoc_cl_adoc_smp_chart DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A report of one page with abap-chart and abap-pdf: the revenue per
    " quarter of two companies as a grouped bar chart and as the table of
    " numbers it is drawn from. svg( ) returns the chart alone; run( ) places
    " it on a page of a PDF, under a heading and above the table.
    "
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_smp_chart=>run( ).

    CONSTANTS title TYPE string VALUE `Revenue per quarter 2026`.

    "! The report as a PDF
    CLASS-METHODS run
      RETURNING
        VALUE(result) TYPE xstring.

    "! The chart as SVG
    CLASS-METHODS svg
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_revenue,
        quarter TYPE string,
        acme    TYPE p LENGTH 15 DECIMALS 2,
        example TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_revenue.
    TYPES ty_t_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH EMPTY KEY.

    "! The numbers, in thousand EUR - made up
    CLASS-METHODS revenue
      RETURNING
        VALUE(result) TYPE ty_t_revenue.

    CLASS-METHODS document
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf.

ENDCLASS.


CLASS zabapdoc_cl_adoc_smp_chart IMPLEMENTATION.

  METHOD run.

    result = document( )->render( ).

  ENDMETHOD.

  METHOD revenue.

    result = VALUE #( ( quarter = `Q1 2026` acme = `1200.50` example = `980.00` )
                      ( quarter = `Q2 2026` acme = `1430.00` example = `1105.25` )
                      ( quarter = `Q3 2026` acme = `1310.75` example = `1240.00` )
                      ( quarter = `Q4 2026` acme = `1625.00` example = `1390.50` ) ).

  ENDMETHOD.

  METHOD svg.

    " one series per value component of the table: grouped bars
    result = zabapdoc_cl_adoc_chart=>svg(
      data   = revenue( )
      config = VALUE #( type     = zabapdoc_cl_adoc_chart=>type-bar
                        category = `QUARTER`
                        t_series = VALUE #( ( field = `ACME`    label = zabapdoc_cl_adoc_smp_data=>seller( )-name )
                                            ( field = `EXAMPLE` label = zabapdoc_cl_adoc_smp_data=>buyer( )-name ) )
                        title    = title
                        y_title  = `Thousand EUR`
                        format   = VALUE #( group = `,` ) ) ).

  ENDMETHOD.

  METHOD document.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title = title ).

    DATA(lo_layout) = NEW zabapdoc_cl_adoc_pdf_layout( result ).
    lo_layout->set_margins( left = 20 top = 20 right = 20 bottom = 20 ).
    lo_layout->set_font( font = result->font( `Helvetica-Bold` )
                         size = 16 )->text( `Quarterly report` ).
    lo_layout->set_font( font = result->font( )
                         size = 10 )->text( |{ zabapdoc_cl_adoc_smp_data=>seller( )-name } and | &&
                                            |{ zabapdoc_cl_adoc_smp_data=>buyer( )-name }, revenue in thousand EUR| ).
    lo_layout->add_space( 4 ).

    " the chart is 640 x 400: 170 mm wide, as high as that makes it
    DATA(lv_top) = lo_layout->y( ).
    zabapdoc_cl_adoc_pdf_svg=>create( svg( ) )->draw( pdf  = result
                                                       page = lo_layout->page( )
                                                       x    = 20
                                                       y    = lv_top
                                                       w    = 170 ).
    lo_layout->set_y( lv_top + 170 * 400 / 640 + 6 ).

    lo_layout->table( columns     = VALUE #( ( name = `QUARTER` title = `Quarter` )
                                             ( name = `ACME`    title = zabapdoc_cl_adoc_smp_data=>seller( )-name align = `R` )
                                             ( name = `EXAMPLE` title = zabapdoc_cl_adoc_smp_data=>buyer( )-name align = `R` ) )
                      rows        = revenue( )
                      header_font = result->font( `Helvetica-Bold` )
                      options     = VALUE #( t_sum  = VALUE #( ( `ACME` ) ( `EXAMPLE` ) )
                                             border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows ) ).

  ENDMETHOD.

ENDCLASS.
