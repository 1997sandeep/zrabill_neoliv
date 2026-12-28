@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'plant'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_POPAY_plant_F4 as select distinct from I_PurchaseOrderItemAPI01 as A
                                       left outer join I_Plant as b on A.Plant = b.Plant
{
    key A.Plant,
        b.PlantName
}
where A.Plant <> ''
