@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'purchase group F4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zmm_popr_purgroupf4 as select distinct from I_PurchaseOrderAPI01 as A
                                     left outer join I_PurchasingGroup as B on A.PurchasingGroup = B.PurchasingGroup
{
    key A.PurchasingGroup,
    B.PurchasingGroupName

}
