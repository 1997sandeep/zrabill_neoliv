CLASS zmm_po_new DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS:call_bg IMPORTING po TYPE vbeln_va.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZMM_PO_NEW IMPLEMENTATION.


  METHOD call_bg.

    DATA lv_job_text TYPE cl_apj_rt_api=>ty_job_text VALUE 'PO_JOB'.
    DATA lv_template_name TYPE cl_apj_rt_api=>ty_template_name.
    DATA ls_start_info TYPE cl_apj_rt_api=>ty_start_info.
    DATA ls_scheduling_info TYPE cl_apj_rt_api=>ty_scheduling_info.
    DATA ls_end_info TYPE cl_apj_rt_api=>ty_end_info.
    DATA lt_job_parameters TYPE cl_apj_rt_api=>tt_job_parameter_value.
    DATA ls_job_parameters TYPE cl_apj_rt_api=>ty_job_parameter_value.
    DATA ls_value TYPE cl_apj_rt_api=>ty_value_range.
    DATA lv_jobname TYPE cl_apj_rt_api=>ty_jobname.
    DATA lv_jobcount TYPE cl_apj_rt_api=>ty_jobcount.
    DATA lv_status TYPE cl_apj_rt_api=>ty_job_status.
    DATA lv_statustext TYPE cl_apj_rt_api=>ty_job_status_text.
    DATA lv_txt TYPE string.
    DATA ls_ret TYPE bapiret2.

    " Choose the name of the existing job template.
    lv_template_name = 'ZMM_PO_NEW_TEMP'.
    GET TIME STAMP FIELD DATA(ls_ts1).
    " Add 1 hour
    DATA(ls_ts2) = cl_abap_tstmp=>add( tstmp = ls_ts1
                                       secs  = 30 ).

    ls_start_info-timestamp = ls_ts2.
    ls_job_parameters-name = 'PO'.

    ls_value-sign = 'I'.
    ls_value-option = 'EQ'.
    ls_value-low = po.
    APPEND ls_value TO ls_job_parameters-t_value.

    APPEND ls_job_parameters TO lt_job_parameters.
    CLEAR ls_job_parameters.
 data et_message   type table of BAPIRET2.

    TRY.
        cl_apj_rt_api=>schedule_job(
            EXPORTING
              iv_job_template_name   = lv_template_name
              iv_job_text            = lv_job_text
              is_start_info          = ls_start_info
              is_scheduling_info     = ls_scheduling_info
              is_end_info            = ls_end_info
              it_job_parameter_value = lt_job_parameters
            IMPORTING
              ev_jobname             = lv_jobname
              ev_jobcount            = lv_jobcount
              et_message             = et_message
          ).
      CATCH cx_apj_rt INTO DATA(exc).

    ENDTRY.

  ENDMETHOD.


  METHOD if_apj_dt_exec_object~get_parameters.
    et_parameter_def = VALUE #( datatype       = 'C'
                                changeable_ind = abap_true
                              ( selname       = 'PO'
                                kind          = if_apj_dt_exec_object=>parameter
                                param_text    = 'Purchase Order No'
                                length        = 10
                                lowercase_ind = abap_true
                                mandatory_ind = abap_true )
                               ).
    et_parameter_val = VALUE #( sign   = 'I'
                                option = 'EQ'
                             ( selname = 'PO' low = abap_true ) ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    DATA lv_po TYPE c LENGTH 10.
    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'PO'.
          lv_po = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    IF lv_po IS NOT INITIAL.

      DATA:it_po_data TYPE STANDARD TABLE OF zpo_data1,
           wa_po_data TYPE zpo_data1.
      SELECT SINGLE PurchaseOrderType,purchasingprocessingstatus,ReleaseIsNotCompleted FROM i_purchaseorderapi01
      WHERE PurchaseOrder = @lv_po INTO ( @DATA(lv_type),@DATA(lv_status),@DATA(lv_status2) ) .
      SELECT MAX( version ) FROM zpo_data1 WHERE PurchaseOrder = @lv_po INTO @DATA(lv_ver) .
        lv_ver = lv_ver + 1.
      IF lv_status = '05' AND ( lv_type = 'ZP03' OR lv_type = 'ZP04' ).
        SELECT PurchaseOrder,
           @lv_ver  AS version,
           purchaseorderitem,
           material,
            yy1_taxrate_pdi,
           purchaseorderitemtext,
           PurchasingDocumentDeletionCode,
           ProductPurchasePointsQtyUnit AS  qtyunit,
           purchaseorderquantityunit AS uom,
           baseunit,
           'INR' AS zcurr,
           br_ncm,
           NetPriceAmount,
           OrderQuantity
           FROM I_PurchaseOrderItemAPI01  WHERE PurchaseOrder = @lv_po INTO TABLE @DATA(it_po).
        IF sy-subrc IS INITIAL.

**Get Long text*********************
          DATA : lv_url      TYPE string.
          lv_url =  'https://my416585-api.s4hana.cloud.sap/sap/opu/odata4/sap/api_purchaseorder_2/srvd_a2x/sap/purchaseorder/0001/PurchaseOrderItemNote'.
          CONCATENATE lv_url '/' lv_po '/10/F01/EN' INTO DATA(lv_url1).CONDENSE lv_url1.
          DATA(lv_username) = 'CPI_DEV'.
          DATA(lv_password) = 'Neoliv_CPI_Communication@2024'.
          TRY.
              DATA(http_client) = cl_web_http_client_manager=>create_by_http_destination(
                             i_destination =  cl_http_destination_provider=>create_by_url( i_url = lv_url1 ) ).
            CATCH cx_web_http_client_error
                    cx_http_dest_provider_error.
              "handle exception
          ENDTRY.
          http_client->get_http_request( )->set_authorization_basic(
              i_username = 'CPI_DEV'
              i_password = 'Neoliv_CPI_Communication@2024' ).

          http_client->accept_cookies( abap_true ).

*GET Operation - X-CSRF-TOKEN and COOKIE

          DATA(lo_request) = http_client->get_http_request( ).
          DATA(lt_header_fields0) = lo_request->get_header_fields( ).

*Get x-csrf-token
          lo_request->set_header_fields( VALUE #( (  name = 'Content-Type' value = 'application/json' )
                                                  (  name = 'Accept'       value = '*/*' )
                                                  (  name = 'Connection'   value = 'keep-alive' ) ) ).
*                                            (  name = 'x-csrf-token' value = 'fetch' ) ) ).

*Perform the HTTP GET Request
          TRY.
              DATA(lo_response) = http_client->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error.
          ENDTRY.

*Perform the HTTP GET Request
          TRY.
              lo_response = http_client->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error.
          ENDTRY.
          DATA(lv_response) = lo_response->get_text( ).


          REPLACE ALL OCCURRENCES OF '@odata.context' IN lv_response WITH 'A'.
          REPLACE ALL OCCURRENCES OF '@odata.metadataEtag' IN lv_response WITH 'B'.

          TYPES: BEGIN OF ty_data,
                   a                         TYPE butxt,
                   b                         TYPE butxt,
                   PurchaseOrder             TYPE butxt,
                   PurchaseOrderItem         TYPE butxt,
                   TextObjectType            TYPE butxt,
                   Language                  TYPE butxt,
                   PlainLongText             TYPE string,
                   PurchaseOrderItemUniqueID TYPE butxt,
                 END OF ty_data.
          DATA:wa_data TYPE ty_data.
          CLEAR wa_data.
          /ui2/cl_json=>deserialize( EXPORTING json = lv_response pretty_name = /ui2/cl_json=>pretty_mode-camel_case
             CHANGING data        = wa_data ).
**********************************
          it_po_data = VALUE #(  FOR ls_data IN it_po
                              (   purchaseorder       = ls_data-PurchaseOrder
                                  purchaseorderitem = ls_data-PurchaseOrderItem
                                  material          = ls_data-Material
                                  version           = ls_data-version
                                  uom               = ls_data-uom
*                                  qtyunit           = ls_data-BaseUnit
                                  br_ncm            = ls_data-br_ncm
                                  tax_rate          = ls_data-YY1_TaxRate_PDI
                                  short_text        = ls_data-PurchaseOrderItemText
                                  long_text          = wa_data-plainlongtext
                                  del               = ls_data-PurchasingDocumentDeletionCode
                                  netpriceamount   = ls_data-NetPriceAmount
                                  orderquantity     = ls_data-OrderQuantity
                                   )
           ).

*        DELETE FROM zpo_data1 WHERE purchaseorder IS NOT INITIAL.
          MODIFY  zpo_data1 FROM TABLE @it_po_data.
        ENDIF.
        CLEAR:lv_ver.
        FREE:it_po_data.
   ELSEIF   lv_status = '05' AND ( lv_type = 'ZP05' OR lv_type = 'ZP06' ).

        SELECT PurchaseOrder,
           @lv_ver  AS version,
           purchaseorderitem,
           material,
           PURGCONFIGURABLEITEMNUMBER,
           b~TaxCode,
           igst_rate,
           cgst_rate,
           sgst_rate,
*         yy1_taxrate_pdi,
           purchaseorderitemtext,
           PurchasingDocumentDeletionCode,
           ProductPurchasePointsQtyUnit AS  qtyunit,
           purchaseorderquantityunit AS uom,
           baseunit,
           'INR' AS zcurr,
           br_ncm,
           NetPriceAmount,
           OrderQuantity
           FROM i_purchaseorderitemtp_2 LEFT OUTER join zfit_tax_perc as b on b~taxcode = i_purchaseorderitemtp_2~taxcode
            WHERE PurchaseOrder = @lv_po INTO TABLE @DATA(it_po_srv).
        IF sy-subrc IS INITIAL.

**Get Long text*********************
*          CLEAR:lv_url,lv_url1,lv_username,lv_password.
*          lv_url =  'https://my416585-api.s4hana.cloud.sap/sap/opu/odata4/sap/api_purchaseorder_2/srvd_a2x/sap/purchaseorder/0001/PurchaseOrderItemNote'.
*
*
*          CONCATENATE lv_url '/' lv_po '/10/F01/EN' INTO lv_url1.CONDENSE lv_url1.
*          lv_username = 'CPI_DEV'.
*          lv_password = 'Neoliv_CPI_Communication@2024'.
*
*          TRY.
*              http_client = cl_web_http_client_manager=>create_by_http_destination(
*                             i_destination =  cl_http_destination_provider=>create_by_url( i_url = lv_url1 ) ).
*            CATCH cx_web_http_client_error
*                  cx_http_dest_provider_error.
*              "handle exception
*          ENDTRY.
*
*
*          http_client->get_http_request( )->set_authorization_basic(
*              i_username = 'CPI_DEV'
*              i_password = 'Neoliv_CPI_Communication@2024' ).
*          TRY.
*              http_client->accept_cookies( abap_true ).
*            CATCH cx_web_http_client_error.
*          ENDTRY.
*
**GET Operation - X-CSRF-TOKEN and COOKIE
*
*          lo_request = http_client->get_http_request( ).
*          lt_header_fields0 = lo_request->get_header_fields( ).
*
**Get x-csrf-token
*          lo_request->set_header_fields( VALUE #( (  name = 'Content-Type' value = 'application/json' )
*                                                  (  name = 'Accept'       value = '*/*' )
*                                                  (  name = 'Connection'   value = 'keep-alive' ) ) ).
**                                            (  name = 'x-csrf-token' value = 'fetch' ) ) ).
*
**Perform the HTTP GET Request
*          TRY.
*              lo_response = http_client->execute( if_web_http_client=>get ).
*            CATCH cx_web_http_client_error.
*          ENDTRY.
*
*
**Perform the HTTP GET Request
*ā
*
*          TRY.
*              lo_response = http_client->execute( if_web_http_client=>get ).
*            CATCH cx_web_http_client_error.
*          ENDTRY.
*          lv_response = lo_response->get_text( ).
*
*
*          REPLACE ALL OCCURRENCES OF '@odata.context' IN lv_response WITH 'A'.
*          REPLACE ALL OCCURRENCES OF '@odata.metadataEtag' IN lv_response WITH 'B'.
*
*          CLEAR wa_data.
*          /ui2/cl_json=>deserialize( EXPORTING json = lv_response pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*             CHANGING data        = wa_data ).
**********************************
          it_po_data = VALUE #(  FOR ls_data_srv IN it_po_srv
                              (   purchaseorder       = ls_data_srv-PurchaseOrder
                                  purchaseorderitem = ls_data_srv-PurchaseOrderItem
                                  material          = ls_data_srv-Material
                                  version           = ls_data_srv-version
                                  igst_rate           = ls_data_srv-igst_rate
                                  cgst_rate           = ls_data_srv-cgst_rate
                                  sgst_rate           = ls_data_srv-sgst_rate
                                  uom               = ls_data_srv-uom
                                  hirachy           = ls_data_srv-PURGCONFIGURABLEITEMNUMBER
                                  br_ncm            = ls_data_srv-br_ncm
                                  short_text        = ls_data_srv-PurchaseOrderItemText
                                  long_text =       zmm_get_text=>get_text( EXPORTING
                                                           lv_po = ls_data_srv-PurchaseOrder
                                                           lv_item = ls_data_srv-PurchaseOrderItem
                                                           lv_textid = 'F01' )

                                  del               = ls_data_srv-PurchasingDocumentDeletionCode
                                  netpriceamount   = ls_data_srv-NetPriceAmount
                                  orderquantity     = ls_data_srv-OrderQuantity
                                   )
           ).

*        DELETE FROM zpo_data1 WHERE purchaseorder IS NOT INITIAL.
          MODIFY  zpo_data1 FROM TABLE @it_po_data.
        ENDIF.
        CLEAR:lv_ver.
        FREE:it_po_data.

      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
DATA lv_job_text TYPE cl_apj_rt_api=>ty_job_text VALUE 'PO_JOB'.
    DATA lv_template_name TYPE cl_apj_rt_api=>ty_template_name.
    DATA ls_start_info TYPE cl_apj_rt_api=>ty_start_info.
    DATA ls_scheduling_info TYPE cl_apj_rt_api=>ty_scheduling_info.
    DATA ls_end_info TYPE cl_apj_rt_api=>ty_end_info.
    DATA lt_job_parameters TYPE cl_apj_rt_api=>tt_job_parameter_value.
    DATA ls_job_parameters TYPE cl_apj_rt_api=>ty_job_parameter_value.
    DATA ls_value TYPE cl_apj_rt_api=>ty_value_range.
    DATA lv_jobname TYPE cl_apj_rt_api=>ty_jobname.
    DATA lv_jobcount TYPE cl_apj_rt_api=>ty_jobcount.
    DATA lv_status TYPE cl_apj_rt_api=>ty_job_status.
    DATA lv_statustext TYPE cl_apj_rt_api=>ty_job_status_text.
    DATA lv_txt TYPE string.
    DATA ls_ret TYPE bapiret2.

    " Choose the name of the existing job template.
    lv_template_name = 'ZMM_PO_NEW_TEMP'.
    GET TIME STAMP FIELD DATA(ls_ts1).
    " Add 1 hour
    DATA(ls_ts2) = cl_abap_tstmp=>add( tstmp = ls_ts1
                                       secs  = 30 ).

    ls_start_info-timestamp = ls_ts2.
    ls_job_parameters-name = 'PO'.

    ls_value-sign = 'I'.
    ls_value-option = 'EQ'.
    ls_value-low = '1234567890'.
    APPEND ls_value TO ls_job_parameters-t_value.

    APPEND ls_job_parameters TO lt_job_parameters.
    CLEAR ls_job_parameters.
 data et_message   type table of BAPIRET2.

    TRY.
        cl_apj_rt_api=>schedule_job(
            EXPORTING
              iv_job_template_name   = lv_template_name
              iv_job_text            = lv_job_text
              is_start_info          = ls_start_info
              is_scheduling_info     = ls_scheduling_info
              is_end_info            = ls_end_info
              it_job_parameter_value = lt_job_parameters
            IMPORTING
              ev_jobname             = lv_jobname
              ev_jobcount            = lv_jobcount
              et_message             = et_message
          ).
      CATCH cx_apj_rt INTO DATA(exc).

    ENDTRY.


  ENDMETHOD.
ENDCLASS.
