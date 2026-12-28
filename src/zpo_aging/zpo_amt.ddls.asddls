//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO Amt'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZPO_AMT
  as select from I_PurchaseOrderItemAPI01
{
  key PurchaseOrder,
  key PurchaseOrderItem,
      DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetAmount,
      YY1_TaxRate_PDI,
      cast( ( cast( NetAmount as abap.dec( 12, 2 ) ) * YY1_TaxRate_PDI / 100 ) as abap.dec( 12, 2 ) ) as gst
}
