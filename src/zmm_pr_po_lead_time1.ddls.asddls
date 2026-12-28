@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to PO Release Time'
define root view entity ZMM_PR_PO_LEAD_TIME1
  //with parameters  s_frmDt :  matdoc.budat ,
  //                 s_toDt : matdoc.budat
  as select from    I_PurchaseOrderAPI01           as a
    left outer join I_PurchaseRequisitionItemAPI01 as b on(
      b.PurchasingDocument = a.PurchaseOrder
    )
    left outer join I_PurchasingDocumentTypeText   as c on(
      c.PurchasingDocumentType = a.PurchaseOrderType
      and c.Language           = 'E'
    )
{
  key a.PurchaseOrder,
      a.PurchaseOrderType,
      a.PurchaseOrderDate,
      b.PurchaseRequisition,
      //  b.PurchaseRequisitionItem,

      b.PurchasingDocument,
      //  b.PurchasingDocumentItem,
      b.PurchaseRequisitionReleaseDate,
      b.PurchasingOrganization,
      b.PurchasingGroup,
      b.Plant,
      b.CompanyCode,
      c.PurchasingDocumentTypeName,
      count(*)                                                                     as totalrec,


      dats_days_between( b.PurchaseRequisitionReleaseDate , a.PurchaseOrderDate  ) as lead_days


      // cast(cast(cast(dats_days_between(  a.PurchaseOrderDate , b.PurchaseRequisitionReleaseDate )
      // as abap.int1) as abap.char( 3 )) as abap.numc( 3 ))
      // as lead_days

}

/*where
      c.PurchasingDocumentTypeName <> 'Transportation PR'
  and c.PurchasingDocumentTypeName <> 'Pur. Requisition'
*/
group by

  a.PurchaseOrder,
  a.PurchaseOrderType,
  a.PurchaseOrderDate,
  b.PurchaseRequisition,
  //   b.PurchaseRequisitionItem,

  b.PurchasingDocument,
  //  b.PurchasingDocumentItem,
  b.PurchaseRequisitionReleaseDate,
  b.PurchasingOrganization,
  b.PurchasingGroup,
  b.Plant,
  b.CompanyCode,
  c.PurchasingDocumentTypeName
