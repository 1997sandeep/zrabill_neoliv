@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RABILL calculation'
define root view entity ZRABILL_TDS_CAL as select distinct from zmmt_scp_rab_rec     
{
   key   ra_bill_no,
         ebeln,
         cast( tis_wd_amt as abap.dec( 13, 2 )) as GTThisBill       

        
}

