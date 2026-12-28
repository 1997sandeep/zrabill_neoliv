@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Days count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZST_BOOKING_DAYS_COUNT1 as select from ZST_BOOKING_DAYS_COUNT
{
    key WorkflowTaskProcessor,
    key WorkflowInternalID,
    WorkflowTaskExternalStatus,
     dats_days_between ( CREATIONDATE,sydat ) as bookingdays

}
