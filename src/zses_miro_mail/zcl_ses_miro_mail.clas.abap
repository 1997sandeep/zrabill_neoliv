CLASS zcl_ses_miro_mail DEFINITION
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



CLASS ZCL_SES_MIRO_MAIL IMPLEMENTATION.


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
    TYPES : BEGIN OF it_solisti1 ,
            line TYPE c LENGTH 255,
            END OF it_solisti1.

    DATA : i_objtx  TYPE STANDARD TABLE OF it_solisti1,
           i_objtxt TYPE it_solisti1.

    data :poamt type string,
          mirodate type string,
          sesdate type string,
          invdate type string,
          paydate type string,
          grndate type string,
          recevie(512) TYPE c,
          recevie1(512) TYPE c,
          recevie2(512) TYPE c,
          sender(512) TYPE c.




  SELECT   FROM I_PurchaseOrderAPI01 as a
  left outer join I_Supplier as c on c~Supplier = a~Supplier
  left outer join I_BuPaIdentification as d on d~BusinessPartner = a~Supplier and  d~BPIdentificationType = 'MSME'
  LEFT OUTER join I_PURCHASINGGROUP as e on a~PurchasingGroup = e~PurchasingGroup
  FIELDS
  a~PurchaseOrder,
  c~SupplierName,
  e~PurchasingGroupName,
  d~BPIdentificationType
*  WHERE a~PurchaseOrder  in  ( '4800000117','4900000510' )
  INTO TABLE @DATA(IT).
  SORT IT BY PurchaseOrder .
  DELETE ADJACENT DUPLICATES FROM IT COMPARING PurchaseOrder .


 " Open HTML
     i_objtxt-line = '<HTML><BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<p style="font-family:Calibri;font-size:15;">Dear Sir,</p>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<p>This is to inform you that the following orders have taken more than 7 days to process the invoice after GRN:</p>'.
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


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">PO/WO Number</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Vendor Name</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Vendor Type</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Purch Grp</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.



    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">SES/GRN Date</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


*    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">MIRO No</th>'.
*    APPEND i_objtxt TO i_objtx.
*    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">MIRO Date</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Invoice No</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Invoice Date</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Payment Date</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="15%">Amount</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Processing Days</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


  loop at it into data(wa).

  SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01
  FIELDS
  PurchaseOrder,
  MAX( PurchasingHistoryDocument ) as sesno,
  MAX( PostingDate ) as sesdate
  WHERE PurchaseOrder = @wa-PurchaseOrder and  PurchasingHistoryDocumentType = 'S'
  GROUP BY PurchaseOrder
  into @data(ses).

  IF SES-sesdate IS INITIAL.
  SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01
  FIELDS
  PurchaseOrder,
  MAX( PurchasingHistoryDocument ) as sesno,
  MAX( PostingDate ) as sesdate
  WHERE PurchaseOrder = @wa-PurchaseOrder and  PurchasingHistoryDocumentType = '1'
  GROUP BY PurchaseOrder
  into @ses.
  ENDIF.

  SHIFT ses-sesno LEFT DELETING LEADING '0'.

  SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01
  FIELDS
  PurchaseOrder,
  MAX( PurchasingHistoryDocument ) as mirono,
  MAX( PostingDate ) as mirodate
  WHERE PurchaseOrder = @wa-PurchaseOrder and  PurchasingHistoryDocumentType = '2'
  GROUP BY PurchaseOrder
  into @data(MIRO).
  if miro-mirodate is not INITIAL.

  SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01
  FIELDS
  PurchaseOrder,
  PostingDate  as mirodate
  WHERE PurchasingHistoryDocument = @MIRO-mirono
  GROUP BY PurchaseOrder , PostingDate
  into @data(MIROdat).


 select SINGLE from I_OperationalAcctgDocItem as a
 inner join  I_OperationalAcctgDocItem as b on  a~AccountingDocument = b~AccountingDocument
                                              and a~CompanyCode          = b~CompanyCode
                                              and a~FiscalYear = b~FiscalYear
*                                              and ( b~AccountingDocumentType = 'KZ' or  b~AccountingDocumentType = 'ZP' )
                                              and b~ClearingJournalEntry is not INITIAL
* inner join  I_OperationalAcctgDocItem as c on  c~AccountingDocument = b~ClearingJournalEntry
*                                              and c~CompanyCode          = b~CompanyCode
*                                              and c~FiscalYear = b~FiscalYear
*                                              and ( c~AccountingDocumentType = 'KZ' or  c~AccountingDocumentType = 'ZP' )
*                                              and c~FinancialAccountType   = 'S'
*                                              and c~TransactionTypeDetermination   = ' '
     FIELDS b~ClearingDate AS PayDate
*            AmountInCompanyCodeCurrency
  where a~AccountingDocumentType = 'RE'
*  and   a~ClearingJournalEntry is not initial
  and a~PurchasingDocument = @wa-PurchaseOrder
  into @data(paydate1).

  SELECT SINGLE FROM I_SupplierInvoiceAPI01
  FIELDS InvoiceGrossAmount
  WHERE SupplierInvoice =  @miro-mirono
  into @data(poamt1).


  SELECT SINGLE FROM ZMM_POPAY_REP1
  FIELDS
  MAX( Invoicereference ) as invno,
  MAX( InvDate ) as InvDate,
  MAX( PayDate ) as PayDate ,
   sum( PoGrossAmt ) as PoGrossAmt
  WHERE InvDoc  = @miro-mirono
  GROUP BY PoGrossAmt
  into @data(wa1).

  if wa1-paydate is INITIAL.
  SELECT SINGLE FROM zstandrad_popr_report
  FIELDS
  MAX( Invoicereference ) as invno,
  MAX( InvDate ) as InvDate,
  MAX( PayDate ) as PayDate ,
  sum( PoGrossAmt ) as PoGrossAmt
  WHERE InvDoc  = @miro-mirono
  GROUP BY PoGrossAmt
  into @wa1.
  endif.


  SELECT SINGLE FROM zstandrad_popr_report
  FIELDS
  MAX( Invoicereference ) as invno,
  MAX( InvDate ) as InvDate
  WHERE InvDoc  = @miro-mirono
  GROUP BY PoGrossAmt
  into @data(wa2).



   SELECT SINGLE FROM ZPRO_DATE2
  FIELDS
  PurchaseOrder,
  pro_date
  WHERE PurchaseOrder = @wa-PurchaseOrder
  into @data(prodate).

*   if prodate-pro_date > 7.
   SELECT SINGLE FROM ZPRO_DATE1
  FIELDS
  PurchaseOrder,
  PayDate as invdate
  WHERE PurchaseOrder = @wa-PurchaseOrder
  into @data(invdate1).




data pro_date type string.



  sesdate = | { ses-sesdate+6(2) }-{ ses-sesdate+4(2) }-{ ses-sesdate+0(4) } |.
*  grndate = | { GRN-grndate+6(2) }-{ GRN-grndate+4(2) }-{ GRN-grndate+0(4) } |.
  mirodate = | { MIROdat-mirodate+6(2) }-{ MIROdat-mirodate+4(2) }-{ MIROdat-mirodate+0(4) } |.
  invdate = | { invdate1-InvDate+6(2) }-{ invdate1-InvDate+4(2) }-{ invdate1-InvDate+0(4) } |.
*  paydate = | { wa1-PayDate+6(2) }-{ wa1-PayDate+4(2) }-{ wa1-PayDate+0(4) } |.
  paydate = | { paydate1+6(2) }-{ paydate1+4(2) }-{ paydate1+0(4) } |.

  pro_date =  prodate-pro_date  .
SELECT SINGLE FROM zses_tbl_log FIELDS log WHERE PurchaseOrder = @wa-PurchaseOrder  into @data(check).

if check is INITIAL.

*  poamt = wa1-PoGrossAmt.
  poamt = poamt1.

  sender = 'sap.communication@neoliv.in'.
*  recevie = 'hariprakash.pandey@neoliv.in'.
  recevie = 'atul.nemani@neoliv.in'.
  recevie1 = 'nisha.gandhi@neoliv.in'.
*  recevie = 'salah.shaikh@highbartech.com'.
*  recevie1 = 'sandeep.singh@highbartech.com'.
*  recevie2 = 'sanket.bhadane@neoliv.in'.

 data : it_tbl type TABLE of zses_tbl_log,
        wa_tbl type zses_tbl_log.

 wa_tbl-PurchaseOrder = wa-PurchaseOrder.
 wa_tbl-suppliername = wa-SupplierName.
 wa_tbl-suppliertype = wa-BPIdentificationType.
 wa_tbl-purchasinggroupname = wa-PurchasingGroupName.
 wa_tbl-invdate = invdate1.
 wa_tbl-invno = wa2-invno.
 wa_tbl-mirodate = mirodate.
 wa_tbl-poamt = poamt.
 wa_tbl-proes_day = pro_date.
 wa_tbl-sesdate = sesdate.
 wa_tbl-log = 'X'.


MODIFY zses_tbl_log FROM @wa_tbl.
CLEAR wa_tbl.


    i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-PurchaseOrder '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-SupplierName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

        CONCATENATE '<td>' wa-BPIdentificationType  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-PurchasingGroupName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    CONCATENATE '<td>' sesdate  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

*     CONCATENATE '<td>' miro-mirono  '</td>' INTO i_objtxt-line SEPARATED BY space.
*    APPEND i_objtxt TO i_objtx.
*    CLEAR : i_objtxt.

    CONCATENATE '<td>' mirodate  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa2-invno  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' InvDate  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' PayDate  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' poamt  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' pro_date  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CLEAR : i_objtxt.  i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

clear : wa,wa2,poamt,mirodate,invdate,paydate,sesdate,MIRO,ses,pro_date,prodate,grndate,MIRO,poamt1,paydate1.
endif.
*endif.
endif.
endloop.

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
        lo_mail->add_recipient( recevie ).
        lo_mail->add_recipient( recevie1 ).
*        lo_mail->add_recipient( recevie2 ).
" Add CC recipients
  lo_mail->add_recipient(
  iv_address = 'sanket.bhadane@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).

  lo_mail->add_recipient(
  iv_address = 'abhinit.kumar@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).
  lo_mail->add_recipient(
  iv_address = 'akancha.singh@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).

  lo_mail->add_recipient(
  iv_address = 'priyanka.acharekar@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).
  lo_mail->add_recipient(
  iv_address = 'neoliv.accounts@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).

        lo_mail->set_subject( |SES MIRO timeline update | ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'
        ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
      CATCH cx_bcs_mail INTO lx_bcs_mail.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
