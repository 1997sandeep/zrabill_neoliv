CLASS lhc_zmmbudqtycds DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zmmbudqtycds RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zmmbudqtycds.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zmmbudqtycds.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zmmbudqtycds.

    METHODS read FOR READ
      IMPORTING keys FOR READ zmmbudqtycds RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zmmbudqtycds.

ENDCLASS.

CLASS lhc_zmmbudqtycds IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    DATA : lt_zmm_bud_qty TYPE STANDARD TABLE OF zmm_bud_qty,
           ls_zmm_bud_qty TYPE zmm_bud_qty.
    DATA : lv_zmatcode TYPE c_purchaseorderitemdex-material.
     DATA lv_orderquantity TYPE I_PURCHASEORDERITEMAPI01-ORDERQUANTITY.
    LOOP  AT entities ASSIGNING FIELD-SYMBOL(<ls_zmmbudqty>).

      SELECT SINGLE product,
                    productoldid ,
                    productgroup ,
                    baseunit,
                    productexternalid  FROM i_product WHERE ProductGroup EQ @<ls_zmmbudqty>-Zmatgrp
                                         INTO @DATA(lv_product).
      IF sy-subrc EQ 0.
        SELECT SINGLE product , productdescription FROM i_productdescription
                                    WHERE product EQ  @lv_product-product
                                    INTO @DATA(lv_descr).
        SELECT SINGLE productgroupname FROM  i_cnsldtnproductgroupt
                                      WHERE productgroup EQ @lv_product-productgroup
                                      INTO @DATA(lv_mat_grp_desc).
          ls_zmm_bud_qty-sr_no       =  0.
          ls_zmm_bud_qty-zplant      =  <ls_zmmbudqty>-zplant.
          ls_zmm_bud_qty-zproject    =  <ls_zmmbudqty>-zproject.
          SELECT SINGLE WBSELEMENTINTERNALID FROM I_ENTERPRISEPROJECTELEMENT WHERE PROJECTELEMENT EQ @ls_zmm_bud_qty-zwbs
                             INTO @DATA(LV_WBS_IN).
           IF SY-SUBRC EQ 0.
            ls_zmm_bud_qty-zwbs1        = LV_WBS_IN.

           ENDIF.

          ls_zmm_bud_qty-zmatgrp     =  lv_product-productgroup .
          ls_zmm_bud_qty-zmatgrpdesc = lv_mat_grp_desc .
          ls_zmm_bud_qty-zuom        = lv_product-baseunit.
          ls_zmm_bud_qty-zdesqty     = <ls_zmmbudqty>-zdesqty.
          ls_zmm_bud_qty-remark = <ls_zmmbudqty>-remark.


SELECT b~PURCHASEORDER,
              b~PURCHASEORDERITEM,
              b~ORDERQUANTITY,
              b~material ,c~SizeOrDimensionText from I_PURORDACCOUNTASSIGNMENTAPI01 as a
                              inner join I_PURCHASEORDERITEMAPI01 as b on a~PURCHASEORDER eq b~PURCHASEORDER and a~PURCHASEORDERITEM eq b~PURCHASEORDERITEM and
                                                                          b~MaterialGroup EQ @ls_zmm_bud_qty-zmatgrp AND b~PLANT EQ @ls_zmm_bud_qty-zplant AND
                                                                          b~PURCHASINGDOCUMENTDELETIONCODE NE 'L' AND  b~ACCOUNTASSIGNMENTCATEGORY EQ 'Q' AND
                                                                          b~PURCHASEORDERCATEGORY EQ 'F'
                               LEFT join i_product as c on b~Material = c~Product
                                   into table @data(IT_ORDERQTY).


LOOP AT IT_ORDERQTY INTO DATA(WA_ORDERQTY) .
lv_orderquantity =  lv_orderquantity + ( WA_ORDERQTY-ORDERQUANTITY * wa_orderqty-SizeOrDimensionText ).
ENDLOOP.

          ls_zmm_bud_qty-zpurqty    = lv_orderquantity.
          ls_zmm_bud_qty-zbalqty     = ls_zmm_bud_qty-zdesqty  - ls_zmm_bud_qty-zpurqty."<ls_zmmbudqty>-zbalqty .
          ls_zmm_bud_qty-zerror_ind     = ''.
       ELSE.
       MOVE-CORRESPONDING <ls_zmmbudqty> TO ls_zmm_bud_qty.
       ls_zmm_bud_qty-zerror_ind     = 'E'.

        ENDIF.
      APPEND ls_zmm_bud_qty TO lt_zmm_bud_qty.
      CLEAR : ls_zmm_bud_qty , lv_orderquantity , lv_product , lv_descr .
    ENDLOOP.
    MODIFY zmm_bud_qty FROM TABLE @lt_zmm_bud_qty.
  ENDMETHOD.
******************************************update
******************************************update
******************************************update
******************************************update
  METHOD update.
    DATA : lt_zmm_bud_qty TYPE STANDARD TABLE OF zmm_bud_qty,
           ls_zmm_bud_qty TYPE zmm_bud_qty.

       DATA lv_orderquantity TYPE I_PURCHASEORDERITEMAPI01-ORDERQUANTITY.
    DATA : lv_zmatcode TYPE c_purchaseorderitemdex-material.
    LOOP  AT entities ASSIGNING FIELD-SYMBOL(<ls_zmmbudqty>).
      IF <ls_zmmbudqty>-zerror_ind EQ ''.

        ls_zmm_bud_qty-sr_no       =  <ls_zmmbudqty>-srno.
        ls_zmm_bud_qty-zplant      =  <ls_zmmbudqty>-zplant.
        ls_zmm_bud_qty-zproject    =  <ls_zmmbudqty>-zproject.
          SELECT SINGLE WBSELEMENTINTERNALID FROM I_ENTERPRISEPROJECTELEMENT WHERE PROJECTELEMENT EQ @ls_zmm_bud_qty-zwbs
                             INTO @DATA(LV_WBS_IN).
           IF SY-SUBRC EQ 0.
            ls_zmm_bud_qty-zwbs1        = LV_WBS_IN.
           ENDIF.
        ls_zmm_bud_qty-zmatgrp     =  <ls_zmmbudqty>-zmatgrp.
        ls_zmm_bud_qty-zmatgrpdesc = <ls_zmmbudqty>-zmatgrpdesc.
        ls_zmm_bud_qty-zuom        = <ls_zmmbudqty>-zuom .
        ls_zmm_bud_qty-zdesqty     = <ls_zmmbudqty>-zdesqty.
*       SELECT b~PURCHASEORDER,
*              b~PURCHASEORDERITEM,
*              b~ORDERQUANTITY from I_PURORDACCOUNTASSIGNMENTAPI01 as a
*                              inner join I_PURCHASEORDERITEMAPI01 as b
*                              on a~PURCHASEORDER eq b~PURCHASEORDER and
*                                 a~PURCHASEORDERITEM eq b~PURCHASEORDERITEM and
**                                 b~MATERIAL EQ @ls_zmm_bud_qty-zmatcode1 AND
*                                 b~MaterialGroup EQ @ls_zmm_bud_qty-zmatgrp AND
*                                   b~PLANT EQ @ls_zmm_bud_qty-zplant AND
*                                   b~PURCHASINGDOCUMENTDELETIONCODE NE 'L' AND
*                                   b~ACCOUNTASSIGNMENTCATEGORY EQ 'Q' AND
*                                   b~PURCHASEORDERCATEGORY EQ 'F'
*                                   into table @data(IT_ORDERQTY).
*LOOP AT IT_ORDERQTY INTO DATA(WA_ORDERQTY) .
*lv_orderquantity =  lv_orderquantity + WA_ORDERQTY-ORDERQUANTITY.
*ENDLOOP.
*       ENDIF.


SELECT b~PURCHASEORDER,
              b~PURCHASEORDERITEM,
              b~ORDERQUANTITY,
              b~material ,c~SizeOrDimensionText from I_PURORDACCOUNTASSIGNMENTAPI01 as a
                              inner join I_PURCHASEORDERITEMAPI01 as b on a~PURCHASEORDER eq b~PURCHASEORDER and a~PURCHASEORDERITEM eq b~PURCHASEORDERITEM and
                                                                          b~MaterialGroup EQ @ls_zmm_bud_qty-zmatgrp AND b~PLANT EQ @ls_zmm_bud_qty-zplant AND
                                                                          b~PURCHASINGDOCUMENTDELETIONCODE NE 'L' AND  b~ACCOUNTASSIGNMENTCATEGORY EQ 'Q' AND
                                                                          b~PURCHASEORDERCATEGORY EQ 'F'
                               LEFT join i_product as c on b~Material = c~Product
                                   into table @data(IT_ORDERQTY).


LOOP AT IT_ORDERQTY INTO DATA(WA_ORDERQTY) .
lv_orderquantity =  lv_orderquantity + ( WA_ORDERQTY-ORDERQUANTITY * wa_orderqty-SizeOrDimensionText ).
ENDLOOP.


          ls_zmm_bud_qty-zpurqty    = lv_orderquantity.
        ls_zmm_bud_qty-zbalqty     = <ls_zmmbudqty>-zbalqty .
        ls_zmm_bud_qty-zerror_ind  = <ls_zmmbudqty>-zerror_ind.
        ls_zmm_bud_qty-remark = <ls_zmmbudqty>-remark.
      ENDIF.
      IF <ls_zmmbudqty>-zerror_ind EQ 'E'.
        SELECT SINGLE product,
                       productoldid ,
                       productgroup ,
                       baseunit,
                       productexternalid  FROM i_product WHERE ProductGroup EQ @<ls_zmmbudqty>-Zmatgrp
                                            INTO @DATA(lv_product).
        IF sy-subrc EQ 0.
          SELECT SINGLE product , productdescription FROM i_productdescription
                                      WHERE product EQ  @lv_product-product
                                      INTO @DATA(lv_descr).
          SELECT SINGLE productgroupname FROM  i_cnsldtnproductgroupt
                                        WHERE productgroup EQ @lv_product-productgroup
                                        INTO @DATA(lv_mat_grp_desc).
          DELETE FROM zmm_bud_qty WHERE
                                        zplant   =  @<ls_zmmbudqty>-zplant AND
                                        zproject =  @<ls_zmmbudqty>-zproject .

          ls_zmm_bud_qty-sr_no       = <ls_zmmbudqty>-srno.
          ls_zmm_bud_qty-zplant      = <ls_zmmbudqty>-zplant.
          ls_zmm_bud_qty-zproject    = <ls_zmmbudqty>-zproject.
          SELECT SINGLE WBSELEMENTINTERNALID FROM I_ENTERPRISEPROJECTELEMENT WHERE PROJECTELEMENT EQ @ls_zmm_bud_qty-zwbs
                             INTO @LV_WBS_IN.
           IF SY-SUBRC EQ 0.
            ls_zmm_bud_qty-zwbs1        = LV_WBS_IN.
           ENDIF.
          ls_zmm_bud_qty-zmatgrp     = lv_product-productgroup .
          ls_zmm_bud_qty-zmatgrpdesc = lv_mat_grp_desc .
          ls_zmm_bud_qty-zuom        = lv_product-baseunit.
          ls_zmm_bud_qty-zdesqty     = <ls_zmmbudqty>-zdesqty.
          ls_zmm_bud_qty-remark = <ls_zmmbudqty>-remark.

       SELECT b~PURCHASEORDER,
              b~PURCHASEORDERITEM,
              b~ORDERQUANTITY from I_PURORDACCOUNTASSIGNMENTAPI01 as a
                              inner join I_PURCHASEORDERITEMAPI01 as b
                              on a~PURCHASEORDER eq b~PURCHASEORDER and
                                 a~PURCHASEORDERITEM eq b~PURCHASEORDERITEM and
                                   b~PLANT EQ @ls_zmm_bud_qty-zplant AND
                                   b~PURCHASINGDOCUMENTDELETIONCODE NE 'L' AND
                                   b~ACCOUNTASSIGNMENTCATEGORY EQ 'Q' AND
                                   b~PURCHASEORDERCATEGORY EQ 'F'
                                   into table @IT_ORDERQTY.
LOOP AT IT_ORDERQTY INTO WA_ORDERQTY .
lv_orderquantity =  lv_orderquantity + WA_ORDERQTY-ORDERQUANTITY.
ENDLOOP.

          ls_zmm_bud_qty-zpurqty    = lv_orderquantity.
          ls_zmm_bud_qty-zbalqty     = ls_zmm_bud_qty-zdesqty - ls_zmm_bud_qty-zpurqty.
          ls_zmm_bud_qty-zerror_ind     = ''.

        ELSE.
        ENDIF.
      ENDIF.
      APPEND ls_zmm_bud_qty TO lt_zmm_bud_qty.
      CLEAR : ls_zmm_bud_qty , lv_orderquantity , lv_product , lv_descr .
    ENDLOOP.

    MODIFY zmm_bud_qty FROM TABLE @lt_zmm_bud_qty.
  ENDMETHOD.

  METHOD delete.
         DATA : IT_FINAL TYPE STANDARD TABLE OF zmm_bud_qty,
         WA_FINAL TYPE zmm_bud_qty.
 LOOP AT keys ASSIGNING FIELD-SYMBOL(<LS_KEY>).

  DELETE FROM zmm_bud_qty WHERE
                           Zplant EQ @<LS_KEY>-Zplant
                            AND zerror_ind eq 'E' .
 ENDLOOP.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zmm_bud_qty_cds DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zmm_bud_qty_cds IMPLEMENTATION.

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
