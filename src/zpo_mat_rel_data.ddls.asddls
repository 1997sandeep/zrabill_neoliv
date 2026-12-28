@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Released DATA'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

@UI.headerInfo: { typeName:'Material PO Version Data' ,typeNamePlural: 'Material PO Version Data',
   title: {
        type: #STANDARD,
        label: 'Material Po Version Data'  
    }
}
define  view entity ZPO_MAT_REL_DATA as select from zpo_data1

{ @UI.facet: [{
     
      purpose: #STANDARD,
      position: 10,
      label: 'Po Version Details',
      type:#IDENTIFICATION_REFERENCE    
  }]

  @UI.lineItem: [{ position: 10 ,emphasized: true ,label: 'PO No'}] 
   @UI.selectionField: [{ position: 10}]
   @UI.identification: [{ position: 10  }]
    key purchaseorder,
     @UI.lineItem: [{ position: 10.5, emphasized: true }]
     @UI.selectionField: [{ position: 20}]
    key version,
     @UI.lineItem: [{ position: 11, emphasized: true}]
     @UI.identification: [{ position: 11  }]
   key purchaseorderitem,
     @UI.lineItem: [{ position: 12, emphasized: true}]
     @UI.identification: [{ position: 20  }]
    material,
    @Semantics.amount.currencyCode: 'zcurr'
    qtyunit,
     @UI.lineItem: [{ position: 15.5, emphasized: true}]
    uom,
     @UI.lineItem: [{ position: 17, emphasized: true,label: 'HSN/SAC'}]
    br_ncm,
    
    zcurr,
     @UI.lineItem: [{ position: 18, emphasized: true,label: 'Delete'}]
    del,
     @UI.lineItem: [{ position: 16, emphasized: true}]
    short_text,
     @UI.lineItem: [{ position: 17.5, emphasized: true}]
     @UI.identification: [{ position: 30 ,label: 'Long Text' }]
    long_text,
     @UI.lineItem: [{ position: 17, emphasized: true}]
    tax_rate,
     @UI.lineItem: [{ position: 14, emphasized: true,label: 'Rate'}]
     @Semantics.amount.currencyCode: 'zcurr'
    netpriceamount,
     @UI.lineItem: [{ position: 15, emphasized: true,label: 'Quantity'}]
      @Semantics.amount.currencyCode: 'zcurr'
    orderquantity
  }
