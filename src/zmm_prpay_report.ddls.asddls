@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay Report'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZMM_PRPAY_REPORT
  as select distinct from    ZMM_PRPAY_REP    as a
    left outer join ZMM_PRPAY_ITEM   as b on  a.PurchasingDocument     = b.PoNo
                                          and a.PurchasingDocumentItem = b.PoItem
    left outer join ZMM_PRPAY_PAYDET as c on  a.PurchasingDocument   = c.PurchasingDocument
                                          and a.PurchasingDocumentItem = c.PurchasingDocumentItem
                                          and  b.InvDoc = c.ReferenceDocument 
   left outer join ZMM_PRPAY_DOWNP3 as d on a.PurchasingDocument = d.ebeln and b.RaBillNo = d.adrabill 
   left outer join I_PurchaseOrderAPI01 as E on a.PurchasingDocument = E.PurchaseOrder 
   left outer join zst_popr_invamt as F on a.PurchasingDocument = F.PurchaseOrder and a.PurchasingDocumentItem = F.PurchaseOrderItem and
                                                    b.SesNo = F.ReferenceDocument     
//   left outer join zprpo_paymentpercentage1 as v on a.PurchasingDocument = v.PurchasingDocument // and a.PurchasingDocumentItem = v.PurchasingDocumentItem                                           
   left outer join ZPRPO_INVOICEREFERENCE as ac on ac.OriginalReferenceDocument = b.InvDoc 
   left outer join ZPRPO_RABILL_UTR1 as xx on a.PurchasingDocument = xx.Ebeln  and b.RaBillNo = xx.RA  
   left outer join ZPOPR_REC_DOC_CDS as re on a.PurchasingDocument = re.PurchaseOrder // and a.PurchasingDocumentItem = re.PurchaseOrderItem 
   left outer join ZMMPOPAYMINITM     as minitem on a.PurchasingDocument = minitem.PurchaseOrder
   left outer join ZPRPO_TOTALGROSSAMT as tot on a.PurchasingDocument = tot.PoNo and b.SesNo = tot.SesNo
   left outer join ZPRPO_TDS as tds on b.InvDoc = tds.OriginalReferenceDocument                                                                                                                                                                   

{
  key a.PurchaseRequisition,
  key a.PurchaseRequisitionItem, 
      a.Plant,
      a.PlantName,
      a.CompanyCode,
      a.CreatedByUser,
      a.PurchaseRequisitionType,
      a.PurchasingOrganization,
      a.PurchaseReqnCreationDate,
      a.PurchaseRequisitionReleaseDate,
      E.PurchasingGroup,
      a.Material,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.RequestedQuantity,
      a.BaseUnit,
      a.PurchasingDocument,
      a.PurchasingDocumentItem,
      case 
      when re.ReversedMaterialDocument is initial then 'NO'
      when re.ReversedMaterialDocument is not initial then 'YES'
      else 'NO' end as Reverse,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.OrderedQuantity,
      b.DocumentCurrency,
      b.PoItemDescp,
      b.PoDocType,
      b.PoCreatedBy,
      b.PoCreateDate,
      b.WbsElement,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      b.OrderQuantity,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      b.PoRate,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      b.PoGrossAmt,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      b.PoNetAmt,
      b.OrderPriceUnit,
      b.AssetCode,
      ''                   as AssetDescp,
      b.Vendor,
      b.VendorName,
      b.GrnNo,
      b.GrnDate,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      b.GrnQty,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      b.GrnAmt,
      b.RaBillNo,
      b.SesNo,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      F.invamt + F.InvAmttax as InvAmt,
      F.AccountingDocumentCreationDate as InvDate,
      b.InvDoc,
      case
      when a.PurchasingDocumentItem = minitem.Minpo then d.DownpAmt 
      else 0 end  as DownpAmount,
      c.DownpCheque,
      case
      when a.PurchasingDocumentItem = minitem.Minpo then d.prinvoice_date  //y.postingdate
      else '' end  as DownpDate,
      case
      when a.PurchasingDocumentItem = minitem.Minpo then xx.AssignmentReference  //y.postingdate
      else '' end  as DownpUTR,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      case
      when a.PurchasingDocumentItem = minitem.Minpo then cast(c.PayAmt as abap.dec( 12, 2 ))
      else 0 end  as PayAmt,
      case
      when a.PurchasingDocumentItem = minitem.Minpo then cast(c.PayUtr as abap.char( 30 ))
      else '' end  as PayUtr,
      c.PayCheque,
      ac.DocumentReferenceID  as Invoicereference,
         tds.tds,
   cast( ( ( F.invamt + F.InvAmttax ) - tds.tds )  as abap.dec( 13, 2 ) ) as InvpaidAmt



}

