@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Purchased qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_BUD_QTY_CDS_2 as select from ZPO_BUDGET_VALIDATION_PUR as a
//                                       left outer join I_PurchaseOrderItemAPI01 as c on  c.BaseUnit = a.BaseUnit and c.MaterialGroup = a.ProductGroup
//                                                                       and c.PurchaseOrderCategory = 'F' and c.AccountAssignmentCategory = 'Q'
//                                                                        and c.PurchasingDocumentDeletionCode <> 'L'and c.Material = a.Product  
{
//    key a.Product,
//    key a.BaseUnit,
   key a.ProductGroup,
//       a.SizeOrDimensionText,
    cast( sum( a.OrderQuantity  ) as abap.dec( 13, 2 ) ) as OrderQuantity
//    cast( c.OrderQuantity as abap.dec( 13, 2 ) )  *  cast(a.SizeOrDimensionText as abap.dec( 10 , 2 ) ) as OrderQuantity
} //where a.SizeOrDimensionText <> '0'
group by // a.Product,
//    a.BaseUnit,
    a.ProductGroup,
    a.SizeOrDimensionText
