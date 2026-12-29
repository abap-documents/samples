CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS cii_without_finding FOR TESTING RAISING cx_static_check.
    METHODS ubl_without_finding FOR TESTING RAISING cx_static_check.
    METHODS two_vat_rates FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD cii_without_finding.

    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_smp_einv=>run( ) ).

    cl_abap_unit_assert=>assert_initial( lt_finding ).

  ENDMETHOD.

  METHOD ubl_without_finding.

    DATA lt_finding TYPE zabapdoc_cl_adoc_einv=>ty_t_finding.
    lt_finding = zabapdoc_cl_adoc_einv=>validate( zabapdoc_cl_adoc_smp_einv=>ubl( ) ).

    cl_abap_unit_assert=>assert_initial( lt_finding ).

  ENDMETHOD.

  METHOD two_vat_rates.

    DATA ls_invoice TYPE zabapdoc_cl_adoc_einv=>ty_s_invoice.
    ls_invoice = zabapdoc_cl_adoc_smp_einv=>invoice( ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_invoice-t_vat ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_invoice-totals-net_total + ls_invoice-totals-vat_total
                                        act = ls_invoice-totals-due ).

  ENDMETHOD.

ENDCLASS.
