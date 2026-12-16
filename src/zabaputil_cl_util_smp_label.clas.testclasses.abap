CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS program_as_expected FOR TESTING RAISING cx_static_check.
    METHODS preview_is_svg FOR TESTING RAISING cx_static_check.

    "! test/label.zpl - the program a person has looked at
    CLASS-METHODS expected
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD program_as_expected.

    cl_abap_unit_assert=>assert_equals( exp = expected( )
                                        act = zabaputil_cl_util_smp_label=>run( ) ).

  ENDMETHOD.

  METHOD preview_is_svg.

    cl_abap_unit_assert=>assert_char_cp( exp = `<svg *</svg>*`
                                         act = zabaputil_cl_util_smp_label=>preview( ) ).

  ENDMETHOD.

  METHOD expected.

    " BEGIN GENERATED - npm run expected writes this from test/label.zpl
    result = `^XA` && |\n|.
    result = result && `^CI28` && |\n|.
    result = result && `^PW800` && |\n|.
    result = result && `^LL1200` && |\n|.
    result = result && `^LH0,0` && |\n|.
    result = result && `^FO16,16^GB768,1168,4,B,0^FS` && |\n|.
    result = result && `^FO16,192^GB768,4,4,B,0^FS` && |\n|.
    result = result && `^FO16,496^GB768,4,4,B,0^FS` && |\n|.
    result = result && `^FO16,768^GB768,4,4,B,0^FS` && |\n|.
    result = result && `^FO40,40^A0N,16,16^FDFROM^FS` && |\n|.
    result = result && `^FO40,80^A0N,24,24^FDACME GmbH^FS` && |\n|.
    result = result && `^FO40,120^A0N,24,24^FDExample Street 1, 10115 Berlin^FS` && |\n|.
    result = result && `^FO40,216^A0N,16,16^FDTO^FS` && |\n|.
    result = result && `^FO40,256^A0N,56,56^FDExample AG^FS` && |\n|.
    result = result && `^FO40,336^A0N,40,40^FDSample Road 2^FS` && |\n|.
    result = result && `^FO40,400^A0N,40,40^FD20095 Hamburg^FS` && |\n|.
    result = result && `^FO40,528^BQN,2,6^FDMM,B0030https://track.example/80004711^FS` && |\n|.
    result = result && `^FO320,544^A0N,24,24^FDOrder 4500012345^FS` && |\n|.
    result = result && `^FO320,592^A0N,24,24^FDDelivery 80004711^FS` && |\n|.
    result = result && `^FO320,656^A0N,48,48^FDPARCEL 1/1^FS` && |\n|.
    result = result && `^FO40,792^A0N,16,16^FDSSCC^FS` && |\n|.
    result = result && `^FO88,832^BY4^BCN,224,N,N,N,N^FD>;>800340123450000000024^FS` && |\n|.
    result = result && `^FO208,1088^A0N,32,32^FD(00)340123450000000024^FS` && |\n|.
    result = result && `^XZ` && |\n|.
    " END GENERATED

  ENDMETHOD.

ENDCLASS.
