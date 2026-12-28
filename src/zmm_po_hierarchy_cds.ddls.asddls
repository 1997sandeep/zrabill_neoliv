@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO Hierarchy'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PO_HIERARCHY_CDS as select from zmm_hirarchy_po
{
    key po as Po,
    file_contents as FileContents
}
