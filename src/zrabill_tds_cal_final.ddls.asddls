@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RABILL calculation'
define root view  entity ZRABILL_TDS_CAL_FINAL as select from ZRABILL_TDS_CAL as A
            left outer join ZRABILL_TDS_CAL1 as B on A.ra_bill_no = B.ra_bill_no
{
   key A.ra_bill_no,
       A.ebeln,
//       A.GTThisBill - B.TThisBill  as THISBILL
       cast( coalesce( A.GTThisBill, 0 ) - coalesce( B.TThisBill, 0 ) as abap.dec( 13, 2 )) as ThisBill
}
