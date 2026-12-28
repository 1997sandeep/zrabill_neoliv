@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS For Po File Data'
define root view entity ZMM_PO_FILE_CDS as select from  I_PurchaseOrderAPI01 as A 
                                          left outer join  zmm_po_file as B on A.PurchaseOrder = B.purchaseorder
//composition of target_data_source_name as _association_name
{
    key A.PurchaseOrder,
    key B.version,
    key B.version2,
        B.file_contents
   
}
