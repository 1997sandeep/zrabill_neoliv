@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Minimum PO Item per PO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMMPOPAYMINITM as select from ZMM_POPAY_REP
{
  PurchaseOrder,
  min( PurchaseOrderItem ) as Minpo
} where PurchaseOrder <> '' and Plant <> '' and Material <> ''
group by PurchaseOrder
