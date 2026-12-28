@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rabill utr'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_RABILL_UTR1 as select from ZPRPO_RABILL_UTR
{
    key Rabillno,
    key Ebeln,
    concat( RABILL, concat( '/', RABILL1 )) as RA ,
    VendorInvoice,
    AssignmentReference,
    GLAccount
}
where AssignmentReference <> ''
