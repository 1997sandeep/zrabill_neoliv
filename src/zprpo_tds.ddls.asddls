@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tds'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_TDS as select distinct from  I_OperationalAcctgDocItem as a 
{
  key left( a.OriginalReferenceDocument ,10) as OriginalReferenceDocument,
     cast(a.WithholdingTaxAmount as abap.dec( 13, 2)) as tds
} where WithholdingTaxAmount <> 0.00
