@AbapCatalog.sqlViewName: 'ZMMPROJPLANT'
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'F4 for project in PO Budeget qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view ZMM_PROJ_PLANT_F4 as select from I_EnterpriseProject as a1 inner join I_EnterpriseProjectElement_2 as a2
                      on a1.ProjectInternalID = a2.ProjectInternalID
{
    key a1.Project,
    key a2.Plant
}
group by
a1.Project,
a2.Plant

