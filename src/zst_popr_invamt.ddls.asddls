@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'for invoice amt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zst_popr_invamt as select from  I_PurchaseOrderHistoryAPI01  as a
                               left outer join zfit_tax_perc  as b on a.TaxCode = b.taxcode 
{
   key a.PurchaseOrder,
       a.PurchaseOrderItem,
       a.PurchasingHistoryDocument,
       a.ReferenceDocument,
       a.AccountingDocumentCreationDate,
       cast( a.InvoiceAmtInCoCodeCrcy as abap.dec( 12, 2 )) as invamt,
       case 
      when b.igst_rate is initial then ( (cast( a.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ) ) * ( b.sgst_rate * 2  ) )  ) / 100 
      else ( cast( a.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ) )  * b.igst_rate ) / 100 end as InvAmttax
} where  a.PurchasingHistoryDocumentType = '2'
