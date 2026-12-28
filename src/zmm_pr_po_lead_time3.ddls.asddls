@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@EndUserText.label: 'PR to PO Release Time'
define root view entity ZMM_PR_PO_LEAD_TIME3
  //  with parameters
  //    s_frmDt1 : matdoc.budat,
  //     s_toDt1  : matdoc.budat
  as select from    ZMM_PR_PO_LEAD_TIME2
  //  ( s_frmDt1: $parameters.s_frmDt1, s_toDt1: $parameters.s_toDt1 )
                                  as a
    left outer join I_PlantStdVH  as b on(
      b.Plant = a.Plant
    )
    left outer join I_CompanyCode as c on(
      c.CompanyCode = a.CompanyCode
    )
{

  key a.CompanyCode,
  key a.Plant,
  key a.PurchaseOrderType,
       a.PurchasingDocumentTypeName,
      a.PurchaseOrderDate,
      substring(a.PurchaseOrderDate, 1, 4)                     as zyear,
      substring(a.PurchaseOrderDate, 5, 2)                     as zmonth,
      concat(a.Plant , concat('_', b.PlantName ) )             as PlantName,
      concat(a.CompanyCode , concat('_', c.CompanyCodeName ) ) as CompanyCodeName,

      case   substring(a.PurchaseOrderDate, 5, 2)

          when '01' then '01_JAN'
          when '02' then '02_FEB'
          when '03' then '03_MAR'
          when '04' then '04_APR'
          when '05' then '05_MAY'
          when '06' then '06_JUN'
          when '07' then '07_JUL'
          when '08' then '08_AUG'
          when '09' then '09_SEP'
          when '10' then '10_OCT'
          when '11' then '11_NOV'
          when '12' then '12_DEC'

      end                                                      as MonthName,


      a.bucket,
      cast(sum(a.BucketCount) as abap.char( 8 ) )              as BucketCount



}


group by
  a.CompanyCode,
  a.Plant,
  a.PurchaseOrderType,
   a.PurchasingDocumentTypeName,
  a.PurchaseOrderDate,
  b.PlantName,
  c.CompanyCodeName,
  a.bucket
