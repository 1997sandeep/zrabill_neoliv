@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Process Date'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRO_DATE as select distinct from ZMirodate as a
left outer join I_PurchaseOrderHistoryAPI01  as b on a.mirono = b.PurchasingHistoryDocument
{
   key a.PurchaseOrder,
    cast( b.PostingDate as abap.dats )  as mirodate
   
}

