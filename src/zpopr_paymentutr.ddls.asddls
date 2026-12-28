@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PAYMENT UTR'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPOPR_PAYMENTUTR as select from I_OperationalAcctgDocItem
{
    key left(OriginalReferenceDocument,10) as OriginalReferenceDocument ,
    key FiscalYear,
    key CompanyCode,
    ClearingJournalEntry,
    HouseBank
    
    
} where ClearingJournalEntry <> ''
