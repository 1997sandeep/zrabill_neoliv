CLASS zcl_pay_abs_approval_pend DEFINITION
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



CLASS ZCL_PAY_ABS_APPROVAL_PEND IMPLEMENTATION.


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
          invamtt type string,
          appdayss type string,
          invdatt type string,
          invdate type string,
          paydate type string,
          grndate type string,
          invdayy type string,
          bodays type string,
          appid type string,
          recevie(512) TYPE c,
          recevie1(512) TYPE c,
          recevie2(512) TYPE c,
          sender(512) TYPE c.

""""""""""""""""""""""""""""""""""""""""""""""""""start --Custom approval--""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  SELECT   FROM I_PurchaseOrderAPI01 as a
  left outer join I_BuPaIdentification as d on d~BusinessPartner = a~Supplier and  d~BPIdentificationType = 'MSME'
  left outer join I_Supplier as c on c~Supplier = a~Supplier
  LEFT OUTER join I_PURCHASINGGROUP as e on a~PurchasingGroup = e~PurchasingGroup
  LEFT OUTER join I_CompanyCode as f on a~CompanyCode = f~CompanyCode
  LEFT OUTER join ZMM_RABILL_REPORT2   as g on  a~PurchaseOrder = g~WoNumber and ApprovalStatus = 'INPROCESS'
  FIELDS
  a~PurchaseOrder,
  a~CompanyCode,
  c~SupplierName,
  e~PurchasingGroupName,
  f~CompanyCodeName,
  g~RaBillNo,
  g~ApprovalStatus,
  g~UserName,
  d~BPIdentificationType
*  WHERE a~PurchaseOrder  in  ( '4900000495','4900000496','4900000510' )
  WHERE g~ApprovalStatus = 'INPROCESS'
  INTO TABLE @DATA(IT).
  SORT IT BY PurchaseOrder RaBillNo .
  DELETE ADJACENT DUPLICATES FROM IT COMPARING PurchaseOrder RaBillNo .

if it is not INITIAL.

 " Open HTML
     i_objtxt-line = '<HTML><BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<p style="font-family:Calibri;font-size:15;">Dear Team,</p>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<p>This is to inform you that the following cases are currently pending for Payment Approval. You are requested to review and take the necessary action at the earliest to ensure timely processing.</p>'.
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

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">PO/WO No.</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Company Code</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Vendor Name</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Vendor Type</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Purch Grp</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">RaBill No.</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">RaBill Amt</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Current Approver</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Days – Current Approver</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Invoice Booking Date</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Days – Since Booking</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


  loop at it into data(wa).
  data appname type string.

 SELECT SINGLE FROM zmmt_scp_ra_payi FIELDS ra_bill_no,thisbill,local_last_changed_at
 WHERE ra_bill_no = @wa-RaBillNo and sr_no_n = '042' INTO  @data(rabillamt).
 SELECT SINGLE FROM zmmt_scp_pa_aprl FIELDS ra_bill_no ,appr_status,zdate,ztime
 WHERE ra_bill_no = @wa-RaBillNo  and appr_status = 'INPROCESS' INTO  @data(approval).
 SELECT UserName
  FROM ZMM_RABILL_PAY_APPROVAL_DSP
  WHERE RaBillNo = @wa-RaBillNo
  AND Status   = 'INPROCESS'
  INTO TABLE @DATA(lt_app).
  READ TABLE lt_app INTO DATA(ls_app) INDEX 1.
  appname = ls_app-UserName.
* SELECT SINGLE FROM ZMM_RABILL_PAY_APPROVAL_DSP FIELDS UserName
* WHERE RaBillNo = @wa-RaBillNo and Status = 'INPROCESS'  INTO  @data(appname).
 SELECT SINGLE FROM ZAPP_DAY FIELDS appdate
 WHERE ra_bill_no = @wa-RaBillNo INTO  @data(appdays).
 appdayss = appdays.
 SELECT SINGLE FROM ZINV_DAYS_COUNT1 FIELDS invdate
 WHERE ra_bill_no = @wa-RaBillNo INTO  @data(invdat).
 appdayss = appdays.
 invdatt = invdat.
 poamt = rabillamt-thisbill.


 invdate = |{ rabillamt-local_last_changed_at+13(2) }-{ rabillamt-local_last_changed_at+15(2) }-{ rabillamt-local_last_changed_at+9(4) }|.

    i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-PurchaseOrder '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-CompanyCodeName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-SupplierName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa-BPIdentificationType '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    CONCATENATE '<td>' wa-PurchasingGroupName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' rabillamt-ra_bill_no  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


   CONCATENATE '<td>' poamt '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' appname  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' appdayss  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' invdate '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' invdatt  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CLEAR : i_objtxt.  i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.
*
clear : invdat,appdays,appname,approval,rabillamt,invdatt,invdate,appdayss,wa,poamt.
endloop.

" Close table
i_objtxt-line = '</table>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.


 CONCATENATE '<p><b><a href="https://my419699.s4hana.cloud.sap/ui#semappr-display">'
             'Kindly click here to approve the pending payments'
             '</a></b></p>'
    INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .

endif.

""""""""""""""""""""""""""""""""""""""""""""""""""end --Custom approval--""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


""""""""""""""""""""""""""""""""""""""""""""""""""start --Standrad approval--""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  SELECT   FROM I_PurchaseOrderAPI01 as a
  left outer join I_BuPaIdentification as d on d~BusinessPartner = a~Supplier and  d~BPIdentificationType = 'MSME'
  left outer join I_PurchaseOrderHistoryAPI01 as b on b~PurchaseOrder = a~PurchaseOrder and b~PurchasingHistoryDocumentType = 'P'
  left outer join I_Supplier as c on c~Supplier = a~Supplier
  LEFT OUTER join I_PURCHASINGGROUP as e on a~PurchasingGroup = e~PurchasingGroup
  LEFT OUTER join I_CompanyCode as f on a~CompanyCode = f~CompanyCode
*  LEFT OUTER join ZMM_RABILL_REPORT2   as g on  a~PurchaseOrder = g~WoNumber and ApprovalStatus = 'INPROCESS'
  FIELDS
  a~PurchaseOrder,
  a~CompanyCode,
  a~PurchasingGroup,
  c~SupplierName,
  e~PurchasingGroupName,
  f~CompanyCodeName,
  b~PurchasingHistoryDocument,
  d~BPIdentificationType
*  g~RaBillNo,
*  g~ApprovalStatus,
*  g~UserName
*  WHERE "a~PurchaseOrder  in  ( '4800000117','4800000118' )
*  b~PurchasingHistoryDocument is not INITIAL
  INTO TABLE @data(IT1).
  SORT IT1 BY PurchaseOrder PurchasingHistoryDocument  .
  DELETE it1 WHERE PurchasingHistoryDocument is INITIAL.
  DELETE ADJACENT DUPLICATES FROM IT1 COMPARING PurchaseOrder PurchasingHistoryDocument  .


if it1 is NOT INITIAL.


 " Open HTML
     i_objtxt-line = '<HTML><BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

*    i_objtxt-line = '<p style="font-family:Calibri;font-size:15;">Dear Team,</p>'.
*    APPEND i_objtxt TO i_objtx.
*    CLEAR i_objtxt.
*
*    i_objtxt-line = '<p>This is to inform you that the following cases are currently pending for Payment Approval. You are requested to review and take the necessary action at the earliest to ensure timely processing.</p>'.
*    APPEND i_objtxt TO i_objtx.
*    CLEAR i_objtxt.

*" Open horizontal table
    i_objtxt-line = '<table style="font-family:calibri;font-size:15;MARGIN:10px;" cellspacing="0" cellpadding="5" width="100%" border="1">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

" Open horizontal table

    i_objtxt-line = '<table style="font-family:calibri;font-size:15;MARGIN:10px;" ' &&
                    'cellspacing="0" cellpadding="1" width="100%" border="1"><tbody><tr>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">PO/WO No.</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Company Code</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Vendor Name</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Vendor Type</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Purch Grp</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Invoice No.</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Invoice Amt</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Current Approver</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Days – Current Approver</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">Invoice Booking Date</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    i_objtxt-line = '<th bgcolor="#a3d4ba" width="5%">Days – Since Booking</th>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


  loop at it1 into data(wa1).

  data miro type string.


SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01 as a
FIELDS
PurchasingHistoryDocument,
PostingDate,
sum( PurchaseOrderAmount ) as invamt
WHERE PurchasingHistoryDocument = @wa1-PurchasingHistoryDocument
GROUP BY PurchasingHistoryDocument, PostingDate
into @data(inv).
invamtt = inv-invamt.

*SELECT SINGLE  FROM I_WorkflowStatusOverview as a
*left OUTER join I_WorkflowStatusDetails as b on a~WorkflowInternalID = b~WorkflowInternalID
*FIELDS
*a~NmbrOfCmpltdWrkflwDialogTasks,
*b~WorkflowTaskProcessor,
*b~WorkflowTaskExternalStatus,
*b~WorkflowInternalID
*WHERE a~SAPBusinessObjectNodeKey1 = @wa1-PurchasingHistoryDocument
*into @data(approvals).
SELECT SINGLE  FROM zinvoice_no
 FIELDS DocumentReferenceID
 WHERE miro = @wa1-PurchasingHistoryDocument
into @data(INVNO).


  SELECT SINGLE  FROM I_WorkflowStatusOverview AS a
     LEFT OUTER JOIN I_WorkflowRecipients_V2 AS b ON a~WorkflowInternalID = b~WorkflowInternalID
     FIELDS
     a~NmbrOfCmpltdWrkflwDialogTasks,
     b~WorkflowTaskRecipient,
     b~WorkflowInternalID
     WHERE a~SAPBusinessObjectNodeKey1 = @wa1-PurchasingHistoryDocument
     INTO @DATA(CBid).

     SELECT SINGLE from i_user WITH PRIVILEGED ACCESS
     FIELDS
     UserDescription,
     UserID
     WHERE UserID = @CBid-WorkflowTaskRecipient
     into @data(username).

  if wa1-CompanyCode = '1000' ."and approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.
*appid = 'Priyanka Acharekar'.
appid = username-UserDescription.
*ELSEIF wa1-CompanyCode = '1000' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*appid = 'Abhinit Kumar'.
endif.
if wa1-CompanyCode = '1100'. "and approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.
*appid = 'Chandan Kar'.
appid = username-UserDescription.
*ELSEIF wa1-CompanyCode = '1100' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*appid = 'Abhinit Kumar'.
endif.

IF wa1-CompanyCode = '1200'.

*  IF approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.

*    IF wa1-PurchasingGroup = 'P16'
*    OR wa1-PurchasingGroup = 'P17'
*    OR wa1-PurchasingGroup = 'P04'
*    OR wa1-PurchasingGroup = 'P18'.

*      appid = 'Chandan Kar'.
      appid = username-UserDescription.

*    ELSE.
*      appid = 'Harshwardhan Prasad'.
*    ENDIF.
*
*  ELSEIF approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*    appid = 'Akancha Singh'.
*  ENDIF.
*
*ENDIF.
IF wa1-CompanyCode = '1300'.

*  IF approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.
*
*    IF wa1-PurchasingGroup = 'P16'
*    OR wa1-PurchasingGroup = 'P17'
*    OR wa1-PurchasingGroup = 'P04'
*    OR wa1-PurchasingGroup = 'P18'.
*
*      appid = 'Chandan Kar'.
*
*    ELSE.
*      appid = 'Harshwardhan Prasad'.
*    ENDIF.
*
*  ELSEIF approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*    appid = 'Akancha Singh'.
    appid = username-UserDescription.
  ENDIF.

ENDIF.
IF wa1-CompanyCode = '1400'.

*  IF approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.
*
*    IF wa1-PurchasingGroup = 'P16'
*    OR wa1-PurchasingGroup = 'P17'
*    OR wa1-PurchasingGroup = 'P04'
*    OR wa1-PurchasingGroup = 'P18'.
*
*      appid = 'Chandan Kar'.
*
*    ELSE.
*      appid = 'Harshwardhan Prasad'.
*    ENDIF.
*
*  ELSEIF approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*    appid = 'Akancha Singh'.
    appid = username-UserDescription.
  ENDIF.

*ENDIF.





*
*if wa1-CompanyCode = '1200' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '0' and wa1-PurchasingGroup = 'P16' OR wa1-PurchasingGroup = 'P17'
*                                                                                  OR wa1-PurchasingGroup = 'P04' OR wa1-PurchasingGroup = 'P18'.
*appid = 'Chandan '.
*ELSEIF wa1-CompanyCode = '1200' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*appid = 'Akancha Singh'.
*endif.
*if wa1-CompanyCode = '1300' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.
*appid = 'Harshwardhan Prasad'.
*ELSEIF wa1-CompanyCode = '1300' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*appid = 'Akancha Singh'.
*endif.
*if wa1-CompanyCode = '1400' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '0'.
*appid = 'Harshwardhan Prasad'.
*ELSEIF wa1-CompanyCode = '1400' and approvals-NmbrOfCmpltdWrkflwDialogTasks = '1'.
*appid = 'Akancha Singh'.
*endif.



SELECT SINGLE FROM zst_inv_days_count
FIELDS
invdays
WHERE PurchasingHistoryDocument = @wa1-PurchasingHistoryDocument
into @data(invday).

*SELECT SINGLE FROM zst_booking_days_count1
*FIELDS
*bookingdays
*WHERE WorkflowInternalID = @approvals-WorkflowInternalID
*and WorkflowTaskExternalStatus = 'READY'
*into @data(bookingdays).
SELECT SINGLE FROM zst_booking_days_count1
FIELDS
bookingdays
WHERE WorkflowInternalID = @CBid-WorkflowInternalID
and WorkflowTaskExternalStatus = 'READY'
into @data(bookingdays).

invdayy = invday.
bodays = bookingdays.

 invdate = |{ inv-PostingDate+6(2) }-{ inv-PostingDate+4(2) }-{ inv-PostingDate+0(4) }|.

    i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa1-PurchaseOrder '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa1-CompanyCodeName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa1-SupplierName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' wa1-BPIdentificationType '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    CONCATENATE '<td>' wa1-PurchasingGroupName '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<td>' INVNO  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


   CONCATENATE '<td>' invamtt '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' appid  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' invdayy  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' invdate '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

   CONCATENATE '<td>' bodays  '</td>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CLEAR : i_objtxt.  i_objtxt-line = '<tr align = "center">'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.
*
clear : invdat,appdays,appname,approval,CBid,invdatt,invdate,appdayss,wa1,poamt,invdayy,bookingdays,appid,INVNO,username.
endloop.

" Close table
i_objtxt-line = '</table>'.
APPEND i_objtxt TO i_objtx.
CLEAR i_objtxt.


""""""""""""""""""""""""""""""""""""""""""""""""""end--Standrad approval--""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


" Closing message

*
 CONCATENATE '<p><b><a href="https://my419699.s4hana.cloud.sap/ui#ChangeRecord-displayInbox?allItems=true&showAdditionalAttributes=true&/empty_view">'
             'Kindly click here to approve the pending payments'
             '</a></b></p>'
    INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .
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

endif.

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
         lo_mail->set_sender( 'sap.communication@neoliv.in' ).
*        lo_mail->add_recipient( 'sandeep.singh@highbartech.com' ).
*        lo_mail->add_recipient( 'salah.shaikh@highbartech.com' ).
        lo_mail->add_recipient( 'Bhushan.saney@neoliv.in' ).
        lo_mail->add_recipient( 'Chandan.kar@neoliv.in' ).
        lo_mail->add_recipient( 'Abhinit.kumar@neoliv.in' ).
        lo_mail->add_recipient( 'harshwardhan.prasad@neoliv.in' ).
        lo_mail->add_recipient( 'akancha.singh@neoliv.in' ).
        lo_mail->add_recipient( 'priyanka.acharekar@neoliv.in' ).
        lo_mail->add_recipient( 'operations1@neoliv.in' ).

" Add CC recipients
  lo_mail->add_recipient(
  iv_address = 'sanket.bhadane@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).


  lo_mail->add_recipient(
  iv_address = 'atul.nemani@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).
  lo_mail->add_recipient(
  iv_address = 'neoliv.accounts@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).
  lo_mail->add_recipient(
  iv_address = 'nisha.gandhi@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).
  lo_mail->add_recipient(
  iv_address = 'shobha.shetty@neoliv.in'
  iv_copy    = cl_bcs_mail_message=>cc
).

        lo_mail->set_subject( |Intimation – Pending Payment Approvals | ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'
        ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
      CATCH cx_bcs_mail INTO lx_bcs_mail.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
