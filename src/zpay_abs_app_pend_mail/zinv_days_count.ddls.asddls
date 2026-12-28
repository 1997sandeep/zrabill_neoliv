@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Days count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZINV_DAYS_COUNT as select distinct from zmmt_scp_ra_payi
{
    key ebeln,
    key ra_bill_no,
       cast( substring( local_created_at, 10, 10 ) as abap.dats ) as invdate,
       $session.system_date as sydat
}
