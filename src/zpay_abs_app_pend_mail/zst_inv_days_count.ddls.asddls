@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Days count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZST_INV_DAYS_COUNT as select distinct from I_PurchaseOrderHistoryAPI01
{
    key PurchaseOrder,
    key PurchasingHistoryDocument,
    dats_days_between( PostingDate,cast( $session.system_date as abap.dats ) ) as invdays
    
} where PurchasingHistoryDocumentType = 'P'
