@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report Payment Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_PAYDET
  as select from    ZMM_PRPAY_PAYMD1 as a
    left outer join ZMM_PRPAY_PAYMD2 as b on  a.ClearingJournalEntry = b.AccountingDocument
                                          and a.CompanyCode          = b.CompanyCode
                                          and a.FiscalYear           = b.FiscalYear
                                          and a.ClearingStatus       = 'true'
    left outer join ZMM_PRPAY_PAYMD3 as c on  a.AccountingDocument = c.InvoiceReference
                                          and a.CompanyCode        = b.CompanyCode
                                          and a.FiscalYear         = b.FiscalYear
                                          and a.ClearingStatus     = 'false'
//    left outer join ZMM_PRPAY_DOWNP  as d on  a.PurchasingDocument = d.ebeln

    left outer join ZMM_PRPAY_PAYAMT1 as e on  a.AccountingDocument = e.AccountingDocument
                                           and a.CompanyCode        = e.CompanyCode
                                           and a.FiscalYear         = e.FiscalYear
    left outer join ZMM_PRPAY_PAYAMT2 as f on  a.AccountingDocument = f.InvoiceReference
                                           and a.CompanyCode        = f.CompanyCode
                                           and a.FiscalYear         = f.FiscalYear
    left outer join I_AccountingDocumentJournal( P_Language: 'E') as Z on a.PurchasingDocument = Z.PurchasingDocument and a.PurchasingDocumentItem = Z.PurchasingDocumentItem
                                     and a.AccountingDocument = Z.AccountingDocument and Z.Ledger = '0L'                                     

{

  key a.AccountingDocument,
  key a.CompanyCode,
  key a.FiscalYear,
      a.ClearingJournalEntry,
      a.PurchasingDocument,
      a.PurchasingDocumentItem,
      a.ClearingStatus,
      b.CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      case 
      when e.AccountingDocument is not null    
      then e.payamt
      else f.payamt
      end              as PayAmt,

      case 
      when e.AccountingDocument is not null    
      then e.paydate
      else f.paydate
      end              as PayDate,

      case 
      when e.AccountingDocument is not null    
      then e.AssignmentReference
      else f.AssignmentReference
      end              as PayUtr,

      case 
      when e.AccountingDocument is not null    
      then e.AssignmentReference
      else f.AssignmentReference
      end              as PayCheque,
      ''               as DownpUTR,
      ''               as DownpCheque,
         Z.ReferenceDocument
}
group by 
a.AccountingDocument,     
a.CompanyCode,            
a.ClearingJournalEntry,   
a.PurchasingDocument,     
a.PurchasingDocumentItem, 
a.ClearingStatus,         
b.CompanyCodeCurrency,
    e.AccountingDocument,
    e.payamt,
    f.payamt,
e.paydate,  
f.paydate,
e.AssignmentReference ,
f.AssignmentReference,
    Z.ReferenceDocument,
    a.FiscalYear 
