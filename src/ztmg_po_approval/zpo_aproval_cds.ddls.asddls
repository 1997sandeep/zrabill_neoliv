@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'cds for po approval uploader'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZPO_APROVAL_CDS as select from ztbl_po_appr_up
{
    key companycode as Companycode,
    key level1 as Level1,
    key plant as Plant,
    key type as Type,
    grp as Grp,
    userid as Userid,
    email as Email,
    local_created_by as LocalCreatedBy,
    local_created_at as LocalCreatedAt,
    local_last_changed_by as LocalLastChangedBy,
    local_last_changed_at as LocalLastChangedAt
}
