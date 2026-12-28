CLASS zcl_api_poitemtext DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
 TYPES : BEGIN OF ty1,
        LongText TYPE string ,
        LongTextID TYPE string,
        END OF ty1 .


 CLASS-data : it TYPE table of ty1 ,
        WA TYPE TY1 .

       CLASS-METHODS: create_client
      IMPORTING url           TYPE string
      RETURNING VALUE(result) TYPE REF TO if_web_http_client
      RAISING   cx_static_check .


    CLASS-METHODS :   po_text
      IMPORTING VALUE(PO) TYPE ebeln
      VALUE(poitem) TYPE ebelp
      EXPORTING VALUE(IT) LIKE IT ,
 get_data_json1
  IMPORTING VALUE(variable) TYPE any OPTIONAL
            VALUE(im_inpu)  TYPE any OPTIONAL
  EXPORTING VALUE(im_exp)   TYPE any  .
  PROTECTED SECTION.
  PRIVATE SECTION.


ENDCLASS.



CLASS ZCL_API_POITEMTEXT IMPLEMENTATION.


  METHOD get_data_json1.
  FIELD-SYMBOLS <data>  TYPE any.
FIELD-SYMBOLS <field> TYPE any.
ASSIGN im_inpu TO <field>.
IF <field> IS ASSIGNED.
ASSIGN <field>->* TO <field>.
ASSIGN COMPONENT variable OF STRUCTURE <field> TO <data>.
IF <data> IS ASSIGNED .
ASSIGN <data>->* TO <field>.
im_exp = <field>.
ENDIF.
ENDIF.

  ENDMETHOD.


    METHOD create_client.
  DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).

  ENDMETHOD.


  METHOD po_text.
  DATA : get_url TYPE string .
DATA : user TYPE string .
DATA : pass TYPE string .
DATA: lv_url TYPE string .


lv_url   =  'https://' && cl_abap_context_info=>get_system_url(  ) .


*get_url = |{ lv_url }/sap/opu/odata4/sap/api_purchaserequisition_2/srvd_a2x/sap/purchaserequisition/0001/PurchaseReqnItem/{ po }/{ poitem }/_PurchaseReqnItemText| .
get_url = |{ lv_url }/sap/opu/odata/sap/API_PURCHASEORDER_PROCESS_SRV/A_PurchaseOrderItemNote?$filter=PurchaseOrder%20eq%20%27{ po }%27%20and%20PurchaseOrderItem%20eq%20%27{ poitem }| &&
|%27%20and%20Language%20eq%20%27EN%27%20and%20(TextObjectType%20eq%20%27F01%27%20or%20TextObjectType%20eq%20%27F03%27)| .

user = 'CPI_DEV'.
pass = 'Neoliv_CPI_Communication@2024'.

TRY.
    DATA(client) = zcl_api_poitemtext=>create_client( get_url ).
  CATCH cx_static_check.
ENDTRY.

DATA(req) = client->get_http_request(  ).
req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
req->set_content_type( 'application/json' ).
req->set_authorization_basic( i_username = user i_password = pass ).

DATA: result911 TYPE string.
TRY.
    result911 = client->execute( if_web_http_client=>get )->get_text( ).
  CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
ENDTRY.
TRY.
    client->close(  ) .
  CATCH cx_web_http_client_error.
ENDTRY.

DATA plainlongtext TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <data>   TYPE data,
      <field1> TYPE any,
      <field2> TYPE any,
      <field3> TYPE any,
      <field>  TYPE any .
     data : plaintext1 type string ,
      plaintext2 type string .

DATA(lr_res) = /ui2/cl_json=>generate( json = result911 ).
IF lr_res IS BOUND.
ASSIGN lr_res->* TO <data>.
IF <data> IS ASSIGNED.
       ASSIGN COMPONENT `d` OF STRUCTURE <data> TO <field>.
       IF <field> IS ASSIGNED .
         ASSIGN <field>->* TO <field>.
         ASSIGN COMPONENT 'results' OF STRUCTURE <field> TO <data>.
         ASSIGN <data>->* TO <data>.
         LOOP AT <data> ASSIGNING FIELD-SYMBOL(<fs>)  .
           get_data_json1( EXPORTING im_inpu  = <fs>
                                            variable = 'TextObjectType'
                                  IMPORTING im_exp   = wa-longtextid  ).
           get_data_json1( EXPORTING im_inpu  = <fs>
                                           variable = 'PlainLongText'
                                 IMPORTING im_exp   = wa-longtext  ).
           APPEND wa TO  it.
           CLEAR :  wa   .
         ENDLOOP .
       ENDIF.
     ENDIF.
enDIF.

  ENDMETHOD.
ENDCLASS.
