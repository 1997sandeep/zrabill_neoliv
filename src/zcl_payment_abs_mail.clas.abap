CLASS zcl_payment_abs_mail DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
       INTERFACES if_oo_adt_classrun .

       CLASS-METHODS READ_DATA
       importing    DATE      type sy-datum
        RETURNING VALUE(RESULT12) TYPE STRING
         RAISING cx_static_check.

        CLASS-DATA: lx_bcs_mail TYPE REF TO cx_bcs_mail,
                    SY_DT TYPE SY-DATUM.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PAYMENT_ABS_MAIL IMPLEMENTATION.


METHOD if_apj_dt_exec_object~get_parameters.


et_parameter_def = VALUE #(
      ( selname = 'S_ID'    kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 10 param_text = 'My ID'                                      changeable_ind = abap_true )
      ( selname = 'P_DESCR' kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length = 80 param_text = 'My Description'   lowercase_ind = abap_true changeable_ind = abap_true )
      ( selname = 'P_COUNT' kind = if_apj_dt_exec_object=>parameter     datatype = 'I' length = 10 param_text = 'My Count'                                   changeable_ind = abap_true )
      ( selname = 'P_SIMUL' kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length =  1 param_text = 'My Simulate Only' checkbox_ind = abap_true  changeable_ind = abap_true )
    ).


 et_parameter_val = VALUE #(
      ( selname = 'S_ID'    kind = if_apj_dt_exec_object=>select_option sign = 'I' option = 'EQ' low = '4711' )
      ( selname = 'P_DESCR' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = 'My Default Description' )
      ( selname = 'P_COUNT' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = '200' )
      ( selname = 'P_SIMUL' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = abap_true )
    ).




ENDMETHOD.


METHOD if_apj_rt_exec_object~execute.


 TYPES ty_id TYPE c LENGTH 10.

    DATA s_id    TYPE RANGE OF ty_id.
    DATA p_descr TYPE c LENGTH 80.
    DATA p_count TYPE i.
    DATA p_simul TYPE abap_boolean.

    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'S_ID'.
          APPEND VALUE #( sign   = ls_parameter-sign
                          option = ls_parameter-option
                          low    = ls_parameter-low
                          high   = ls_parameter-high ) TO s_id.
        WHEN 'P_DESCR'. p_descr = ls_parameter-low.
        WHEN 'P_COUNT'. p_count = ls_parameter-low.
        WHEN 'P_SIMUL'. p_simul = ls_parameter-low.
      ENDCASE.
    ENDLOOP.
 DATA: date TYPE SY-datum.
    ME->read_data( DATE ).

 ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA: date TYPE SY-datum.
    TRY.
        DATA(return_data) = read_data( DATE = sy-datum ) .
    ENDTRY.
  ENDMETHOD.


METHOD READ_DATA.

""""""""""""""""""""""""""""""""""""case-1 inprocess """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
data amt TYPE p DECIMALS 2.
 SELECT  FROM ZMM_RABILL_PAY_APPROVAL_DSP FIELDS RaBillNo,Levell,Status WHERE Status = 'INPROCESS'    INTO TABLE @data(it).

if it is not INITIAL.
LOOP AT it INTO data(wa).

SELECT SINGLE FROM zmmt_scp_ra_payi FIELDS thisbill WHERE ra_bill_no = @wa-RaBillNo and sr_no_n = '042' INTO  @amt.
SELECT SINGLE FROM ZMM_RABILL_PAYABST_DISPLAY FIELDS Plant WHERE Rabillno = @wa-RaBillNo  INTO  @DATA(plant).

data ab TYPE string.
ab = amt.
        DATA: from_mail(512) TYPE c.
        DATA: cc_mail(512) TYPE c.
        DATA: to_mail(512) TYPE c.
        DATA: to_mail1(512) TYPE c.
        DATA: to_mail2(512) TYPE c.
        DATA: mail(512) TYPE c.
        DATA: companyname(512) TYPE c.
        DATA :  Address TYPE string.
        DATA : Adress1  TYPE STRING .
        DATA  : Adress2 TYPE string.

TYPES : BEGIN OF it_solisti1 ,
        line TYPE c LENGTH 255,
        END OF it_solisti1.

 DATA : i_objtx  TYPE STANDARD TABLE OF it_solisti1,
        i_objtxt TYPE it_solisti1,
        lv TYPE string,
        lv1 TYPE string,
        mail_id(512) TYPE C,
        indctr  TYPE C.
DATA : v_lines_txt TYPE i,
       v_lines_bin TYPE i.

if sy-subrc = 0.

SELECT SINGLE FROM zmmt_scp_pa_appr AS A  FIELDS a~app_level,a~email_id WHERE a~app_level = @wa-Levell and werks = @plant  INTO @data(email).
SELECT SINGLE FROM zpay_mail_tab FIELDS indicator1 WHERE email = @email-email_id and ra_bill_no = @wa-RaBillNo  into @data(ind).


if ind = ''.
        from_mail = 'sap.communication@neoliv.in'.
        to_mail = email-email_id.
   ENDIF.
endif.
if ind =  ''.
DATA : it_tab TYPE TABLE OF  zpay_mail_tab,
       wa_tab TYPE  zpay_mail_tab.
  wa_tab-ra_bill_no = wa-RaBillNo.
  wa_tab-app_level = wa-Levell.
  wa_tab-appr_status = wa-Status.
  wa_tab-email = email-email_id.
  wa_tab-indicator1 = 'X'.
  MODIFY zpay_mail_tab FROM  @wa_tab .
  CLEAR : wa_tab.
 ENDIF.

SELECT SINGLE FROM zmmt_scp_pa_h1 FIELDS ebeln,ra_bill_no,post_date,wekrs, zplant_name,zsupplier_name
 WHERE ra_bill_no = @wa-RaBillNo INTO  @DATA(it1).

    CLEAR: i_objtx.

    i_objtxt-line = '<HTML> <BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<p style="font-family:Calibri;font-size:16;">' 'Dear Sir/Madam,' INTO i_objtxt-line.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    CONCATENATE '<p>' 'Please approve the Payment against Work Order Number-' '<b>' it1-ebeln '</b>'
    'raised for' '<b>' it1-zsupplier_name '</b>' ' at the' '<b>' it1-zplant_name '</b>' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .


    CONCATENATE '<p>' 'This request pertains to RA Bill Advance/RA Bill Number -' '<b>' it1-ra_bill_no '</b>' ', with a total payable amount of' '<b>' ab '</b>'
                '(after deductions and inclusive of applicable taxes).<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .

*      CONCATENATE '<p><b>' 'https://my416585.s4hana.cloud.sap/ui#semappr-display' '</b><p>' INTO i_objtxt-line SEPARATED BY space. ""dev
*    APPEND i_objtxt-line TO i_objtx.
*    CLEAR : i_objtxt .

*    CONCATENATE '<p><b>' 'https://my419699.s4hana.cloud.sap/ui#semappr-display' '</b><p>' INTO i_objtxt-line SEPARATED BY space. ""prd
*    APPEND i_objtxt-line TO i_objtx.
*    CLEAR : i_objtxt .

    CONCATENATE '<p><b><a href="https://my419699.s4hana.cloud.sap/ui#semappr-display">'
             'Click here to open Approval App'
             '</a></b></p>'
    INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .




    CONCATENATE '<p>' 'With Regards,' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .

    CONCATENATE '<p>' 'SAP Support ' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .


    i_objtxt-line = '</body> </html>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    v_lines_txt = lines( i_objtx ).

    LOOP  AT i_objtx INTO i_objtxt .
      IF lv = ''.
        lv = i_objtxt.
      ELSE.
        CONCATENATE lv i_objtxt INTO lv.
        CONDENSE lv .
      ENDIF.
    ENDLOOP.


    TRY.
        DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).
        lo_mail->set_sender( from_mail ).
         lo_mail->add_recipient( to_mail ).
             lo_mail->add_recipient(
*                                iv_address = 'sandeep.singh@highbartech.com'
                                iv_address = 'neoliv.accounts@neoliv.in'
                                iv_copy    = cl_bcs_mail_message=>bcc  ).


        lo_mail->set_subject( |Request for Payment Approval - { it1-ra_bill_no } | ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'
        ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
      CATCH cx_bcs_mail INTO lx_bcs_mail.
ENDTRY.

CLEAR : lv,i_objtxt,i_objtx.


 CLEAR :cc_mail,from_mail ,to_mail,plant,email,ind,wa.
ENDLOOP.
endif.
"""""""""""""""""""""""""""""""""""" end case-1 """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

"""""""""""""""""""""""""""""""""""case-2 reject """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
 SELECT  FROM ZMM_RABILL_PAY_APPROVAL_DSP FIELDS RaBillNo,Levell,Status,Remark WHERE Status = 'REJECT'   INTO TABLE @data(it2).

if it2 is not INITIAL.
 LOOP AT it2 INTO data(wa1).

SELECT SINGLE FROM zmmt_scp_ra_payi FIELDS thisbill WHERE ra_bill_no = @wa1-RaBillNo and sr_no_n = '042' INTO  @amt.
SELECT SINGLE FROM ZMM_RABILL_PAYABST_DISPLAY FIELDS Plant WHERE Rabillno = @wa1-RaBillNo  INTO  @plant.
ab = amt.

if sy-subrc = 0.

SELECT SINGLE FROM zmmt_scp_pa_appr AS A  FIELDS a~app_level,a~email_id WHERE a~app_level = '0' and werks = @plant  INTO @email.
SELECT SINGLE FROM zpay_mail_tab FIELDS reject WHERE email = @email-email_id and ra_bill_no = @wa1-RaBillNo  into @ind.


if ind = ''.
        from_mail = 'sap.communication@neoliv.in'.
        to_mail = email-email_id.
   ENDIF.
endif.
if ind =  ''.
  wa_tab-ra_bill_no = wa1-RaBillNo.
  wa_tab-app_level = wa1-Levell.
  wa_tab-appr_status = wa1-Status.
  wa_tab-email = email-email_id.
  wa_tab-reject = 'X'.
  MODIFY zpay_mail_tab FROM  @wa_tab .
  CLEAR : wa_tab.
 ENDIF.

SELECT SINGLE FROM zmmt_scp_pa_h1 FIELDS ebeln,ra_bill_no,post_date,wekrs, zplant_name,zsupplier_name
 WHERE ra_bill_no = @wa1-RaBillNo INTO  @it1.


     CLEAR: i_objtx.

    i_objtxt-line = '<HTML> <BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<p style="font-family:Calibri;font-size:16;">' 'Dear Sir/Madam,' INTO i_objtxt-line.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    CONCATENATE '<p>' 'We regret to inform you that your payment request against Work Order Number-' '<b>' it1-ebeln '</b>'
    'raised for' '<b>' it1-zsupplier_name '</b>' ' at the' '<b>' it1-zplant_name '</b>'  'has been' '<b>' 'Rejected.' '</b><p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .


    CONCATENATE '<p>' 'This request pertains to RA Bill Advance/RA Bill Number -' '<b>' it1-ra_bill_no '</b>' ', with a total payable amount of' '<b>' ab '</b>'
                '(after deductions and inclusive of applicable taxes).<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .

*      CONCATENATE '<p><b>' 'https://my416585.s4hana.cloud.sap/ui#semappr-display' '</b><p>' INTO i_objtxt-line SEPARATED BY space. ""dev
*    APPEND i_objtxt-line TO i_objtx.
*    CLEAR : i_objtxt .

    CONCATENATE '<p><b>' 'Reason for Rejection:-' '</b>' wa1-Remark '<p>' INTO i_objtxt-line SEPARATED BY space. ""prd
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .

    CONCATENATE '<p><b><a href="https://my419699.s4hana.cloud.sap/ui#ZSO_PAYMENTNEW-Display">'
             'Click here to open Payment Abstract App'
             '</a></b></p>'
    INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .




    CONCATENATE '<p>' 'With Regards,' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .

    CONCATENATE '<p>' 'SAP Support ' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .


    i_objtxt-line = '</body> </html>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    v_lines_txt = lines( i_objtx ).

    LOOP  AT i_objtx INTO i_objtxt .
      IF lv = ''.
        lv = i_objtxt.
      ELSE.
        CONCATENATE lv i_objtxt INTO lv.
        CONDENSE lv .
      ENDIF.
    ENDLOOP.


    TRY.
        lo_mail = cl_bcs_mail_message=>create_instance( ).
        lo_mail->set_sender( from_mail ).
         lo_mail->add_recipient( to_mail ).
*             lo_mail->add_recipient(
**                                iv_address = 'sandeep.singh@highbartech.com'
*                                iv_address = 'neoliv.accounts@neoliv.in'
*                                iv_copy    = cl_bcs_mail_message=>bcc  ).


        lo_mail->set_subject( |Rejection of Payment Approval - { it1-ra_bill_no } | ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'
        ) ).

        lo_mail->send( IMPORTING et_status = lt_status ).
      CATCH cx_bcs_mail INTO lx_bcs_mail.
ENDTRY.

CLEAR : lv,i_objtxt,i_objtx.


 CLEAR :cc_mail,from_mail ,to_mail,plant,email,ind,wa1.

ENDLOOP.
 endif.
""""""""""""""""""""""""""""""""""""END case-2"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

ENDMETHOD.
ENDCLASS.
