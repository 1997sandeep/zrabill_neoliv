@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GL Report for we actual amt'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZGL_CASHOUT_WE_M as select from ZGL_CASHOUT_WE as A
{
    key A.chk_gl,
    key A.AccountingDocument,
    key A.GLAccount,
    key A.CompanyCode,
    key A.FiscalYear,
    A.CompanyCodeCurrency,
    A.AmountInCompanyCodeCurrency,
    A. TaxCode
}
