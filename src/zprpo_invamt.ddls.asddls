@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'INV amt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_INVAMT as select distinct from   I_PurchaseOrderHistoryAPI01  as C 
                      left outer join zfit_tax_perc as B on C.TaxCode = B.taxcode   
                      left outer join  I_PurchaseOrderHistoryAPI01 as a on a.PurchaseOrder = C.PurchaseOrder 
                                                                    and a.PurchaseOrderItem = C.PurchaseOrderItem
                                                                    and a.ReferenceDocument = C.ReferenceDocument
                                                                    and a.PurchasingHistoryDocumentType = '1'   
                        left outer join  I_PurchaseOrderHistoryAPI01 as aa on a.PurchaseOrder = a.PurchaseOrder 
                                                                    and aa.PurchaseOrderItem = a.PurchaseOrderItem
                                                                    and aa.ReferenceDocument = a.PurchasingHistoryDocument
                                                                    and aa.PurchasingHistoryDocument <> a.PurchasingHistoryDocument
                                                                    
                                                                                                                                               
{                                                 
    key C.PurchaseOrder,
    key C.PurchaseOrderItem,
    key a.PurchasingHistoryDocument,
     aa.PurchasingHistoryDocument as invd,
    C.AccountingDocumentCreationDate,
    case
     when B.igst_rate is initial then ( (cast( C.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ) ) * ( B.sgst_rate * 2  ) )  ) / 100 
      else ( cast( C.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ) )  * B.igst_rate ) / 100 end as InvAmttax,
      cast( C.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ))  as InvAmt
    
}  where C.PurchasingHistoryCategory = 'Q' or C.PurchasingHistoryCategory = 'P' or C.PurchasingHistoryCategory = 'A' 
