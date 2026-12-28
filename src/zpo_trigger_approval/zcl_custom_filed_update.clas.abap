CLASS zcl_custom_filed_update DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
.
    CLASS-METHODS: read_data IMPORTING po1 TYPE vbeln_va.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CUSTOM_FILED_UPDATE IMPLEMENTATION.


 METHOD read_data.


**
**   SELECT SINGLE ReleaseIsNotCompleted  FROM I_PurchaseOrderAPI01 WITH PRIVILEGED ACCESS
**  WHERE PurchaseOrder = @po1 "and ReleaseIsNotCompleted = ''
**  INTO  @DATA(PO).
  """""""" Put the Patch api to update custom fields where Purchase Order Is Released """""
  IF PO1 IS NOT INITIAL .
data : json type string .
json = '{' && |"YY1_PORelease_PDH": "X"| && '}'.
CONDENSE json no-GAPS.

TRY.
DATA(LV_URL) = |https://{ CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_URL(  ) }:443/sap/opu/odata4/sap/api_purchaseorder_2/srvd_a2x/sap/purchaseorder/0001/PurchaseOrder/{ po1 }|.
DATA(LO_HTTP_DESTINATION) = CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( LV_URL ).
DATA(LO_WEB_HTTP_CLIENT1) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ).
DATA(lo_web_http_request1) = lo_web_http_client1->get_http_request( ).

data(syid) = sy-sysid.

if syid = 'KZY'.
lo_web_http_request1->set_authorization_basic( i_username = 'CPI_DEV'
                                               i_password = 'Neoliv_CPI_Communication@2024' ).
lo_web_http_request1->set_header_field( i_name  = 'X-CSRF-Token'
                                        i_value = 'fetch'  ).
 ELSEIF syid = 'MH6'.
 lo_web_http_request1->set_authorization_basic( i_username = 'CPI_PRD'
                                               i_password = 'Neoliv_CPI_Communication@2024' ).
lo_web_http_request1->set_header_field( i_name  = 'X-CSRF-Token'
                                        i_value = 'fetch'  ).
  ENDIF.


DATA(LO_WEB_HTTP_RESPONSE1) = LO_WEB_HTTP_CLIENT1->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
DATA(lv_response1) = lo_web_http_response1->get_header_fields( ).
DATA(lv_COOKIE) = lo_web_http_response1->get_cookies( ).
DATA(token) = VALUE #( lv_response1[ name = 'x-csrf-token' ]-value OPTIONAL ).   "Fetch The Token Then Update


" Create Http destination by url; API Endpoint for API Sandbox

DATA(LV_URLUPDATE) = |https://{ CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_URL(  ) }:443/sap/opu/odata4/sap/api_purchaseorder_2/srvd_a2x/sap/purchaseorder/0001/PurchaseOrder/{ po1 }| .
DATA(LO_HTTP_DESTINATION1) = CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( LV_URLUPDATE ).
DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION1 ).
DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
*lo_web_http_request->set_authorization_basic( i_username = 'CPI_DEV'
*                                              i_password = 'Neoliv_CPI_Communication@2024' ).
 if syid = 'KZY'.
lo_web_http_request1->set_authorization_basic( i_username = 'CPI_DEV'
                                               i_password = 'Neoliv_CPI_Communication@2024' ).
 ELSEIF syid = 'MH6'.
 lo_web_http_request1->set_authorization_basic( i_username = 'CPI_PRD'
                                                i_password = 'Neoliv_CPI_Communication@2024' ).
  ENDIF.

lo_web_http_request->set_header_fields( VALUE #( (  name = 'x-csrf-token' value = token )
                                                 (  name = 'DataServiceVersion' value = '2.0' )
                                                 (  name = 'Accept' value = 'application/json' )
                                                 (  name = 'Content-Type' value = 'application/json' ) ) ).
DATA(cookie11) = lv_COOKIE[ 1 ].
lo_web_http_request->set_cookie( i_domain  = cookie11-domain
                                 i_expires = cookie11-expires
                                 i_name    = cookie11-name
                                 i_path    = cookie11-path
                                 i_secure  = cookie11-secure
                                 i_value   = cookie11-value  ).

CONDENSE json.
lo_web_http_request->set_text( json ).
TRY.
    DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>patch ).
  CATCH CX_WEB_HTTP_CLIENT_ERROR into DATA(lv_exception).
    "handle exception
ENDTRY.
data(status)   =  lo_web_http_response->get_status( ) .
data(Error1)   =  lo_web_http_response->get_text( ) .
CATCH CX_WEB_HTTP_CLIENT_ERROR into lv_exception.
ENDTRY.
CLEAR : JSON .



  ENDIF.


  ENDMETHOD.
ENDCLASS.
