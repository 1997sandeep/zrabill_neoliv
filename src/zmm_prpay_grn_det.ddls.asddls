@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report GRN Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_GRN_DET
  as select distinct from    I_PurchaseOrderHistoryAPI01 as a
    left outer join I_MaterialDocumentItem_2    as b on  a.Material                      = b.Material
                                                     and a.PurchasingHistoryDocument     = b.MaterialDocument
                                                     and a.GoodsMovementType             = '101'
                                                     and a.PurchasingHistoryDocumentItem = b.MaterialDocumentItem
    left outer join ZMMT_SCP_RA_BILL_CDS1       as c on  a.PurchaseOrder     = c.Ebeln
                                                     and a.PurchaseOrderItem = c.Ebelp
                                                
//       left outer join ztest4      as c on  a.PurchaseOrder     = c.Ebeln
//                                                 and a.PurchaseOrderItem = c.Ebelp

//    left outer join I_ServiceEntrySheetAPI01    as d on c.RaBillNo = d.ServiceEntrySheetName
    left outer join I_ServiceEntrySheetAPI01    as d on a.PurchaseOrder = d.PurchaseOrder
                                                     and a.ReferenceDocument = d.ServiceEntrySheet
                                                                                                  
                                                     
{
  key a.PurchaseOrder,
  key a.PurchaseOrderItem,
      a.PurchasingHistoryDocument,
      a.GoodsMovementType,
      a.PostingDate,
      a.PurchaseOrderQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      a.QuantityInBaseUnit,
      a.ReferenceDocument as ServiceEntrySheet,
      b.CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      b.TotalGoodsMvtAmtInCCCrcy,
//      c.RaBillNo
      d.ServiceEntrySheetName as RaBillNo
//      d.ServiceEntrySheetName,
//      d.ServiceEntrySheet

}
where
      a.PurchasingHistoryCategory = 'E'
  and a.GoodsMovementType         = '101'
