@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report item details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_ITEM
  as select from    I_PurchaseOrderItemAPI01       as a
    left outer join I_PurOrdAccountAssignmentAPI01 as b on  a.PurchaseOrder     = b.PurchaseOrder
                                                        and a.PurchaseOrderItem = b.PurchaseOrderItem
    left outer join I_EnterpriseProjectElement     as c on b.WBSElementInternalID_2 = c.WBSElementInternalID and b.WBSElementInternalID_2 <> '00000000'
    left outer join I_TaxCodeText                  as d on a.TaxCode = d.TaxCodeName
    left outer join I_PurOrdScheduleLineAPI01      as e on  a.PurchaseOrder     = e.PurchaseOrder
                                                        and a.PurchaseOrderItem = e.PurchaseOrderItem
    left outer join I_PurchaseOrderAPI01           as f on a.PurchaseOrder = f.PurchaseOrder
    left outer join I_Supplier                     as g on f.Supplier = g.Supplier
    left outer join ZMM_PRPAY_GRN_DET              as h on  a.PurchaseOrder     = h.PurchaseOrder
                                                        and a.PurchaseOrderItem = h.PurchaseOrderItem
    left outer join ZMM_PRPAY_INV_DET              as i on  a.PurchaseOrder     = i.PurchaseOrder
                                                        and a.PurchaseOrderItem = i.PurchaseOrderItem
                                                        and h.ServiceEntrySheet = i.ServiceEntrySheet
    left outer join ZMM_PRPAY_INV_DET              as ii on  a.PurchaseOrder     = ii.PurchaseOrder
                                                        and a.PurchaseOrderItem = ii.PurchaseOrderItem
                                                       // and h.ServiceEntrySheet = i.ServiceEntrySheet
//                                                     
                                                        
    left outer join I_FixedAsset               as j on b.MasterFixedAsset = j.MasterFixedAsset
                                                and a.CompanyCode = j.CompanyCode                                                   
                                                        

{
  key a.PurchaseOrder                  as PoNo,
  key a.PurchaseOrderItem              as PoItem,
      a.DocumentCurrency,
      a.PurchaseOrderItemText          as PoItemDescp,
      f.PurchaseOrderType              as PoDocType,
      f.CreatedByUser                  as PoCreatedBy,
      f.CreationDate                   as PoCreateDate,
      b.WBSElementInternalID_2,
      c.ProjectElement                 as WbsElement,
      @Semantics.quantity.unitOfMeasure: 'OrderPriceUnit'
      a.OrderQuantity,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      a.NetPriceAmount                 as PoRate,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
       a.GrossAmount            as PoGrossAmt,
      ( cast (a.NetAmount as abap.dec( 13, 2 ))  * cast(a.YY1_TaxRate_PDI as abap.dec( 13, 2 )) )  / 100           as tax,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      a.NetAmount                      as PoNetAmt,
      a.OrderPriceUnit,
      b.MasterFixedAsset               as AssetCode,
      j.FixedAssetDescription          as assetdes,
      f.Supplier                       as Vendor,
      g.SupplierName                   as VendorName,
      h.PurchasingHistoryDocument      as GrnNo,
      h.PostingDate                    as GrnDate,
      @Semantics.quantity.unitOfMeasure: 'OrderPriceUnit'
      h.QuantityInBaseUnit             as GrnQty,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      h.TotalGoodsMvtAmtInCCCrcy       as GrnAmt,
      h.RaBillNo,
      h.ServiceEntrySheet          as SesNo,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
       case 
      when i.ServiceEntrySheet is initial or i.ServiceEntrySheet is null  then 
      cast(ii.InvAmt as abap.dec( 13, 2 ) )  + cast( ii.InvAmttax as abap.dec( 12, 2 ) )
      else cast(i.InvAmt as abap.dec( 13, 2 ) )  + cast( i.InvAmttax as abap.dec( 12, 2 ) )  end  as InvAmt,
       case 
      when i.ServiceEntrySheet is initial or i.ServiceEntrySheet is null  then 
      ii.AccountingDocumentCreationDate
      else i.AccountingDocumentCreationDate end as InvDate,
      case 
      when i.ServiceEntrySheet is initial or i.ServiceEntrySheet is null  then 
      ii.PurchasingHistoryDocument 
      else i.PurchasingHistoryDocument end     as InvDoc

}
group by
      a.PurchaseOrder,
      a.PurchaseOrderItem,
      a.DocumentCurrency,
      a.PurchaseOrderItemText,
      f.PurchaseOrderType,
      f.CreatedByUser,
      f.CreationDate,
      b.WBSElementInternalID_2,
      c.ProjectElement,
      a.OrderQuantity,
      a.NetPriceAmount,
      a.GrossAmount,
      a.NetAmount,
      a.OrderPriceUnit,
      b.MasterFixedAsset,
      f.Supplier,
      g.SupplierName,
      h.PurchasingHistoryDocument,
      h.PostingDate,
      h.QuantityInBaseUnit,
      h.TotalGoodsMvtAmtInCCCrcy,
      h.RaBillNo,
      h.ServiceEntrySheet,
      i.InvAmt,
      i.AccountingDocumentCreationDate,
      i.PurchasingHistoryDocument,
      j.FixedAssetDescription,
      a.YY1_TaxRate_PDI,
      i.InvAmttax,
    i.ServiceEntrySheet,
    ii.PurchasingHistoryDocument,
    ii.AccountingDocumentCreationDate,
    ii.InvAmt,
    ii.InvAmttax
    ////  h.ServiceEntrySheet
