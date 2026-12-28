@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payemt percentage'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zprpo_paymentpercentage as select from ZMM_PRPAY_PAYDET
{
    key PurchasingDocument,
//   key PurchasingDocumentItem,
    key AccountingDocument,
    cast( PayAmt as abap.dec( 13, 2 ) ) as PayAmtpr 
  
} where PurchasingDocument is not initial
group by PurchasingDocument,
//    PurchasingDocumentItem,
    AccountingDocument,
    PayAmt

