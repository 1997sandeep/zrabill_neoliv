@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RABILL Advice for tax'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZRABILL_ADVICE_TAX1 as select from ZRABILL_ADVICE_TAX
{
    key RaBillNo,
    key Ebeln,
    zcurr,
    @Semantics.amount.currencyCode: 'zcurr'
    Tax,
    concat(rabilladvno,'/') as rabill,
    rabilno
    
}
