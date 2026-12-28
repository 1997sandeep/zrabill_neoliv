@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report Invoice Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_INV_DET
  as select distinct from I_PurchaseOrderHistoryAPI01 as a
                  left outer join I_ServiceEntrySheetAPI01    as d on a.PurchaseOrder = d.PurchaseOrder
                                                     and a.ReferenceDocument = d.ServiceEntrySheet
                  left outer join zfit_tax_perc as b on a.TaxCode  = b.taxcode
                                                
{

  key a.PurchaseOrder,
  key a.PurchaseOrderItem,
      a.CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      case 
      when b.igst_rate is initial then ( (cast( a.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ) ) * ( b.sgst_rate * 2  ) )  ) / 100 
      else ( cast( a.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ) )  * b.igst_rate ) / 100 end as InvAmttax,
      cast( a.InvoiceAmtInCoCodeCrcy as abap.dec( 13, 2 ))  as InvAmt,
      a.PurchasingHistoryDocument,
//      c.PurchasingHistoryDocument as matrialdoc, 
      a.AccountingDocumentCreationDate,
      d.ServiceEntrySheet
}
where
      a.PurchasingHistoryCategory = 'Q' or a.PurchasingHistoryCategory = 'P' or a.PurchasingHistoryCategory = 'A'
// and a.GoodsMovementType         = '101'
