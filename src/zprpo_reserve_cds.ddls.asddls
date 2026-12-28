@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR/PO reserved doc'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_RESERVE_CDS as select  distinct from I_MaterialDocumentItem_2
{
    key PurchaseOrder,
//    key PurchaseOrderItem,
    ReversedMaterialDocument,
    MaterialDocument
} where ReversedMaterialDocument <> ''
