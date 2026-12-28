@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR Report'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZPR_DATA_CDS as select from I_PurchaseRequisitionItemAPI01 as a
left outer join I_PurchasingGroup as b on b.PurchasingGroup = a.PurchasingGroup
//left outer join I_PurchaseReqnItemTP as b on b.PurchasingGroup = a.PurchasingGroup
left outer join I_PurReqnAcctAssgmtAPI01 as c on c.PurchaseRequisition = a.PurchaseRequisition
                                             and c.PurchaseRequisitionItem = a.PurchaseRequisitionItem
                                             
{
   key a.PurchaseRequisition,
   key a.PurchaseRequisitionItem,
   a.Material,
   a.Plant,
   a.PurchaseRequisitionItemText as short_text,
   a.PurchasingGroup,
   b.PurchasingGroupName,
   c.WBSElementExternalID_2,
   a.BaseUnit,
   @Semantics.quantity.unitOfMeasure: 'BaseUnit'
   a.RequestedQuantity
   
}
