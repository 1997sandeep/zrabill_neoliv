CLASS zmm_po DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

        INTERFACES if_oo_adt_classrun .


    CLASS-METHODS read_data
      IMPORTING po TYPE vbeln_va.
    CLASS-DATA: lx_bcs_mail TYPE REF TO cx_bcs_mail,
                sy_dt       TYPE sy-datum.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZMM_PO IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.


  ENDMETHOD.


  METHOD read_data.

   data lv_po type vbeln_va.
   lv_po = po.

    IF lv_po IS NOT INITIAL.

      DATA:it_po_data TYPE STANDARD TABLE OF zpo_data1,
           wa_po_data TYPE zpo_data1.
      SELECT SINGLE PurchaseOrderType,purchasingprocessingstatus,ReleaseIsNotCompleted FROM i_purchaseorderapi01
      WHERE PurchaseOrder = @lv_po INTO ( @DATA(lv_type),@DATA(lv_status),@DATA(lv_status2) ) .
      SELECT MAX( version ) FROM zpo_data1 WHERE PurchaseOrder = @lv_po INTO @DATA(lv_ver) .
        lv_ver = lv_ver + 1.



     DATA : it_tbl TYPE TABLE OF zreason_tbl,
            wa_tbl TYPE zreason_tbl,
            dat TYPE string.

     SELECT SINGLE FROM I_PurchaseOrderAPI01
     FIELDS
     PurchaseOrder,
     yy1_reason_pdh,
     YY1_Version_Number_PDH
     WHERE PurchaseOrder = @lv_po
     INTO @DATA(povr).

     dat = sy-datum.

     wa_tbl-po = povr-PurchaseOrder.
     wa_tbl-version = povr-yy1_version_number_pdh.
     wa_tbl-reason = povr-yy1_reason_pdh.
     wa_tbl-date1 = |{ dat+6(2) }-{ dat+4(2) }-{ dat+0(4) } |.
     wa_tbl-cuky = ''.
     wa_tbl-amt = ''.


     MODIFY zreason_tbl FROM @wa_tbl.
     CLEAR wa_tbl.




*      IF lv_status = '05' AND ( lv_type = 'ZP03' OR lv_type = 'ZP04' ).
        SELECT a~PurchaseOrder,
           @lv_ver  AS version,
           purchaseorderitem,
           material,
            yy1_taxrate_pdi,
           purchaseorderitemtext,
           a~PurchasingDocumentDeletionCode,
           ProductPurchasePointsQtyUnit AS  qtyunit,
           purchaseorderquantityunit AS uom,
           baseunit,
           igst_rate,
           cgst_rate,
           sgst_rate,
           'INR' AS zcurr,
           br_ncm,
           NetPriceAmount,
           OrderQuantity
           FROM I_PurchaseOrderItemAPI01 as a LEFT OUTER join zfit_tax_perc as b on b~taxcode = a~taxcode
           LEFT OUTER JOIN I_PurchaseOrderAPI01 AS C ON A~PurchaseOrder = C~PurchaseOrder
           WHERE a~PurchaseOrder = @lv_po  INTO TABLE @DATA(it_po).  """and C~ReleaseIsNotCompleted <> 'X'
        IF sy-subrc IS INITIAL.


**********************************
          it_po_data = VALUE #(  FOR ls_data IN it_po
                              (   purchaseorder       = ls_data-PurchaseOrder
                                  purchaseorderitem = ls_data-PurchaseOrderItem
                                  material          = ls_data-Material
                                  version           = ls_data-version
                                  uom               = ls_data-uom
*                                  qtyunit           = ls_data-BaseUnit
                                  br_ncm            = ls_data-br_ncm
                                  tax_rate          = ls_data-YY1_TaxRate_PDI
                                  short_text        = ls_data-PurchaseOrderItemText
*                                  long_text          = wa_data-plainlongtext
                                  del               = ls_data-PurchasingDocumentDeletionCode
                                  netpriceamount   = ls_data-NetPriceAmount
                                  orderquantity     = ls_data-OrderQuantity
                                  igst_rate           = ls_data-igst_rate
                                  cgst_rate           = ls_data-cgst_rate
                                  sgst_rate           = ls_data-sgst_rate
                                  ind                  = 'X'
                                   )
           ).

*        DELETE FROM zpo_data1 WHERE purchaseorder IS NOT INITIAL.
          MODIFY  zpo_data1 FROM TABLE @it_po_data.
        ENDIF.
        CLEAR:lv_ver.
        FREE:it_po_data.
*   ELSEIF   lv_status = '05' AND ( lv_type = 'ZP05' OR lv_type = 'ZP06' ).
*
*        SELECT A~PurchaseOrder,
*           @lv_ver  AS version,
*           purchaseorderitem,
*           material,
**           PURGCONFIGURABLEITEMNUMBER,
*           b~TaxCode,
*           igst_rate,
*           cgst_rate,
*           sgst_rate,
**         yy1_taxrate_pdi,
*           purchaseorderitemtext,
*           A~PurchasingDocumentDeletionCode,
*           ProductPurchasePointsQtyUnit AS  qtyunit,
*           purchaseorderquantityunit AS uom,
*           baseunit,
*           'INR' AS zcurr,
*           br_ncm,
*           NetPriceAmount,
*           OrderQuantity
*           FROM I_PurchaseOrderItemAPI01 AS A LEFT OUTER join zfit_tax_perc as b on b~taxcode = A~taxcode  ""i_purchaseorderitemtp_2
*           LEFT OUTER JOIN I_PurchaseOrderAPI01 AS C ON A~PurchaseOrder = C~PurchaseOrder
*            WHERE A~PurchaseOrder = @lv_po AND C~ReleaseIsNotCompleted <> 'X' INTO TABLE @DATA(it_po_srv).
*        IF sy-subrc IS INITIAL.
*
*
*          it_po_data = VALUE #(  FOR ls_data_srv IN it_po_srv
*                              (   purchaseorder       = ls_data_srv-PurchaseOrder
*                                  purchaseorderitem = ls_data_srv-PurchaseOrderItem
*                                  material          = ls_data_srv-Material
*                                  version           = ls_data_srv-version
*                                  igst_rate           = ls_data_srv-igst_rate
*                                  cgst_rate           = ls_data_srv-cgst_rate
*                                  sgst_rate           = ls_data_srv-sgst_rate
*                                  uom               = ls_data_srv-uom
**                                  hirachy           = ls_data_srv-PURGCONFIGURABLEITEMNUMBER
*                                  br_ncm            = ls_data_srv-br_ncm
*                                  short_text        = ls_data_srv-PurchaseOrderItemText
**                                  long_text =       zmm_get_text=>get_text( EXPORTING
**                                                           lv_po = ls_data_srv-PurchaseOrder
**                                                           lv_item = ls_data_srv-PurchaseOrderItem
**                                                           lv_textid = 'F01' )
*
*                                  del               = ls_data_srv-PurchasingDocumentDeletionCode
*                                  netpriceamount   = ls_data_srv-NetPriceAmount
*                                  orderquantity     = ls_data_srv-OrderQuantity
*                                   )
*           ).

*        DELETE FROM zpo_data1 WHERE purchaseorder IS NOT INITIAL.
          MODIFY  zpo_data1 FROM TABLE @it_po_data.
        ENDIF.
        CLEAR:lv_ver.
        FREE:it_po_data.

*      ENDIF.
*    ENDIF.
  ENDMETHOD.
ENDCLASS.
