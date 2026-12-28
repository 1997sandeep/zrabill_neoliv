@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Downpayment sum'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMMPRPO_DOWNP_SUM as select from ZMM_PRPAY_DOWNP3
{
    key ebeln,
    sum(DownpAmt) as DownpAmt
    
} group by ebeln
