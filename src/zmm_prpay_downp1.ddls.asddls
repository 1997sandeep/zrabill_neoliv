@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR/PO to pay downpayment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_PRPAY_DOWNP1 as select from ZMM_PRPAY_DOWNP
{
    key ebeln,
//    key ra_bill_no,
    DownpAmt,
    prinvoice_date,
    right(ra_bill_no , 10) as rabillno,
         left(ra_bill_no , 1) as rabilladviceno
}
