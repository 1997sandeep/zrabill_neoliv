@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report Payment Details 1'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_PAYMD1
as select from I_OperationalAcctgDocItem
{

  key AccountingDocument,
  key CompanyCode,
  key FiscalYear,
      ClearingJournalEntry,
      PurchasingDocument,
      PurchasingDocumentItem,
      case when ClearingJournalEntry is not initial then 'true'
      when ClearingJournalEntry is initial then 'false'
      end as ClearingStatus             
}
where
  AccountingDocumentType = 'RE'
