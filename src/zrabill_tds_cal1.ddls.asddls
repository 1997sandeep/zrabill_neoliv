@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RABILL calculation'
define root view entity ZRABILL_TDS_CAL1 as select from zmmt_scp_rab_rec 
{
    key ra_bill_no,
    ebeln,
    cast(sum( rec_this_bill ) as abap.dec( 13, 2 ) )as TThisBill 
}

group by ra_bill_no,
    ebeln
    
