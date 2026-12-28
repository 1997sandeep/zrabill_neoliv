@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@EndUserText.label: 'PR to PO Release Time'
define root view entity ZMM_PR_PO_LEAD_TIME2
//  with parameters
//    s_frmDt1 : matdoc.budat,
//     s_toDt1  : matdoc.budat
  as select from ZMM_PR_PO_LEAD_TIME1
//  ( s_frmDt: $parameters.s_frmDt1, s_toDt: $parameters.s_toDt1 ) 
  as a
{
  key a.PurchaseOrder,
      a.PurchaseOrderType,
       a.PurchasingDocumentTypeName,
      a.PurchaseOrderDate,
      a.PurchaseRequisition,
    //  a.PurchaseRequisitionItem,

      a.PurchasingDocument,
    //  a.PurchasingDocumentItem,
      a.PurchaseRequisitionReleaseDate,
      a.PurchasingOrganization,
      a.PurchasingGroup,
      a.Plant,
      a.CompanyCode,
      a.lead_days,
      'More than 15 days   ' as bucket,
      1           as BucketCount
      //    1 as bucket0_5,
      //    0 as bucket5_10,
      //    0 as bucket10_15,
      //    0 as bucket_15
      //
}
where
  (
    a.lead_days > 15
  )


//group by
//  a.PurchaseOrder,
//  a.PurchaseOrderType,
//  a.PurchaseOrderDate,
//  a.PurchaseRequisition,
//  a.PurchaseRequisitionItem,
//
//  a.PurchasingDocument,
//  a.PurchasingDocumentItem,
//  a.PurchaseRequisitionReleaseDate,
//  a.PurchasingOrganization,
//  a.PurchasingGroup,
//  a.Plant,
//  a.CompanyCode,
//  a.lead_days,
//   bucket,
//  BucketCount


union select from ZMM_PR_PO_LEAD_TIME1
//( s_frmDt: $parameters.s_frmDt1, s_toDt: $parameters.s_toDt1 )
 as a

{
  key a.PurchaseOrder,
      a.PurchaseOrderType,
      a.PurchasingDocumentTypeName,
      a.PurchaseOrderDate,
      a.PurchaseRequisition,
    //  a.PurchaseRequisitionItem,

      a.PurchasingDocument,
    //  a.PurchasingDocumentItem,
      a.PurchaseRequisitionReleaseDate,
      a.PurchasingOrganization,
      a.PurchasingGroup,
      a.Plant,
      a.CompanyCode,
      a.lead_days,
      'Within 6 to 10 days' as bucket,
      1            as BucketCount

}

where
  (
    a.lead_days between 6 and 10
  )

//group by
//  a.PurchaseOrder,
//  a.PurchaseOrderType,
//  a.PurchaseOrderDate,
//  a.PurchaseRequisition,
//  a.PurchaseRequisitionItem,
//
//  a.PurchasingDocument,
//  a.PurchasingDocumentItem,
//  a.PurchaseRequisitionReleaseDate,
//  a.PurchasingOrganization,
//  a.PurchasingGroup,
//  a.Plant,
//  a.CompanyCode,
//  a.lead_days,
//  bucket,
//  BucketCount

union select from ZMM_PR_PO_LEAD_TIME1
//( s_frmDt: $parameters.s_frmDt1, s_toDt: $parameters.s_toDt1 )
 as a

{
  key a.PurchaseOrder,
      a.PurchaseOrderType,
      a.PurchasingDocumentTypeName,
      a.PurchaseOrderDate,
      a.PurchaseRequisition,
      // a.PurchaseRequisitionItem,

      a.PurchasingDocument,
      // a.PurchasingDocumentItem,
      a.PurchaseRequisitionReleaseDate,
      a.PurchasingOrganization,
      a.PurchasingGroup,
      a.Plant,
      a.CompanyCode,
      a.lead_days,
      'Within 11 to 15 days' as bucket,
      1             as BucketCount

}

where
  (
    a.lead_days between 11 and 15
  )

//group by
//  a.PurchaseOrder,
//  a.PurchaseOrderType,
//  a.PurchaseOrderDate,
//  a.PurchaseRequisition,
//  a.PurchaseRequisitionItem,
//
//  a.PurchasingDocument,
//  a.PurchasingDocumentItem,
//  a.PurchaseRequisitionReleaseDate,
//  a.PurchasingOrganization,
//  a.PurchasingGroup,
//  a.Plant,
//  a.CompanyCode,
//  a.lead_days,
//   bucket,
//  BucketCount
 

union select from ZMM_PR_PO_LEAD_TIME1
//( s_frmDt: $parameters.s_frmDt1, s_toDt: $parameters.s_toDt1 ) 
as a

{
  key a.PurchaseOrder,
      a.PurchaseOrderType,
      a.PurchasingDocumentTypeName,
      a.PurchaseOrderDate,
      a.PurchaseRequisition,
      // a.PurchaseRequisitionItem,

      a.PurchasingDocument,
      // a.PurchasingDocumentItem,
      a.PurchaseRequisitionReleaseDate,
      a.PurchasingOrganization,
      a.PurchasingGroup,
      a.Plant,
      a.CompanyCode,
      a.lead_days,
      'Within 0 to 5 days' as bucket,
      1            as BucketCount
}

where
  (
      a.lead_days is null
    or(
      a.lead_days between 0 and 5
    )
  )


//group by
//  a.PurchaseOrder,
//  a.PurchaseOrderType,
//  a.PurchaseOrderDate,
//  a.PurchaseRequisition,
//  a.PurchaseRequisitionItem,
//
//  a.PurchasingDocument,
//  a.PurchasingDocumentItem,
//  a.PurchaseRequisitionReleaseDate,
//  a.PurchasingOrganization,
//  a.PurchasingGroup,
//  a.Plant,
//  a.CompanyCode,
//  a.lead_days,
//   bucket,
//  BucketCount
