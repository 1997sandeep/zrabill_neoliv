@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report1'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_REP
  as select from    I_PurchaseRequisitionAPI01     as a
    left outer join I_PurchaseRequisitionItemAPI01 as b on a.PurchaseRequisition = b.PurchaseRequisition
    left outer join I_Plant                        as c on b.Plant = c.Plant

{

  key b.PurchaseRequisition,
  key b.PurchaseRequisitionItem,
      b.Plant,
      c.PlantName,
      b.CompanyCode,
      b.CreatedByUser,
      b.PurchaseRequisitionType,
      b.PurchasingOrganization,
      b.PurchaseReqnCreationDate,
      b.PurchaseRequisitionReleaseDate,
      b.Material,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      b.RequestedQuantity,
      b.BaseUnit,
      b.PurchasingDocument,
      b.PurchasingDocumentItem,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      b.OrderedQuantity

}
