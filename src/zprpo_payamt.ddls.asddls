@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment Amount for PR/PO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_PAYAMT as select from I_OperationalAcctgDocItem
{
    key left(OriginalReferenceDocument,10) as OriginalReferenceDocument ,
    key FiscalYear,
    key CompanyCode,
    ClearingJournalEntry,
    cast( AmountInCompanyCodeCurrency as abap.dec( 13, 2 ) ) * -1  as PAYAMT 
     
    
} where ClearingJournalEntry <> ''
