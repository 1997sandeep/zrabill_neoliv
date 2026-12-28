@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO to Pay Report'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZMM_POPAY_REP1 
 as select distinct from ZMM_POPAY_REP as a
         left outer join ZMM_PRPAY_ITEM   as b on  a.PurchaseOrder     = b.PoNo    and a.PurchaseOrderItem = b.PoItem
         left outer join ZMM_PRPAY_PAYDET as c on  a.PurchaseOrder   = c.PurchasingDocument and a.PurchaseOrderItem = c.PurchasingDocumentItem
                                               and b.InvDoc = c.ReferenceDocument                                             
         left outer join ZMM_PRPAY_DOWNP3 as d on a.PurchaseOrder = d.ebeln   and b.RaBillNo = d.adrabill     
          left outer join I_PurchaseOrderAPI01 as x on a.PurchaseOrder = x.PurchaseOrder
          left outer join ZPRPO_INVOICEREFERENCE as ac on ac.OriginalReferenceDocument = b.InvDoc
          left outer join ZPRPO_RABILL_UTR1 as acc on a.PurchaseOrder = acc.Ebeln   and b.RaBillNo = acc.RA
          left outer join ZPOPR_REC_DOC_CDS as re on a.PurchaseOrder = re.PurchaseOrder // and a.PurchaseOrderItem = re.PurchaseOrderItem
                                                     and b.GrnNo = re.ReversedMaterialDocument
          left outer join ZMMPOPAYMINITM     as minitem on a.PurchaseOrder = minitem.PurchaseOrder
          left outer join ZPRPO_TOTALGROSSAMT as tot on a.PurchaseOrder = tot.PoNo and b.SesNo = tot.SesNo
          left outer join ZPRPO_INVAMT as in on a.PurchaseOrder = in.PurchaseOrder and 
                                                a.PurchaseOrderItem = in.PurchaseOrderItem and
                                                b.GrnNo = in.PurchasingHistoryDocument
          left outer join ZPRPO_INVOICEREFERENCE as acd on acd.OriginalReferenceDocument = in.invd    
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
    a.PurchaseOrderQuantityUnit,
    a.PurchasingGroup,
    b.DocumentCurrency,
    b.PoItemDescp,     
    b.PoDocType,
    b.WbsElement,
    case 
    when re.ReversedMaterialDocument is initial then 'NO'
    when re.ReversedMaterialDocument is not initial then 'YES'
    else 'NO' end as Reverse,
    cast(b.OrderQuantity as abap.dec( 13, 2 ) ) as OrderQuantity,
    cast(b.PoRate as abap.dec( 13, 2 ) ) as PoRate,
//    cast( cast(b.PoGrossAmt as abap.dec( 13, 2 ) ) + b.tax as abap.dec( 13, 2 ) )  as PoGrossAmt,
    cast( cast(b.PoNetAmt as abap.dec( 13, 2 ) ) + b.tax as abap.dec( 13, 2 ) )  as PoGrossAmt,
    cast(b.PoNetAmt as abap.dec( 13, 2 ) ) as PoNetAmt,
    b.OrderPriceUnit,
    b.AssetCode,
    b.assetdes                  as AssetDescp,
    b.Vendor,
    b.VendorName,
    b.GrnNo,
    b.GrnDate,
     @Aggregation.default: #SUM
    cast(b.GrnQty as abap.dec( 13, 2 ) ) as GrnQty,
    @Semantics.amount.currencyCode: 'DocumentCurrency'
    cast(b.GrnAmt as abap.dec( 13, 2 ) ) as GrnAmt,
    b.RaBillNo,
    b.SesNo,
    cast( case 
    when in.InvAmt  is initial then b.InvAmt  
    else in.InvAmt + in.InvAmttax  end as abap.dec( 13, 2) ) as InvAmt,
//  cast(b.InvAmt as abap.dec( 13, 2 ) )   in.invamt, 
    case 
    when in.AccountingDocumentCreationDate  is initial then b.InvDate  
    else in.AccountingDocumentCreationDate  end  as InvDate,
     case 
    when in.invd is null or in.invd = ''  then b.InvDoc  
    else in.invd  end  as InvDoc,
    cast(case 
        when a.PurchaseOrderItem = minitem.Minpo then d.DownpAmt 
    else 0 end as abap.dec( 13, 2 ) )  as DownpAmount ,
    c.DownpCheque,
    case
    when a.PurchaseOrderItem = minitem.Minpo then acc.AssignmentReference  //y.postingdate
    else '' end  as DownpUTR,   
    case
    when a.PurchaseOrderItem = minitem.Minpo then  d.prinvoice_date
    else '' end   as DownpDate ,
    case
    when a.PurchaseOrderItem = minitem.Minpo then cast(Payamt.PAYAMT as abap.dec( 12, 2 ))
    else 0 end   as PayAmt ,
//    case
//    when a.PurchaseOrderItem = minitem.Minpo then cast(c.PayUtr as abap.char(20))
//    else '' end   as PayUtr ,
    c.PayUtr,
    c.PayCheque,
    case
    when a.PurchaseOrderItem = minitem.Minpo then c.PayDate 
    else null end   as PayDate,
    tds.tds,
    ac.DocumentReferenceID  as Invoicereference,
//  cast(cast(
//    case 
//        when in.InvAmt = 0 then ( cast( b.InvAmt as abap.dec(13,2))  + cast( tds.tds as abap.dec(13,2)) )
//        else ( ( in.InvAmt + in.InvAmttax )   + tds.tds )
//    end 
//    as abap.dec(13,2)
//) as abap.dec( 13, 2 ) ) as InvpaidAmt
    
    
    cast(
    case
        when in.InvAmt = 0
            then cast( b.InvAmt as abap.dec(13,2) )
               + coalesce( cast( tds.tds as abap.dec(13,2) ), 0 )
        else
            ( in.InvAmt + in.InvAmttax )
            + coalesce( cast( tds.tds as abap.dec(13,2) ), 0 )
    end
    as abap.dec(13,2)
) as InvpaidAmt
//    case 
//    when acd.DocumentReferenceID is null  or acd.DocumentReferenceID = ''  then ac.DocumentReferenceID 
//    else acd.DocumentReferenceID end as Invoicereference,
////    ac.DocumentReferenceID  as Invoicereference
//    cast(
//    case
//    when a.PurchaseOrderItem = minitem.Minpo
//         and v.PayAmtpr is not null
//         and tot.totalgrosspr is not null
//    then 
//         ( (cast(v.PayAmtpr as abap.dec(13, 2)) + coalesce(down.DownpAmt, 0) )
//          / tot.totalgrosspr ) * 100
////          / (cast(c.PayAmt as abap.dec(13, 2) ) ) ) * 100
//    else 0
//    end
//    as abap.dec(13, 2)) as percentage
         
}  




 
