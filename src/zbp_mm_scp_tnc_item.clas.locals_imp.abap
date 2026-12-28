CLASS lhc_ZMM_SCP_TNC_ITEM DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zmm_scp_tnc_item RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zmm_scp_tnc_item.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zmm_scp_tnc_item.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zmm_scp_tnc_item.

    METHODS read FOR READ
      IMPORTING keys FOR READ zmm_scp_tnc_item RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zmm_scp_tnc_item.

ENDCLASS.

CLASS lhc_ZMM_SCP_TNC_ITEM IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.

    DATA : ls_tnc_i TYPE zmmt_scp_tnc_i.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_tnc>).
      ls_tnc_i-purchaseorder = <ls_tnc>-Purchaseorder.
      ls_tnc_i-purchaseorderitem = <ls_tnc>-Purchaseorderitem.
      ls_tnc_i-description = <ls_tnc>-Description.
      ls_tnc_i-taxcode = <ls_tnc>-Taxcode.
      ls_tnc_i-taxcodedescp = <ls_tnc>-Taxcodedescp.
      ls_tnc_i-taxvalue = <ls_tnc>-Taxvalue.
      ls_tnc_i-wo_value = <ls_tnc>-WoValue.
      ls_tnc_i-baserate = <ls_tnc>-Baserate.
      ls_tnc_i-paymilestone = <ls_tnc>-Paymilestone.


      MODIFY zmmt_scp_tnc_i FROM @ls_tnc_i.




    ENDLOOP.



  ENDMETHOD.

  METHOD update.

    DATA : ls_tnc_i TYPE zmmt_scp_tnc_i.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_tnc>).
      ls_tnc_i-purchaseorder = <ls_tnc>-Purchaseorder.
      ls_tnc_i-purchaseorderitem = <ls_tnc>-Purchaseorderitem.
      ls_tnc_i-description = <ls_tnc>-Description.
      ls_tnc_i-taxcode = <ls_tnc>-Taxcode.
      ls_tnc_i-taxcodedescp = <ls_tnc>-Taxcodedescp.
      ls_tnc_i-taxvalue = <ls_tnc>-Taxvalue.
      ls_tnc_i-wo_value = <ls_tnc>-WoValue.
      ls_tnc_i-baserate = <ls_tnc>-Baserate.
      ls_tnc_i-paymilestone = <ls_tnc>-Paymilestone.


      MODIFY zmmt_scp_tnc_i FROM @ls_tnc_i.




    ENDLOOP.


  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZMM_SCP_TNC_ITEM DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZMM_SCP_TNC_ITEM IMPLEMENTATION.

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
