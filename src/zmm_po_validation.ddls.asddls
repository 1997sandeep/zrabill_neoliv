@AbapCatalog.sqlViewName: 'ZMMPOVALIDATION'
@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO budget Qty validation'
define view ZMM_PO_VALIDATION as select from zmm_bud_qty_CDS
{
    key Zplant,
    key zproject,
//    key Zmcode,
//    key Zmatcode,
//    key Zwbs,
//    Zmatcode1,
    Zwbs1,
    SrNo,
    Zmatdesc,
    Zmatgrp, 
    Zmatgrpdesc,
    Zuom,
    Zdesqty,
//    Zdesqtyrel,
//    Zexcess,
//    Ztotqty,
//    ZexcessP,
    Zpurqty,
    Zbalqty,
    zerror_ind
}
