@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Measurement Book'
@Metadata.allowExtensions: true

define root view entity  zmm_bud_qty_CDS
     as select from ZMM_BUD_QTY_CDS3 //zmm_bud_qty

{
 @EndUserText.label : 'Plant'
key Zplant as Zplant,
 @EndUserText.label : 'Material Group'
key Zmatgrp as Zmatgrp,
 @EndUserText.label : 'Project' 
key zproject as zproject,
 @EndUserText.label : 'Erro Indicator'
 zerror_ind as zerror_ind ,
  @EndUserText.label : 'WBS Element Internal'
 Zwbs1 as Zwbs1,
 @EndUserText.label : 'Sr. No.'
//   sr_no as SrNo,
SrNo as SrNo,
 @EndUserText.label : 'Description'
Zmatdesc as Zmatdesc,

 @EndUserText.label : 'Material Group Description'
Zmatgrpdesc as Zmatgrpdesc,
 @EndUserText.label : 'UOM'
Zuom as Zuom,
 @EndUserText.label : 'Design Qty'
Zdesqty as Zdesqty,
 @EndUserText.label : 'Purchased quantity'
Zpurqty as Zpurqty,
 @EndUserText.label : 'Balance Available Quantity'
Zbalqty as Zbalqty,
zmatcode_old as zmatcode_old ,
 @EndUserText.label : 'Remark'
remark

}
