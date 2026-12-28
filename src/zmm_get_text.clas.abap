CLASS zmm_get_text DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS:get_text IMPORTING lv_po   TYPE ebeln
                                     lv_item TYPE ebelp
                                     lv_textid type string
                           RETURNING VALUE(lv_text) TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZMM_GET_TEXT IMPLEMENTATION.


  METHOD get_text.
    DATA : lv_url      TYPE string.
*    DATA : lv_url11      TYPE string.
    lv_url =  'https://my416585-api.s4hana.cloud.sap/sap/opu/odata4/sap/api_purchaseorder_2/srvd_a2x/sap/purchaseorder/0001/PurchaseOrderItemNote'.
    CONCATENATE lv_url '/' lv_po '/' lv_item'/F01/EN' INTO DATA(lv_url1).CONDENSE lv_url1.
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
    lv_text =  wa_data-plainlongtext.
  ENDMETHOD.
ENDCLASS.
