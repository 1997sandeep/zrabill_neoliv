@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RABILL Advice for tax'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZRABILL_ADVICE_TAX as select from ZMM_RABILL_PAY_DEDUCTION_CV
{
    key RaBillNo,
        key Ebeln,
        zcurr,
        @Semantics.amount.currencyCode: 'zcurr'
        Tax,
        left(RaBillNo ,10) as rabilno,
        right(RaBillNo ,1) as rabilladvno
      
    
}
