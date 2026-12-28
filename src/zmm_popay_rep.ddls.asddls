@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO to Pay Report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_POPAY_REP as select from     I_PurchaseOrderAPI01     as a
    left outer join I_PurchaseOrderItemAPI01 as b on a.PurchaseOrder = b.PurchaseOrder
    left outer join I_Plant                        as c on b.Plant = c.Plant

{

  key b.PurchaseOrder,
  key b.PurchaseOrderItem,
      b.Plant,
      c.PlantName,
      b.CompanyCode,
      a.CreationDate,
      a.CreatedByUser,
      a.PurchasingOrganization,
      b.Material,
      b.PurchaseOrderQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit' 
      b.OrderQuantity,
      a.PurchasingGroup

} where b.PurchasingDocumentDeletionCode <> 'L'
