@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'downpayment amt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zstandrad_popr_downpayment as select from I_PurchaseOrderAPI01 as a
                                              left outer join ZMM_PRPAY_DOWNP3 as b on a.PurchaseOrder = b.ebeln 

{
    key a.PurchaseOrder,
        case 
         when a.DownPaymentAmount <> 0 then cast( a.DownPaymentAmount as abap.dec( 12, 2 ))
         else b.DownpAmt end as DownPaymentAmount ,
          case a.DownPaymentDueDate 
         when  '' then  cast(b.prinvoice_date as abap.dats) 
         else a.DownPaymentDueDate end as DownPaymentDueDate 
//          a.DownPaymentDueDate 

   
}
