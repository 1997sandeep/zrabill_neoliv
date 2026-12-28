@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'count day for approval'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZAPP_DAY as select  distinct from zmmt_scp_pa_aprl
{
    key ra_bill_no,
    dats_days_between( zdate,cast( $session.system_date as abap.dats ) ) as appdate
}
where appr_status = 'INPROCESS'
