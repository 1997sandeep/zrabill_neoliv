@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GL Report for we actual amt'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZGL_CASHOUT_WE as select from ZCASHOUTFLOW_MAIN
{
    key chk_gl,
    key AccountingDocument,
    key GLAccount,
    key CompanyCode,
    key FiscalYear,
    CompanyCodeCurrency,
     cast( sum( AmountInCompanyCodeCurrency ) as abap.dec( 12, 2 ) ) as AmountInCompanyCodeCurrency ,
    TaxCode
}
group by
 chk_gl,            
 AccountingDocument,
 GLAccount,         
 CompanyCode,       
 FiscalYear,        
CompanyCodeCurrency,
    TaxCode
