@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Minimum PO Item per PO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMMPRPAYMINITM as select from ZMM_PRPAY_REP
{
    PurchasingDocument,
    min(PurchasingDocumentItem) as MinPoItem
} where PurchasingDocument <> ''
group by PurchasingDocument
