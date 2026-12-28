@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Total Gross amt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_TOTALGROSSAMT as select from ZMM_PRPAY_ITEM
{
    key PoNo,
//    key PoItem,
    SesNo,
     sum( cast( PoGrossAmt as abap.dec( 13, 2 ))  + tax )          as totalgrosspr
}
group by PoNo,
//        PoItem,
        SesNo
