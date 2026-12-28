@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'for rabill Retention amt calcultion'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root  view entity ZRABILL_Retention2 as select from ZRABILL_Retention1 as a
left outer join ZMM_SCP_TNC_CDS1 as c on a.ebeln = c.Ebeln
left outer join ZMM_MAS1_BASIC as bb on a.ebeln = bb.Ebeln and a.bill = bb.RaBillNo

//left outer join ZMM_RABILL_PAY_ABSTRACT_FINAL1 as bb on a.ebeln = bb.Ebeln and a.bill = bb.RaBillNo
{
    key a.ebeln,
    a.bill,
    bb.PaMasterDescription,
    ( cast( a.ret as  abap.dec( 13, 2 ) ) *  cast( c.Zret as  abap.dec( 13, 2 ) ) ) / 100 as retper,
    bb.ItemCode
} where bb.ItemCode = 'REWO'
