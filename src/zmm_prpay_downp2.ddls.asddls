@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR/PO to pay downpayment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_PRPAY_DOWNP2 as select from ZMM_PRPAY_DOWNP1
{
    key ebeln,
    cast( DownpAmt as abap.dec( 12, 2 )) as DownpAmt,
    prinvoice_date,
    concat(rabillno,'/') as rabill,
    rabilladviceno
}
