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
    TYPES ty_t_revenue TYPE STANDARD TABLE OF ty_s_revenue WITH DEFAULT KEY.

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

    DATA temp1 TYPE zabapdoc_cl_adoc_smp_chart=>ty_t_revenue.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-quarter = `Q1 2026`.
    temp2-acme = `1200.50`.
    temp2-example = `980.00`.
    INSERT temp2 INTO TABLE temp1.
    temp2-quarter = `Q2 2026`.
    temp2-acme = `1430.00`.
    temp2-example = `1105.25`.
    INSERT temp2 INTO TABLE temp1.
    temp2-quarter = `Q3 2026`.
    temp2-acme = `1310.75`.
    temp2-example = `1240.00`.
    INSERT temp2 INTO TABLE temp1.
    temp2-quarter = `Q4 2026`.
    temp2-acme = `1625.00`.
    temp2-example = `1390.50`.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD svg.

    " one series per value component of the table: grouped bars
    DATA temp3 TYPE zabapdoc_cl_adoc_chart=>ty_s_config.
    DATA temp1 TYPE zabapdoc_cl_adoc_chart=>ty_t_series.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp3.
    temp3-type = zabapdoc_cl_adoc_chart=>type-bar.
    temp3-category = `QUARTER`.
    CLEAR temp1.
    temp2-field = `ACME`.
    temp2-label = zabapdoc_cl_adoc_smp_data=>seller( )-name.
    INSERT temp2 INTO TABLE temp1.
    temp2-field = `EXAMPLE`.
    temp2-label = zabapdoc_cl_adoc_smp_data=>buyer( )-name.
    INSERT temp2 INTO TABLE temp1.
    temp3-t_series = temp1.
    temp3-title = title.
    temp3-y_title = `Thousand EUR`.
    CLEAR temp3-format.
    temp3-format-group = `,`.
    result = zabapdoc_cl_adoc_chart=>svg(
      data   = revenue( )
      config = temp3 ).

  ENDMETHOD.

  METHOD document.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA lv_top TYPE f.
    DATA lo_chart TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    DATA temp4 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp5 LIKE LINE OF temp4.
    DATA temp3 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp1 TYPE string_table.

    result = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    result->set_info( title = title ).

    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = result.
    lo_layout->set_margins( left = 20 top = 20 right = 20 bottom = 20 ).
    lo_layout->set_font( font = result->font( `Helvetica-Bold` )
                         size = 16 )->text( `Quarterly report` ).
    lo_layout->set_font( font = result->font( )
                         size = 10 )->text( |{ zabapdoc_cl_adoc_smp_data=>seller( )-name } and | &&
                                            |{ zabapdoc_cl_adoc_smp_data=>buyer( )-name }, revenue in thousand EUR| ).
    lo_layout->add_space( 4 ).

    " the chart 170 mm wide, as high as its width and height make it
    lv_top = lo_layout->y( ).
    lo_chart = zabapdoc_cl_adoc_pdf_svg=>create( svg( ) ).
    lo_chart->draw( pdf  = result
                    page = lo_layout->page( )
                    x    = 20
                    y    = lv_top
                    w    = 170 ).
    lo_layout->set_y( lv_top + 170 * lo_chart->height( ) / lo_chart->width( ) + 6 ).

    CLEAR temp4.
    CLEAR temp5.
    temp5-name = `QUARTER`.
    temp5-title = `Quarter`.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-name = `ACME`.
    temp5-title = zabapdoc_cl_adoc_smp_data=>seller( )-name.
    temp5-align = `R`.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-name = `EXAMPLE`.
    temp5-title = zabapdoc_cl_adoc_smp_data=>buyer( )-name.
    temp5-align = `R`.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp3.
    CLEAR temp1.
    INSERT `ACME` INTO TABLE temp1.
    INSERT `EXAMPLE` INTO TABLE temp1.
    temp3-t_sum = temp1.
    temp3-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    lo_layout->table( columns     = temp4
                      rows        = revenue( )
                      header_font = result->font( `Helvetica-Bold` )
                      options     = temp3 ).

  ENDMETHOD.

ENDCLASS.
