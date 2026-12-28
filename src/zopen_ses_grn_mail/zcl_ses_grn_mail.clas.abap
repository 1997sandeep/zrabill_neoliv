CLASS zcl_ses_grn_mail DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
    INTERFACES if_oo_adt_classrun .


    CLASS-METHODS read_data
      IMPORTING date            TYPE sy-datum
      RETURNING VALUE(result12) TYPE string
      RAISING   cx_static_check.

    CLASS-DATA: lx_bcs_mail TYPE REF TO cx_bcs_mail,
                sy_dt       TYPE sy-datum.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SES_GRN_MAIL IMPLEMENTATION.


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
    DATA: date TYPE sy-datum.
    me->read_data( date ).

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA: date TYPE sy-datum.
    TRY.
        DATA(return_data) = read_data( date = sy-datum ) .
    ENDTRY.
  ENDMETHOD.


  METHOD read_data.
    TYPES : BEGIN OF it_solisti1 ,
              line TYPE c LENGTH 255,
            END OF it_solisti1.

    DATA : i_objtx  TYPE STANDARD TABLE OF it_solisti1,
           i_objtxt TYPE it_solisti1.

    DATA :poamt         TYPE string,
          sesamtt       TYPE string,
          grnamtt       TYPE string,
          sesno         TYPE string,
          sesdate       TYPE string,
          grndate       TYPE string,
          recevie(512)  TYPE c,
          recevie1(512) TYPE c,
          recevie2(512) TYPE c,
          recevie3(512) TYPE c,
          sender(512)   TYPE c.



    SELECT
        a~PurchaseOrder,
        a~PurchasingHistoryDocumentType,
        b~PurchasingHistoryDocumentType AS type,
        a~PostingDate                   AS posting_date,
        ltrim( a~PurchasingHistoryDocument, '0' ) AS document,
        a~ReferenceDocument,
        b~ReferenceDocument             AS refdec,
        a~PurchaseOrderAmount
    FROM I_PurchaseOrderHistoryAPI01 AS a
    LEFT OUTER JOIN I_PurchaseOrderHistoryAPI01 AS b
        ON a~ReferenceDocument = b~ReferenceDocument
       AND b~PurchasingHistoryDocumentType = '2'
    WHERE
        (
            a~PurchasingHistoryDocumentType = 'S'
        )
     OR
        (
            a~PurchasingHistoryDocumentType = '1'
            AND NOT EXISTS (
                SELECT 1
                FROM I_PurchaseOrderHistoryAPI01 AS s
                WHERE s~ReferenceDocument = a~ReferenceDocument
                  AND s~PurchasingHistoryDocumentType = 'S'
            )
        )
    INTO TABLE @DATA(it_final).

    SORT it_final BY PurchaseOrder document.
    DELETE ADJACENT DUPLICATES FROM it_final COMPARING PurchaseOrder document.
    DELETE it_final WHERE refdec IS NOT INITIAL.


    IF it_final  IS NOT INITIAL.

      " Open HTML
      i_objtxt-line = '<HTML><BODY>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR i_objtxt.

      i_objtxt-line = '<p style="font-family:Calibri;font-size:15;">Dear Team,</p>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR i_objtxt.

      i_objtxt-line = '<p>This is to inform you that the following cases have open SES pending as of date. You are requested to review the details and take the necessary action at the earliest to ensure timely processing.</p>'.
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


      i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">PO/WO Amt</th>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR : i_objtxt.


      i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">SES/GRN No.</th>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR : i_objtxt.

      i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">SES/GRN Date</th>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR : i_objtxt.

      i_objtxt-line = '<th bgcolor="#a3d4ba" width="10%">SES/GRN Amt</th>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR : i_objtxt.





      LOOP AT it_final INTO DATA(wa) WHERE PurchaseOrderAmount <> 0.

        SELECT SINGLE FROM zmm_popay_rep1
        FIELDS
        Reverse
        WHERE PurchaseOrder = @wa-PurchaseOrder
        AND GrnNo = @wa-document
        INTO @DATA(grn_check).

        IF grn_check <> 'YES'.
          SELECT SINGLE FROM zmm_popay_rep1
          FIELDS
          PurchaseOrder,
          CompanyCode,
          VendorName,
          PoGrossAmt
          WHERE PurchaseOrder = @wa-PurchaseOrder
          INTO @DATA(po).


          poamt = po-PoGrossAmt.
          sesamtt = wa-PurchaseOrderAmount.
          sesdate = |{ wa-posting_date+6(2) }-{  wa-posting_date+4(2) }-{  wa-posting_date+0(4) }|.

          i_objtxt-line = '<tr align = "center">'.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CONCATENATE '<td>' wa-PurchaseOrder '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CONCATENATE '<td>' po-CompanyCode '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CONCATENATE '<td>' po-VendorName '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CONCATENATE '<td>' poamt  '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CONCATENATE '<td>' wa-document  '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.
          CONCATENATE '<td>' sesdate   '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CONCATENATE '<td>' sesamtt '</td>' INTO i_objtxt-line SEPARATED BY space.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.

          CLEAR : i_objtxt.  i_objtxt-line = '<tr align = "center">'.
          APPEND i_objtxt TO i_objtx.
          CLEAR : i_objtxt.


          CLEAR : wa,poamt,grnamtt,grndate,sesdate.
        ENDIF.
        CLEAR grn_check.
      ENDLOOP.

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

      DATA emplatetem TYPE string.
      emplatetem = 'Open SES Pending for Action'.

      SELECT FROM zmain_email_cds
      FIELDS
      Ind,
      EmailId
      WHERE EmailName = @emplatetem
      INTO TABLE @DATA(emailid).
      DATA(emailid1) = emailid.

      SORT emailid BY ind.
      DELETE emailid WHERE ind = 'CC'.
      DELETE emailid1 WHERE ind = 'TO'.
      READ TABLE emailid INTO DATA(wa_email) INDEX 1.
      recevie = wa_email-EmailId.

      READ TABLE emailid1 INTO  DATA(wa_email1) INDEX 1.
      recevie1 = wa_email1-EmailId.
      CLEAR : wa_email1.
      READ TABLE emailid1 INTO  wa_email1 INDEX 2.
      recevie2 = wa_email1-EmailId.
      CLEAR : wa_email1.
      READ TABLE emailid1 INTO  wa_email1 INDEX 3.
      recevie3 = wa_email1-EmailId.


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

          IF recevie IS NOT INITIAL.
            lo_mail->add_recipient( recevie ).
          ENDIF.


          IF recevie1 IS NOT INITIAL.
            " Add CC recipients
            lo_mail->add_recipient(
            iv_address = recevie1
            iv_copy    = cl_bcs_mail_message=>cc
          ).
          ENDIF.
          IF recevie2 IS NOT INITIAL.
            " Add CC recipients
            lo_mail->add_recipient(
            iv_address = recevie2
            iv_copy    = cl_bcs_mail_message=>cc
          ).
          ENDIF.
          IF recevie3 IS NOT INITIAL.
            " Add CC recipients
            lo_mail->add_recipient(
            iv_address = recevie3
            iv_copy    = cl_bcs_mail_message=>cc
          ).
          ENDIF.

          lo_mail->set_subject( |Automated Intimation: Open SES Pending for Action | ).
          lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
          iv_content      = lv
          iv_content_type = 'text/html'
          ) ).

          lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
        CATCH cx_bcs_mail INTO lx_bcs_mail.
      ENDTRY.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
