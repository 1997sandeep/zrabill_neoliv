@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Po Release Data as per Version'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZPO_REL_DATA as select  from zpo_data1 
{ key purchaseorder,
  key version,
  key version2,
  key purchaseorderitem,
  hirachy,
  igst_rate,
  sgst_rate ,
  cgst_rate ,
  zcurr ,
  material,
  uom ,
  tax_rate,
  long_text,
  short_text,
  br_ncm ,
  del ,
   @Semantics.amount.currencyCode: 'Zcurr'
  netpriceamount ,
   @Semantics.amount.currencyCode: 'Zcurr'
  orderquantity,
  ind
  }


