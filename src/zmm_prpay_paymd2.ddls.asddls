@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report Payment Details 2'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_PAYMD2
  as select from I_OperationalAcctgDocItem

{

  key AccountingDocument,
  key CompanyCode,
  key FiscalYear,      
      PurchasingDocument,      
      CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      AmountInCompanyCodeCurrency,
      DocumentDate,
      AssignmentReference
}
where
//  AccountingDocumentType = 'RE'
 DebitCreditCode = 'H'
