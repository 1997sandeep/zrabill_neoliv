CLASS ztable_update_rabill DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZTABLE_UPDATE_RABILL IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

UPDATE zmmt_scp_pa_h1 SET post_date = '20261208' WHERE ra_bill_no = '4900000419/3' .

  IF sy-subrc is iNITIAL.
commit work and wait.
endif.

  ENDMETHOD.
ENDCLASS.
