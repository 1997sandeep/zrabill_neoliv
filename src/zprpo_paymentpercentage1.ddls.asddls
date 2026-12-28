@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'payment %'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zprpo_paymentpercentage1 as select distinct from zprpo_paymentpercentage
{
    key PurchasingDocument,
//    key PurchasingDocumentItem,
         sum( PayAmtpr ) as PayAmtpr
} where PurchasingDocument is not initial
group by PurchasingDocument
//         PurchasingDocumentItem
