@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'pay Utr'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPOPR_PAYMENTUTR1 as select from I_OperationalAcctgDocItem 
{
    key AccountingDocument, 
    key FiscalYear, 
    key CompanyCode, 
    AssignmentReference
                                                       
} where HouseBank <> ''and GLAccount between '0012700000' and '0012709999' and AssignmentReference <> ''
