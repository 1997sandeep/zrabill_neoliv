@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Standard advice downpayment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_POPAY_STDADV as select from I_PurchaseOrderAPI01
{
   key PurchaseOrder,
   DownPaymentDueDate,
   cast( DownPaymentAmount as abap.dec( 12, 2 ) ) as DownPaymentAmount
}
