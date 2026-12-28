@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Purchased qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_BUD_QTY_CDS_1 as select distinct from  zmm_bud_qty as a 
                      left outer join I_Product as b on  a.zmatgrp = b.ProductGroup //  and a.zuom = b.BaseUnit                  
{
    key b.Product,
  key  b.BaseUnit,
  key  b.ProductGroup,
    b.SizeOrDimensionText
//    c.OrderQuantity
}
