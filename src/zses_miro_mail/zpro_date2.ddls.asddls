@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Process Date'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRO_DATE2 as select distinct  from ZPRO_DATE as a
left outer join ZPRO_DATE1 as b on a.PurchaseOrder = b.PurchaseOrder
{
    key a.PurchaseOrder,
    dats_days_between(
    cast( b.PayDate  as abap.dats ),
     cast( a.mirodate as abap.dats )
//        cast( b.PayDate  as abap.dats )
       
    ) as pro_date
} 
group by a.PurchaseOrder,
      b.PayDate,
      a.mirodate
