@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GSTR2 - All UGST amounts'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZFI_GSTR1_UGST_AMT as select from I_OperationalAcctgDocItem as A
left outer join ZR_FIT_TAX_PERC   as n on A.TaxCode = n.Taxcode
{

  key A.CompanyCode,
  key A.AccountingDocument,
  key A.FiscalYear,
      A.CompanyCodeCurrency,
      A.TaxCode,
      A.IN_HSNOrSACCode,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      a.AmountInTransactionCurrency as SGSTAmt
       cast( A.AmountInCompanyCodeCurrency as abap.dec(13,2 ))  as UGSTAmt
}
where //A.IN_HSNOrSACCode is not initial
  A.TransactionTypeDetermination = 'JOU'
group by
  A.CompanyCode,
  A.AccountingDocument,
  A.FiscalYear,
  A.CompanyCodeCurrency,
  A.TaxCode,
  A.IN_HSNOrSACCode,
  A.AmountInCompanyCodeCurrency,
  A.TransactionTypeDetermination
