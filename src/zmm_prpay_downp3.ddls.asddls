@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR/PO to pay downpayment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_PRPAY_DOWNP3 as select distinct from ZMM_PRPAY_DOWNP2 as a
                                    left outer join I_PurchaseOrderItemAPI01 as b on a.ebeln = b.PurchaseOrder 

{
    key a.ebeln,
//    case 
//    when b.PurchaseOrderItem = '00010' then a.DownpAmt
//     end as DownpAmt,
    a.DownpAmt,
//    cast(a.prinvoice_date as abap.dats) as prinvoice_date,
    concat(a.rabill,a.rabilladviceno) as adrabill,
     concat(
     concat(
       concat(substring(a.prinvoice_date, 1, 2), '.'),
       concat(substring(a.prinvoice_date, 3, 2), '.')
           ),
        substring(a.prinvoice_date, 5, 4)
         )  as prinvoice_date
}

