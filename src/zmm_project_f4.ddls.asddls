@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'F4 for project in PO Budeget qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZMM_PROJECT_F4
as select from I_EnterpriseProject as a1 

{
key a1.Project,
a1.ProjectDescription,
a1.Plant as zplant
}
group by
a1.Project,
a1.ProjectDescription,
a1.Plant
