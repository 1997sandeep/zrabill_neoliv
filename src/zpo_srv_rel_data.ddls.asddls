@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Service Release Data'
define root view entity ZPO_SRV_REL_DATA
  as select from zpo_data_srv
{
  key purchaseorder,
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
@Semantics.amount.currencyCode : 'zcurr'
  netpriceamount ,
  @Semantics.amount.currencyCode : 'zcurr'
  orderquantity
}
