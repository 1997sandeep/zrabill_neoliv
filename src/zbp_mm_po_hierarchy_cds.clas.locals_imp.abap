CLASS lhc_ZMM_PO_HIERARCHY_CDS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  Private SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zmm_po_hierarchy_cds RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zmm_po_hierarchy_cds.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zmm_po_hierarchy_cds.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zmm_po_hierarchy_cds.

    METHODS read FOR READ
      IMPORTING keys FOR READ zmm_po_hierarchy_cds RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zmm_po_hierarchy_cds.


ENDCLASS.

CLASS lhc_ZMM_PO_HIERARCHY_CDS IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.


loop at entities INTO data(ls_entities).

**DATA : lv_url      TYPE string VALUE 'https://neoliv-cpi-g6pp1z6s.it-cpi026-rt.cfapps.eu10-002.hana.ondemand.com/http/createPO',
**           lv_username TYPE c VALUE 'sb-7e22abd9-f081-4ac3-ae84-1259a47d8124!b516923|it-rt-neoliv-cpi-g6pp1z6s!b410603',
**           lv_password TYPE n VALUE '82c75aa1-9183-4a6c-930e-d0f08422dc8f$Oywb-IuQ0KPBzBmGGpfWle1hC06gBQiKo9_vKNmWRo8='.
**
**try.
**   DATA(lo_http_destination) =    cl_http_destination_provider=>create_by_url( lv_url ).
**        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .
**        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
**        lo_web_http_request->set_header_fields( VALUE #(
***      (  name = 'APIKey' value = lv_api_key )
**      (  name = 'DataServiceVersion' value = '2.0' )
**      (  name = 'Accept' value = 'application/json' )
**      (  name  = 'Authorization'
**      value = 'Basic c2ItN2UyMmFiZDktZjA4MS00YWMzLWFlODQtMTI1OWE0N2Q4MTI0IWI1MTY5MjN8aXQtcnQtbmVvbGl2LWNwaS1nNnBwMXo2cyFiNDEwNjAzOjgyYzc1YWExLTkxODMtNGE2Yy05MzBlLWQwZjA4NDIyZGM4ZiRPeXdiLUl1UTBLUEJ6Qm1HR3BmV2xlMWhDMDZnQlFpS285X3ZLTm1XUm84PQ==' )
**       ) ).
**
**       data : lv_params type string.
**       lv_params =  ls_entities-FileContents.
**        lo_web_http_request->set_text( lv_params ) .
**        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
**        DATA(lv_response) = lo_web_http_response->get_text( ).
**
**CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
**        "error handling
**    ENDTRY.

DATA : lv_url      TYPE string VALUE 'https://neoliv-cpi-g6pp1z6s.it-cpi026-rt.cfapps.eu10-002.hana.ondemand.com/http/createPO',
           lv_username TYPE c VALUE 'sb-7e22abd9-f081-4ac3-ae84-1259a47d8124!b516923|it-rt-neoliv-cpi-g6pp1z6s!b410603',
           lv_password TYPE n VALUE '82c75aa1-9183-4a6c-930e-d0f08422dc8f$Oywb-IuQ0KPBzBmGGpfWle1hC06gBQiKo9_vKNmWRo8='.
TRY.
   DATA(lo_http_destination) =    cl_http_destination_provider=>create_by_url( lv_url ).
        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
*      (  name = 'APIKey' value = lv_api_key )
      (  name = 'DataServiceVersion' value = '2.0' )
      (  name = 'Accept' value = 'application/json' )
      (  name  = 'Authorization'
      value = 'Basic c2ItN2UyMmFiZDktZjA4MS00YWMzLWFlODQtMTI1OWE0N2Q4MTI0IWI1MTY5MjN8aXQtcnQtbmVvbGl2LWNwaS1nNnBwMXo2cyFiNDEwNjAzOjgyYzc1YWExLTkxODMtNGE2Yy05MzBlLWQwZjA4NDIyZGM4ZiRPeXdiLUl1UTBLUEJ6Qm1HR3BmV2xlMWhDMDZnQlFpS285X3ZLTm1XUm84PQ==' )
       ) ).

       data : lv_params type string.
*lv_params =  '{ "PurchaseOrderType": "ZP05", "CompanyCode": "1100", "PurchasingOrganization": "1000", "PurchasingGroup": "P11", "Supplier": "0001000000", "ValidityStartDate": "2017-04-13", "ValidityEndDate": "2017-04-13", '
*&& '"_PurchaseOrderItem": [ { "PurchaseOrderItem": "10", "PurchaseOrderItemText": "Flooring Work", "PurgConfigurableItemNumber": "1", "PurgDocAggrgdSubitemCategory": "C", "PurgExternalSortNumber": "1" }, '
*&& '{ "PurchaseOrderItem": "20", "PurchaseOrderItemText": "Tile work", "CompanyCode": "1100", "NetPriceQuantity": 1, "PurchasingParentItem": "10", "GoodsReceiptLatestCreationDate": null, "PurgConfigurableItemNumber": '
*&& '"1.1", "PurgDocAggrgdSubitemCategory": "C", "PurgExternalSortNumber": "1", "PurgDocSubitemCategory": "C" }, { "PurchaseOrderItem": "30", "DocumentCurrency": "INR", "MaterialGroup": "SERADM016", "Material": "1600000034", '
*&& '"MaterialType": "ZSUB", "ManufacturerMaterial": "1600000034", "PurchaseOrderItemText": "Termination of 4Cx16sqmm Cu Armoured Cab", "ProductTypeCode": "2", "CompanyCode": "1100", "Plant": "1100", "PurchaseOrderQuantityUnit": '
*&& '"EA", "OrderItemQtyToBaseQtyNmrtr": 1, "OrderItemQtyToBaseQtyDnmntr": 1, "NetPriceQuantity": 1, "ConsumptionPosting": "V", "BaseUnit": "EA", "OrderPriceUnit": "EA", "PurchasingParentItem": "20", '
*&& '"GoodsReceiptLatestCreationDate": null, "AccountAssignmentCategory": "P", "NetAmount": 9000, "GrossAmount": 9000, "OrderQuantity": 60, "NetPriceAmount": 150, "OrderPriceUnitToOrderUnitNmrtr": 1, '
*&& '"OrdPriceUnitToOrderUnitDnmntr": 1, "TaxCode": "AC", "PurgConfigurableItemNumber": "1.1.1", "PurgDocAggrgdSubitemCategory": "", "PurgExternalSortNumber": "1", "PurgDocSubitemCategory": "C", "ReferenceDocumentItem": '
*&& '"0", "_PurOrdAccountAssignment": [ { "PurchaseOrderItem": "20", "AccountAssignmentNumber": "01", "WBSElementExternalID": "R-MZBAN.T01.AF.FF" } ], "_PurchaseOrderScheduleLineTP": [ { "PurchaseOrderItem": "20", '
*&& '"PerformancePeriodStartDate": "2025-01-01", "PerformancePeriodEndDate": "2026-04-15" } ] }, { "PurchaseOrderItem": "40", "DocumentCurrency": "INR", "MaterialGroup": "SERADM016", "Material": "1600000030", "MaterialType": '
*&& '"ZSUB", "ManufacturerMaterial": "1600000030", "PurchaseOrderItemText": "Fixing of Tubelight Fixtures", "ProductTypeCode": "2", "CompanyCode": "1100", "Plant": "1100", "PurchaseOrderQuantityUnit": "EA", '
*&& '"OrderItemQtyToBaseQtyNmrtr": 1, "OrderItemQtyToBaseQtyDnmntr": 1, "NetPriceQuantity": 1, "ConsumptionPosting": "V", "BaseUnit": "EA", "OrderPriceUnit": "EA", "PurchasingParentItem": "20", '
*&& '"GoodsReceiptLatestCreationDate": null, "AccountAssignmentCategory": "P", "NetAmount": 3800, "GrossAmount": 3800, "OrderQuantity": 38, "NetPriceAmount": 100, "OrderPriceUnitToOrderUnitNmrtr": 1, '
*&& '"OrdPriceUnitToOrderUnitDnmntr": 1, "TaxCode": "AI", "PurgDocPriceDate": "2024-12-20", "PurgConfigurableItemNumber": "1.1.2", "PurgExternalSortNumber": "2", "PurgDocSubitemCategory": "C", "_PurOrdAccountAssignment": '
*&& '[ { "PurchaseOrderItem": "30", "AccountAssignmentNumber": "01", "WBSElementExternalID": "R-MZBAN.T01.AF.FF" } ], "_PurchaseOrderScheduleLineTP": [ { "PurchaseOrderItem": "30", "PerformancePeriodStartDate": "2025-01-01", '
*&& '"PerformancePeriodEndDate": "2026-04-15" } ] } ] }'.
lv_params = ls_entities-FileContents.

        lo_web_http_request->set_text( lv_params ) .
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
        DATA(lv_response) = lo_web_http_response->get_text( ).

              CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

data :     msg         TYPE string.
    CLEAR msg.
*        CONCATENATE <ls_logbook>-equipment ': BreakDown + Total hours > Shift hours' INTO msg SEPARATED BY space.
        msg = lv_response.
        APPEND VALUE #( %key                = ls_entities-%key ) TO reported-zmm_po_hierarchy_cds.
        APPEND VALUE #( %key               = ls_entities-%key
                        %state_area        = 'PO'
                         %msg              = new_message_with_text(
                                    text   = lv_response
                                  severity = if_abap_behv_message=>severity-information )
                      %element-PO = if_abap_behv=>mk-on ) TO reported-zmm_po_hierarchy_cds.


   DATA: lt_messages TYPE TABLE OF messagetyp.



*    DATA: lv_json_string TYPE string.
*             data : ls_result1 type  ls_result.
*
*
*     lv_json_string = lv_response.
*
*    /ui2/cl_json=>deserialize(
*      EXPORTING
*        json        = lv_json_string
*        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*      CHANGING
*        data        = ls_result1
*    ).


endloop.

  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZMM_PO_HIERARCHY_CDS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZMM_PO_HIERARCHY_CDS IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
