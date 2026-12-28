@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'company code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_POPAY_F4 as select distinct from I_PurchaseOrderItemAPI01 as a
                                left outer join I_CompanyCode as b on a.CompanyCode = b.CompanyCode
{
    key  a.CompanyCode,
          b.CompanyCodeName
       
   
}
where a.CompanyCode <> ''
