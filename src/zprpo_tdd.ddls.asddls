@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR PO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_TDD as select distinct from I_OperationalAcctgDocItem
{
   key AccountingDocument,
   key CompanyCode,
   key FiscalYear,
   PurchasingDocument,
   OriginalReferenceDocument 
}
