@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO budget Qty2'
define root view entity ZMM_BUD_QTY_CDS2 as select from ZMM_BUD_QTY_CDS1 as a1
{
key a1.Zplant,
key a1.zproject,
a1.Zwbs1,
a1.SrNo,
a1.Zmatdesc,
a1.Zmatgrp,
a1.Zmatgrpdesc,
a1.Zuom,
a1.Zdesqty,
sum(a1.Zpurqty)  as Zpurqty,
a1.Zbalqty,
a1.zerror_ind,
a1.zmatcode_old,
a1.remark

}
group by
a1.Zplant,
a1.zproject,
a1.Zwbs1,
a1.SrNo,
a1.Zmatdesc,
a1.Zmatgrp,
a1.Zmatgrpdesc,
a1.Zuom,
a1.Zdesqty,
a1.Zbalqty,
a1.zerror_ind,
a1.zmatcode_old,
a1.remark

