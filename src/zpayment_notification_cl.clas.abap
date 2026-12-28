CLASS zpayment_notification_cl DEFINITION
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



CLASS ZPAYMENT_NOTIFICATION_CL IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: date TYPE SY-datum.
    TRY.
        DATA(return_data) = read_data( DATE = sy-datum ) .
    ENDTRY.
  ENDMETHOD.


METHOD READ_DATA.


    TYPES : BEGIN OF it_solisti1 ,
            line TYPE c LENGTH 255,
            END OF it_solisti1.

    DATA : i_objtx  TYPE STANDARD TABLE OF it_solisti1,
           i_objtxt TYPE it_solisti1.

    types : BEGIN OF st,
            po(10) type c,
            amt type string,
            plantname type string,
            vendorname type string,
            wono type string,
            wodate type string,
            invmat1 type string,
            percengate type string,
            woamt type string,
            pogrossamt type string,
            invoamt type string,
            payamt type string,

            END OF st.
    data : it_final type TABLE of st,
           wa_final type st.

    data : per type p DECIMALS 2,
           per1  type string,
           grossamt  type string,
           invmat  type string,
           paidamt type string,
           invamt type string.
      DATA: recevie(512) TYPE c,
            recevie1(512) TYPE c,
            recevie2(512) TYPE c,
            recevie3(512) TYPE c,
            recevie4(512) TYPE c,
            recevie5(512) TYPE c,
            recevie6(512) TYPE c,
            sender(512) TYPE c.






  SELECT   FROM I_PurchaseOrderAPI01 as a
  LEFT OUTER JOIN I_PurchaseOrderHistoryAPI01 as b on B~PurchaseOrder = A~PurchaseOrder
  FIELDS
  a~PurchaseOrder,
  A~CompanyCode,
  B~PurchasingHistoryDocument
  WHERE b~PurchasingHistoryDocumentType = '2' " and a~PurchaseOrder in ( '4900000492', '4900000493' )
  INTO TABLE @DATA(IT).
  SORT IT BY PurchaseOrder CompanyCode.
  DELETE ADJACENT DUPLICATES FROM IT COMPARING PurchaseOrder PurchasingHistoryDocument CompanyCode.

  data(it1) = it[].
  DELETE ADJACENT DUPLICATES FROM IT1 COMPARING PurchaseOrder PurchasingHistoryDocument CompanyCode  .



  SELECT
  AccountingDocument,
  CompanyCode,
  FiscalYear,
  accountingdocumenttype,
  clearingjournalentry,
  AmountInCompanyCodeCurrency,
  substring( OriginalReferenceDocument, 1 ,10 )  AS account
  FROM I_OperationalAcctgDocItem
  where ClearingJournalEntry is not INITIAL
  INTO TABLE @DATA(it_payamt).

  SELECT
  AccountingDocument,
  CompanyCode,
  FiscalYear,
  accountingdocumenttype,
  clearingjournalentry,
  AmountInCompanyCodeCurrency,
  substring( OriginalReferenceDocument, 1 ,10 )  AS account
  FROM I_OperationalAcctgDocItem
  where ClearingJournalEntry is  INITIAL
  and AccountingDocumentType = 'RE'
  AND TransactionTypeDetermination <> 'WIT'
  AND DebitCreditCode = 'S'
  into TABLE @data(it_invamt).

  SELECT from zmm_popay_rep1
  FIELDS
  PurchaseOrder,
  PurchaseOrderItem,
  PoGrossAmt,
  VendorName,
  PlantName,
  CreationDate
  FOR ALL ENTRIES IN @it
  WHERE PurchaseOrder = @it-PurchaseOrder
  into TABLE @data(it_gross).
  sort it_gross by PurchaseOrder PurchaseOrderItem CreationDate VendorName PoGrossAmt.
  DELETE ADJACENT DUPLICATES FROM it_gross COMPARING PurchaseOrder PurchaseOrderItem
  PoGrossAmt VendorName CreationDate.

  SELECT from zmm_popay_rep1
  FIELDS
  PurchaseOrder,
  PurchaseOrderItem,
  InvDoc,
  PayAmt
  FOR ALL ENTRIES IN @it
  WHERE PurchaseOrder = @it-PurchaseOrder
  into TABLE @data(it_paidamt).
  sort it_paidamt by PurchaseOrder PurchaseOrderItem InvDoc.
  DELETE ADJACENT DUPLICATES FROM it_paidamt COMPARING PurchaseOrder PurchaseOrderItem InvDoc .

data payamt type string.
data invoamt type string.


 " Open HTML
     i_objtxt-line = '<HTML><BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<p style="font-family:Calibri;font-size:15;">Dear Sir,</p>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<p>This is to inform you that <b>90% of the payment has been completed</b> against the following order:</p>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

*" Open horizontal table
    i_objtxt-line = '<table style="font-family:calibri;font-size:15;MARGIN:10px;" cellspacing="0" cellpadding="5" width="100%" border="1">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

" Open horizontal table

    i_objtxt-line = '<table style="font-family:calibri;font-size:15;MARGIN:10px;" ' &&
                    'cellspacing="0" cellpadding="1" width="100%" border="1"><tbody><tr>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="15%"> Company Name </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%"> PO/WO Number </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%"> PO/WO Doc Date </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="15%"> Vendor Name </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%"> Purchasing Group </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="15%"> PO/WO Amount </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="15%"> Invoice Amount  </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="15%"> Payment Amt incl TDS  </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="20%"> % of Payment Done </th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

 DELETE ADJACENT DUPLICATES FROM it COMPARING PurchaseOrder.

  loop at it into data(wa1).

  SELECT SINGLE FROM zmm_popay_rep1
  FIELDS
  PurchaseOrder,
  VendorName,
  CompanyCode,
  CreationDate,
  PurchasingGroup
  WHERE PurchaseOrder = @wa1-PurchaseOrder
  and CompanyCode is not INITIAL
  into  @data(wa_po).

  SELECT SINGLE FROM I_CompanyCode
  FIELDS
  CompanyCode,
  CompanyCodeName
  WHERE CompanyCode = @wa_po-CompanyCode
  into @data(companyname).

   SELECT SINGLE FROM I_PURCHASINGGROUP
  FIELDS
  PurchasingGroup,
  PurchasingGroupName
  WHERE PurchasingGroup = @wa_po-PurchasingGroup
  into  @data(wa_pu).


 loop at  it_gross into data(wa_gross)  WHERE PurchaseOrder = wa1-PurchaseOrder.
 grossamt = grossamt + wa_gross-PoGrossAmt.
 ENDLOOP.


loop at it1 INTO data(wa_amt) WHERE PurchaseOrder = wa1-PurchaseOrder .
  LOOP at it_payamt into data(wa_payamt) WHERE  account = wa_amt-PurchasingHistoryDocument and CompanyCode = wa_amt-CompanyCode.
  payamt =  payamt + wa_payamt-AmountInCompanyCodeCurrency.
  ENDLOOP.
  LOOP at it_invamt into data(wa_inamt) WHERE account = wa_amt-PurchasingHistoryDocument and CompanyCode = wa_amt-CompanyCode.
  invoamt = invoamt + wa_inamt-AmountInCompanyCodeCurrency.
  ENDLOOP.
  ENDLOOP.


if payamt < 0.
payamt = payamt * -1.
endif.
paidamt = payamt + ( invoamt - payamt ).

 per =  ( paidamt / grossamt ) * 100.
 grossamt = grossamt.
 per1 = per.

 IF Per < 0.
 per  = per * -1.
 else.
 per = per.
 endif.

 data lv_date type string.

lv_date = wa_po-CreationDate.

lv_date = |{ lv_date+6(2) }-{ lv_date+4(2) }-{ lv_date+0(4) } |.

 if per GE  90.

 SELECT SINGLE FROM zpayment_check FIELDS check1 WHERE wono = @wa1-PurchaseOrder  into @data(check).

 if check = ''.

 data emplatetem type string.
 emplatetem = 'Intimation – 90% Payment Completed for PO/WO'.

 sELECT from ZMAIN_EMAIL_CDS
 fIELDS
 Ind,
 EmailId
 wHERE EmailName = @emplatetem
 into tABLE @data(emailid).
 DATA(emailid1) = emailid.

sort emailid by ind.
deLETE emailid wHERE ind = 'CC'.
deLETE emailid1 wHERE ind = 'TO'.
 reAD tABLE emailid INTO data(wa_email) iNDEX 1.
 recevie = wa_email-EmailId.
 clear : wa_email.
 reAD tABLE emailid INTO wa_email iNDEX 2.
 recevie1 = wa_email-EmailId.
 clear : wa_email.
 reAD tABLE emailid INTO  wa_email iNDEX 3.
 recevie2 = wa_email-EmailId.
 clear : wa_email.
 reAD tABLE emailid INTO  wa_email iNDEX 4.
 recevie3 = wa_email-EmailId.
 clear : wa_email.
 reAD tABLE emailid INTO  wa_email iNDEX 5.
 recevie4 = wa_email-EmailId.
 clear : wa_email.
 reAD tABLE emailid INTO wa_email iNDEX 6.
 recevie5 = wa_email-EmailId.
 reAD tABLE emailid1 INTO DATA(wa_email1) INDEX 1.
 recevie6 = wa_email1-EmailId.


  sender = 'sap.communication@neoliv.in'.
*  sender = 'sap.communication@neoliv.in'.
*  recevie = 'hariprakash.pandey@neoliv.in'.
* recevie1 = 'bhasker.jain@neoliv.in'.
*  recevie2 = 'chandan.kar@neoliv.in  '.
*  recevie3 = 'bhushan.saney@neoliv.in'.
*  recevie4 = 'harshwardhan.prasad@neoliv.in'.
*  recevie5 = 'atul.nemani@neoliv.in'.
*  recevie = 'sandeep.singh@highbartech.com'.
*  recevie1 = 'salah.shaikh@highbartech.com'.
* endif.

 data : it_tbl type TABLE of zpayment_check,
        wa_tbl type zpayment_check.

 wa_tbl-wono = wa1-PurchaseOrder.
 wa_tbl-dates = lv_date.
 wa_tbl-plantname = companyname-CompanyCodeName.
 wa_tbl-vendorname = wa_po-VendorName.
 wa_tbl-woamt = grossamt.
 wa_tbl-invmat = invmat.
 wa_tbl-paidmat = paidamt.
 wa_tbl-percentage = per.
 wa_tbl-check1 = 'X'.
MODIFY zpayment_check FROM @wa_tbl.
CLEAR wa_tbl.

*IF  wa_tbl-check1 = ''.



 i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td><b>' companyname-CompanyCodeName '</b></td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa_po-PurchaseOrder '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' lv_date  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa_po-VendorName  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa_pu-PurchasingGroupName  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' grossamt  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' invoamt  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' paidamt  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' Per1  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CLEAR : i_objtxt.  i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

 endif.
endif.
clear : per,wa_po,per1,grossamt,paidamt,invmat,wa1,check,invoamt,payamt,wa_payamt,wa_inamt,wa_amt,wa_email1,wa_email
.
endloop.
*endloop.


" Close table
i_objtxt-line = '</table>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.



" Closing message
i_objtxt-line = '<p>This is an automated intimation for your kind information.</p><br>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.

i_objtxt-line = '<p>With Regards,</p>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.

i_objtxt-line = '<p>SAP Support</p>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.

" Close HTML
i_objtxt-line = '</BODY></HTML>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.



"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
 DATA :
      v_lines_txt TYPE i,
      v_lines_bin TYPE i.
 DATA lv TYPE string .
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
         lo_mail->set_sender( sender ).

        if recevie is not INITIAL.
         lo_mail->add_recipient( recevie ).
        endif.
        if recevie1 is not INITIAL.
         lo_mail->add_recipient( recevie1 ).
        endif.

        if recevie2 is not INITIAL.
         lo_mail->add_recipient( recevie2 ).
        endif.

        if recevie3 is not INITIAL.
         lo_mail->add_recipient( recevie3 ).
        endif.

        if recevie4 is not INITIAL.
         lo_mail->add_recipient( recevie4 ).
        endif.

        if recevie5 is not INITIAL.
         lo_mail->add_recipient( recevie5 ).
        endif.

        if recevie6 is not INITIAL.
         lo_mail->add_recipient(
                                iv_address = recevie6
                                iv_copy    = cl_bcs_mail_message=>bcc  ).
        endif.


        lo_mail->set_subject( |Intimation – 90% Payment Completed for PO/WO | ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'
        ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
      CATCH cx_bcs_mail INTO lx_bcs_mail.
    ENDTRY.
  ENDMETHOD.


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
ENDCLASS.
