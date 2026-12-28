@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Days count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZINV_DAYS_COUNT1 as select from ZINV_DAYS_COUNT
{
    key ebeln,
    key ra_bill_no,
    dats_days_between( invdate,cast( $session.system_date as abap.dats ) ) as invdate
}
