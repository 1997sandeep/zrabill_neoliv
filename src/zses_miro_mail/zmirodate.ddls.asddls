@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'miro date'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMirodate as select from I_PurchaseOrderHistoryAPI01
{
    key PurchaseOrder,
    max( PurchasingHistoryDocument ) as mirono
} where PurchasingHistoryDocumentType = '2'
 group by PurchaseOrder
