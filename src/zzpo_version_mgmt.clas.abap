CLASS zzpo_version_mgmt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  CLASS-METHODS:call_bg IMPORTING po TYPE vbeln_va.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZZPO_VERSION_MGMT IMPLEMENTATION.


 METHOD call_bg.
  DATA lv_po TYPE c LENGTH 10.
  lv_po = po.
 IF lv_po IS NOT INITIAL.
      DATA:it_po_data TYPE STANDARD TABLE OF zpo_data1,
           wa_po_data TYPE zpo_data1.
      SELECT SINGLE PurchaseOrderType,purchasingprocessingstatus,ReleaseIsNotCompleted FROM i_purchaseorderapi01
      WHERE PurchaseOrder = @lv_po INTO ( @DATA(lv_type),@DATA(lv_status),@DATA(lv_status2) ) .
      SELECT MAX( version ) FROM zpo_data1 WHERE PurchaseOrder = @lv_po INTO @DATA(lv_ver) .
        lv_ver = lv_ver + 1.

      IF lv_status = '05' AND ( lv_type = 'ZP03' OR lv_type = 'ZP04' ).
        SELECT PurchaseOrder,
           @lv_ver  AS version,
           purchaseorderitem,
           material,
            yy1_taxrate_pdi,
           purchaseorderitemtext,
           PurchasingDocumentDeletionCode,
           ProductPurchasePointsQtyUnit AS  qtyunit,
           purchaseorderquantityunit AS uom,
           baseunit,
           'INR' AS zcurr,
           br_ncm,
           NetPriceAmount,
           OrderQuantity
           FROM I_PurchaseOrderItemAPI01  WHERE PurchaseOrder = @lv_po INTO TABLE @DATA(it_po).
        IF sy-subrc IS INITIAL.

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
                                  long_text          =  zmm_get_text=>get_text( EXPORTING
                                                           lv_po = ls_data-PurchaseOrder
                                                           lv_item = ls_data-PurchaseOrderItem
                                                           lv_textid = 'F01' )
                                  del               = ls_data-PurchasingDocumentDeletionCode
                                  netpriceamount   = ls_data-NetPriceAmount
                                  orderquantity     = ls_data-OrderQuantity
                                   )
           ).

*        DELETE FROM zpo_data1 WHERE purchaseorder IS NOT INITIAL.
          MODIFY  zpo_data1 FROM TABLE @it_po_data.
        ENDIF.
        CLEAR:lv_ver.
        FREE:it_po_data.
   ELSEIF   lv_status = '05' AND ( lv_type = 'ZP05' OR lv_type = 'ZP06' ).

        SELECT PurchaseOrder,
           @lv_ver  AS version,
           purchaseorderitem,
           material,
           PURGCONFIGURABLEITEMNUMBER,
           b~TaxCode,
           igst_rate,
           cgst_rate,
           sgst_rate,
*         yy1_taxrate_pdi,
           purchaseorderitemtext,
           PurchasingDocumentDeletionCode,
           ProductPurchasePointsQtyUnit AS  qtyunit,
           purchaseorderquantityunit AS uom,
           baseunit,
           'INR' AS zcurr,
           br_ncm,
           NetPriceAmount,
           OrderQuantity
           FROM i_purchaseorderitemtp_2 LEFT OUTER join zfit_tax_perc as b on b~taxcode = i_purchaseorderitemtp_2~taxcode
            WHERE PurchaseOrder = @lv_po INTO TABLE @DATA(it_po_srv).
        IF sy-subrc IS INITIAL.

**********************************
          it_po_data = VALUE #(  FOR ls_data_srv IN it_po_srv
                              (   purchaseorder       = ls_data_srv-PurchaseOrder
                                  purchaseorderitem = ls_data_srv-PurchaseOrderItem
                                  material          = ls_data_srv-Material
                                  version           = ls_data_srv-version
                                  igst_rate           = ls_data_srv-igst_rate
                                  cgst_rate           = ls_data_srv-cgst_rate
                                  sgst_rate           = ls_data_srv-sgst_rate
                                  uom               = ls_data_srv-uom
                                  hirachy           = ls_data_srv-PURGCONFIGURABLEITEMNUMBER
                                  br_ncm            = ls_data_srv-br_ncm
                                  short_text        = ls_data_srv-PurchaseOrderItemText
                                  long_text =       zmm_get_text=>get_text( EXPORTING
                                                           lv_po = ls_data_srv-PurchaseOrder
                                                           lv_item = ls_data_srv-PurchaseOrderItem
                                                           lv_textid = 'F01' )

                                  del               = ls_data_srv-PurchasingDocumentDeletionCode
                                  netpriceamount   = ls_data_srv-NetPriceAmount
                                  orderquantity     = ls_data_srv-OrderQuantity
                                   )
           ).

*        DELETE FROM zpo_data1 WHERE purchaseorder IS NOT INITIAL.
          MODIFY  zpo_data1 FROM TABLE @it_po_data.
        ENDIF.
        CLEAR:lv_ver.
        FREE:it_po_data.

      ENDIF.
      ENDIF.

 ENDMETHOD.
ENDCLASS.
