@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PRPAYRPT Pay amt logic 2'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_PAYAMT2
as select distinct from I_OperationalAcctgDocItem as a 
   left outer join  I_OperationalAcctgDocItem as c on a.AccountingDocument  = c.AccountingDocument
                                              and a.CompanyCode         = c.CompanyCode
                                              and a.FiscalYear          = c.FiscalYear
                                              and c.HouseBank is not null
                                              and c.FinancialAccountType = 'S'
{

  key a.InvoiceReference,
  key a.CompanyCode,
  key a.FiscalYear,
      a.CompanyCodeCurrency,
      a.DocumentDate as paydate,
      c.AssignmentReference,      
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'      
      case 
      when a.AmountInCompanyCodeCurrency < 0
      then a.AmountInCompanyCodeCurrency * -1
      else a.AmountInCompanyCodeCurrency  
      end as payamt
}
where a.FinancialAccountType = 'K'
and   a.ClearingJournalEntry is initial
