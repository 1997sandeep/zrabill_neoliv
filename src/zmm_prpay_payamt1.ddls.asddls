@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pay amt logic 1'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_PAYAMT1
as select distinct from I_OperationalAcctgDocItem as a 
   left outer join  I_OperationalAcctgDocItem as b on  a.ClearingJournalEntry = b.AccountingDocument
                                              and a.CompanyCode          = b.CompanyCode
                                              and a.ClearingJournalEntryFiscalYear = b.FiscalYear
                                              and ( b.AccountingDocumentType = 'KZ' or  b.AccountingDocumentType = 'ZP' )
                                              and b.FinancialAccountType   = 'S'
                                              and b.TransactionTypeDetermination   = ' '   
////   left outer join  I_OperationalAcctgDocItem as c on  b.AccountingDocument  = c.AccountingDocument
////                                              and b.CompanyCode         = c.CompanyCode
////                                              and b.FiscalYear          = c.FiscalYear
////                                              and c.HouseBank is not null
{

  key a.AccountingDocument,
  key a.CompanyCode,
  key a.FiscalYear,
      a.CompanyCodeCurrency,
      a.ClearingJournalEntry,
      a.PurchasingDocument, 
      a.PurchasingDocumentItem,
      b.DocumentDate as paydate,
      case
      when b.HouseBank is not null
      then b.AssignmentReference
      else ''
      end as AssignmentReference,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'      
      case 
      when b.AmountInCompanyCodeCurrency < 0
      then b.AmountInCompanyCodeCurrency * -1
      else b.AmountInCompanyCodeCurrency  
      end as payamt
}
where a.AccountingDocumentType = 'RE'
and   a.ClearingJournalEntry is not initial
