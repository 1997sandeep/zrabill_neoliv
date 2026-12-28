@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rabill utr'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPRPO_RABILL_UTR as select from ZMM_RABILL_PAYABST_DISPLAY as a
                                   left outer join  I_JournalEntry as b on a.VendorInvoice = b.DocumentReferenceID and a.CompanyCode = b.CompanyCode
                                   left outer join  I_JournalEntryItem as c on b.AccountingDocument = c.AccountingDocument and b.CompanyCode = c.CompanyCode 
                                   and b.FiscalYear = c.FiscalYear and c.Ledger = '0L'// and c.GLAccount between '0012700000' and '0012709999'
//                         
{
   key a.Rabillno,
   key a.Ebeln,
   right( a.Rabillno,10 ) as RABILL,
    left( a.Rabillno,1 ) as RABILL1,
   a.VendorInvoice,
//   b.AccountingDocument,
   c.AssignmentReference,
   c.GLAccount
} where c.GLAccount between '0012700000' and '0012709999'  and a.VendorInvoice <> ''
group by a.Rabillno,
    a.Ebeln,
   a.VendorInvoice,
//   b.AccountingDocument,
   c.AssignmentReference,
   c.GLAccount
