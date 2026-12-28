@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Standard  PO/PR report'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity zstandrad_popr_report as select distinct from ZMM_POPAY_REP as a
         left outer join ZMM_PRPAY_ITEM   as b on  a.PurchaseOrder     = b.PoNo    and a.PurchaseOrderItem = b.PoItem
         left outer join zpopr_invdoc as g on a.PurchaseOrder = g.PoNo and a.PurchaseOrderItem = g.PoItem
                                                         and b.SesNo = g.ReferenceDocument // and b.GrnNo = g.ReferenceDocument
         left outer join ZMM_PRPAY_PAYDET as c on  a.PurchaseOrder   = c.PurchasingDocument and a.PurchaseOrderItem = c.PurchasingDocumentItem
                                               and g.PurchasingHistoryDocument = c.ReferenceDocument                                                                                      
         left outer join zstandrad_popr_downpayment as d on a.PurchaseOrder = d.PurchaseOrder
         left outer join ZMM_PRPAY_DOWNP3 as dd on a.PurchaseOrder = dd.ebeln             
         left outer join zst_popr_invamt as F on a.PurchaseOrder = F.PurchaseOrder and a.PurchaseOrderItem = F.PurchaseOrderItem and
                                                    b.SesNo = F.ReferenceDocument   
         left outer join I_OperationalAcctgDocItem as z on a.PurchaseOrder = z.PurchasingDocument  and a.PurchaseOrderItem = z.PurchasingDocumentItem and
                                                      z.SpecialGLCode = 'A' and z.AccountingDocumentType = 'KZ' and z.DebitCreditCode = 'S'                                                                                    
         left outer join I_OperationalAcctgDocItem as Y on z.AccountingDocument = Y.AccountingDocument and z.FiscalYear = Y.FiscalYear and
                                                      z.CompanyCode = Y.CompanyCode and  Y.HouseBank <> '' and Y.GLAccount between '0012700000' and '0012709999'  
         left outer join ZPOPR_PAYMENTUTR as X on  g.PurchasingHistoryDocument = X.OriginalReferenceDocument                                                                                                                                 
         left outer join ZPOPR_PAYMENTUTR1 as V on X.ClearingJournalEntry = V.AccountingDocument and X.FiscalYear = V.FiscalYear and 
                                                   X.CompanyCode = V.CompanyCode and V.AssignmentReference <> ''                                                      
//         left outer join zprpo_paymentpercentage1 as vv on a.PurchaseOrder = vv.PurchasingDocument //and a.PurchaseOrderItem = vv.PurchasingDocumentItem 
         left outer join ZPRPO_INVOICEREFERENCE as ac on ac.OriginalReferenceDocument = g.PurchasingHistoryDocument  
         left outer join ZPRPO_RABILL_UTR as yy on a.PurchaseOrder = yy.Ebeln 
         left outer join ZPOPR_REC_DOC_CDS as rr on a.PurchaseOrder = rr.PurchaseOrder and b.GrnNo = rr.ReversedMaterialDocument //and a.PurchaseOrderItem = rr.PurchaseOrderItem
//         left outer join ZPRPO_RESERVE_CDS as re on rr.PurchaseOrder = re.PurchaseOrder // and rr.PurchaseOrderItem = re.PurchaseOrderItem
                                                  //and rr.PurchasingHistoryDocument = re.MaterialDocument
         left outer join ZMMPOPAYMINITM     as minitem on a.PurchaseOrder = minitem.PurchaseOrder
         left outer join ZPRPO_TOTALGROSSAMT as tot on a.PurchaseOrder = tot.PoNo and b.SesNo = tot.SesNo
          left outer join ZMMPRPO_DOWNP_SUM as down on a.PurchaseOrder = down.ebeln 
          left outer join ZPRPO_TDS as tds on b.InvDoc = tds.OriginalReferenceDocument 
          left outer join ZPRPO_PAYAMT as Payamt on b.InvDoc = Payamt.OriginalReferenceDocument
                                                                                                                                                                                                                                        
                                                                                      

{
    key a.PurchaseOrder,
    key a.PurchaseOrderItem,
    a.Plant,
    a.PlantName,
    a.CompanyCode,
    a.CreatedByUser,
    a.CreationDate,
    a.PurchasingOrganization,
    a.Material,
    a.PurchasingGroup,
    a.PurchaseOrderQuantityUnit,
    b.DocumentCurrency,
    b.PoItemDescp,     
    b.PoDocType,
    b.WbsElement,
    cast(b.OrderQuantity as abap.dec( 13, 2 ) ) as OrderQuantity,
    cast(b.PoRate as abap.dec( 13, 2 ) ) as PoRate,
//    cast( cast(b.PoGrossAmt as abap.dec( 13, 2 ) ) + b.tax as abap.dec( 12, 2 ) )   as PoGrossAmt,
    cast( cast(b.PoNetAmt as abap.dec( 13, 2 ) ) + b.tax as abap.dec( 13, 2 ) )  as PoGrossAmt,
    cast(b.PoNetAmt as abap.dec( 13, 2 ) ) as PoNetAmt,
    b.OrderPriceUnit,
    b.AssetCode,
    b.assetdes                  as AssetDescp,
    b.Vendor,
    b.VendorName,
    b.GrnNo,
    b.GrnDate,
    case 
    when rr.ReversedMaterialDocument is initial then 'NO'
    when rr.ReversedMaterialDocument is not initial then 'YES'
    else 'NO' end as Reverse,
    @Aggregation.default: #SUM
    cast(b.GrnQty as abap.dec( 13, 2 ) ) as GrnQty,
    cast(b.GrnAmt as abap.dec( 13, 2 ) ) as GrnAmt,
    b.SesNo,
    cast( F.invamt +  F.InvAmttax  as abap.dec( 13, 2 ) )as InvAmt,
    F.AccountingDocumentCreationDate as InvDate ,
    g.PurchasingHistoryDocument as InvDoc,
    case
    when a.PurchaseOrderItem = minitem.Minpo then d.DownPaymentAmount 
    else 0 end   as DownpAmount ,
    c.DownpCheque,
    case 
    when a.PurchaseOrderItem = minitem.Minpo then
    case 
    when Y.AssignmentReference is null  then yy.AssignmentReference
    else Y.AssignmentReference end
    else '' end as DownpUTR,
    case 
    when Y.PostingDate is null  then dd.prinvoice_date
    else Y.PostingDate end as Downpdate,
//    case
//    when a.PurchaseOrderItem = minitem.Minpo then cast(c.PayAmt as abap.dec( 12, 2 ))
//    else 0 end   as PayAmt ,
    case
    when a.PurchaseOrderItem = minitem.Minpo then cast(Payamt.PAYAMT as abap.dec( 12, 2 ))
    else 0 end   as PayAmt ,
    case
    when a.PurchaseOrderItem = minitem.Minpo then cast(V.AssignmentReference as abap.char(20))
    else '' end   as PayUtr ,
    c.PayCheque,
    case
    when a.PurchaseOrderItem = minitem.Minpo then c.PayDate 
    else null end   as PayDate,
    ac.DocumentReferenceID  as Invoicereference,
       tds.tds,
//   ( cast( cast( F.invamt as abap.dec( 13, 2 )) +  F.InvAmttax  as abap.dec( 13, 2 ) ) + tds.tds ) as InvpaidAmt
   cast(
      ( F.invamt + F.InvAmttax )
    + coalesce( tds.tds, 0 )
    as abap.dec(13,2)
) as InvpaidAmt

} 
