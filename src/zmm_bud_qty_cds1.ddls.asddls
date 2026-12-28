@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Budget Qty1'
define root view entity ZMM_BUD_QTY_CDS1 as select from zmm_bud_qty as A1
 left outer join ZMM_BUD_QTY_CDS_2 as b on A1.zmatgrp = b.ProductGroup //and A1.zuom = b.BaseUnit

{
 @EndUserText.label : 'Plant'
key A1.zplant as Zplant,
 @EndUserText.label : 'Project' 
key A1.zproject as zproject,
  @EndUserText.label : 'WBS Element Internal'
 A1.zwbs1 as Zwbs1,
 @EndUserText.label : 'Sr. No.'
   A1.sr_no as SrNo,
 @EndUserText.label : 'Description'
A1.zmatdesc as Zmatdesc,
 @EndUserText.label : 'Material Group'
A1.zmatgrp as Zmatgrp,
 @EndUserText.label : 'Material Group Description'
A1.zmatgrpdesc as Zmatgrpdesc,
 @EndUserText.label : 'UOM'
A1.zuom as Zuom,
 @EndUserText.label : 'Design Qty'
A1.zdesqty as Zdesqty,
 @EndUserText.label : 'Purchased quantity'
//b.OrderQuantity as Zpurqty,
sum( b.OrderQuantity ) as Zpurqty,
// A1.zpurqty as Zpurqty,
 @EndUserText.label : 'Balance Available Quantity'
A1.zbalqty as Zbalqty,
@EndUserText.label : 'Erro Indicator'
A1.zerror_ind as zerror_ind ,
A1.zmatcode_old as zmatcode_old ,
@EndUserText.label : 'Remark'
A1.remark
}
group by 
A1.zplant,
 A1.zproject,
 A1.zwbs1 ,
 A1.sr_no ,
A1.zmatdesc,
A1.zmatgrp ,
A1.zmatgrpdesc,
A1.zuom ,
A1.zdesqty, b.OrderQuantity ,
A1.zbalqty ,
A1.zerror_ind ,
A1.zmatcode_old ,
A1.remark
