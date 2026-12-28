@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO budget Qty3'
define root view entity ZMM_BUD_QTY_CDS3 as select from ZMM_BUD_QTY_CDS2

{
    key Zplant,
    key zproject,
    Zwbs1,
    SrNo,
    Zmatdesc,
    Zmatgrp,
    Zmatgrpdesc,
    Zuom,
    Zdesqty,
    Zpurqty,
    case 
    when Zdesqty is null
    then -1*(Zpurqty)
    when Zpurqty is null
    then Zdesqty
    else
    ( Zdesqty - Zpurqty ) end as Zbalqty,
    zerror_ind,
    zmatcode_old,
    remark
    
}
