CLASS zcl_maintain_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

  data : it type TABLE  of ztbl_main_data,
         wa type ztbl_main_data.
  INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MAINTAIN_DATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

  wa-template_name = 'Rejection of Payment Approval'.
   INSERT  ztbl_main_data  FROM @wa .
  clear : wa.

  wa-template_name = 'Intimation – 90% Payment Completed for PO/WO'.
   INSERT  ztbl_main_data  FROM @wa .
  clear : wa.

  wa-template_name = 'SES MIRO timeline update'.
    INSERT  ztbl_main_data  FROM @wa .
  clear : wa.

  wa-template_name = 'Intimation – Pending Payment Approvals'.
    INSERT  ztbl_main_data  FROM @wa .
  clear : wa.

  wa-template_name = 'Open SES Pending for Action'.
    INSERT  ztbl_main_data  FROM @wa .
  clear : wa.

  wa-template_name = 'Approval for Purchase Order'.
    INSERT  ztbl_main_data  FROM @wa .
  clear : wa.



  ENDMETHOD.
ENDCLASS.
