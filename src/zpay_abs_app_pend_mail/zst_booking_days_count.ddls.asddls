@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Days count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZST_BOOKING_DAYS_COUNT as select from I_WorkflowStatusDetails
{
    key WorkflowTaskProcessor,
    key WorkflowInternalID,
        WorkflowTaskExternalStatus,
    tstmp_to_dats( WrkflwTskCreationUTCDateTime, $session.user_timezone, $session.client, 'NULL' ) as CREATIONDATE,

       $session.system_date as sydat
}
