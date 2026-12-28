@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Process Date'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRO_DATE1 as select from ZMirodate as a
 left outer join I_SupplierInvoiceAPI01 as b on a.mirono = b.SupplierInvoice
{
    key a.PurchaseOrder,
//    max( cast( InvDate  as abap.dats )) as PayDate
     b.DocumentDate as PayDate
} 
