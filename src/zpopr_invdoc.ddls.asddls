@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'for invoice document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zpopr_invdoc as select distinct from ZMM_PRPAY_ITEM as a
                                         left outer join I_PurchaseOrderHistoryAPI01 as b on a.PoNo = b.PurchaseOrder and a.PoItem = b.PurchaseOrderItem
                                                          //and a.GrnNo = b.PurchasingHistoryDocument //and //g.PurchasingHistoryCategory <> 'E'
        
{
    a.PoNo,
    a.PoItem,
    b.PurchasingHistoryDocument,
//   b. PurchasingHistoryCategory,
   b.ReferenceDocument
    
}
where b.PurchasingHistoryCategory <> 'E' and b.PurchasingHistoryCategory <> '0'
