CLASS lhc_ZPO_APROVAL_CDS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zpo_aproval_cds RESULT result.


    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zpo_aproval_cds.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zpo_aproval_cds.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zpo_aproval_cds.

    METHODS read FOR READ
      IMPORTING keys FOR READ zpo_aproval_cds RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zpo_aproval_cds.

ENDCLASS.

CLASS lhc_ZPO_APROVAL_CDS IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD create.
 DATA : wa TYPE   ztbl_po_appr_up,
         lt TYPE STANDARD TABLE OF ztbl_po_appr_up.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_data>).
         wa-Companycode = <ls_data>-Companycode.
         wa-Level1 = <ls_data>-Level1.
         wa-Plant = <ls_data>-Plant.
         wa-Grp = <ls_data>-Grp.
         wa-Type = <ls_data>-Type.
         wa-Userid = <ls_data>-Userid.
         wa-Email = <ls_data>-Email.
         wa-local_created_at = <ls_data>-LocalCreatedAt.
         wa-local_created_by = <ls_data>-LocalCreatedBy.
         wa-local_last_changed_at = <ls_data>-LocalLastChangedAt.
         wa-local_last_changed_by = <ls_data>-LocalLastChangedBy.
      MODIFY ztbl_po_appr_up FROM  @wa.
     cLEAr : wa.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
   DATA : wa TYPE   ztbl_po_appr_up,
         lt TYPE STANDARD TABLE OF ztbl_po_appr_up.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_data>).
         wa-Companycode = <ls_data>-Companycode.
         wa-Level1 = <ls_data>-Level1.
         wa-Plant = <ls_data>-Plant.
         wa-Grp = <ls_data>-Grp.
         wa-Type = <ls_data>-Type.
         wa-Userid = <ls_data>-Userid.
         wa-Email = <ls_data>-Email.
         wa-local_created_at = <ls_data>-LocalCreatedAt.
         wa-local_created_by = <ls_data>-LocalCreatedBy.
         wa-local_last_changed_at = <ls_data>-LocalLastChangedAt.
         wa-local_last_changed_by = <ls_data>-LocalLastChangedBy.
      update ztbl_po_appr_up FROM  @wa.
     cLEAr : wa.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.

   DATA : wa TYPE   ztbl_po_appr_up,
         lt TYPE STANDARD TABLE OF ztbl_po_appr_up.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_data>).
         wa-Companycode = <ls_data>-Companycode.
         wa-Level1 = <ls_data>-Level1.
         wa-Plant = <ls_data>-Plant.
         wa-type = <ls_data>-Type.
      delete ztbl_po_appr_up FROM  @wa.
     cLEAr : wa.
    ENDLOOP.



  ENDMETHOD.

  METHOD read.
  if 1 = 1.
  endif.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZPO_APROVAL_CDS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZPO_APROVAL_CDS IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
