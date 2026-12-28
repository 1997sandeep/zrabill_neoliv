@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Reverse Doc'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPOPR_REC_DOC_CDS as select distinct  from I_PurchaseOrderHistoryAPI01 as a
                   left outer join ZPRPO_RESERVE_CDS as b on a.PurchaseOrder = b.PurchaseOrder and a.PurchasingHistoryDocument = b.MaterialDocument
                       and   b.ReversedMaterialDocument <>  ''
{
    key a.PurchaseOrder,
//    key PurchaseOrderItem,
    a.PurchasingHistoryDocument,
//    a.GoodsMovementType,
    b.ReversedMaterialDocument
} where   b.ReversedMaterialDocument is not initial
