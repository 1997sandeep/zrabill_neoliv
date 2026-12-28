CLASS zcl_auto_tri_po_print DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
    CLASS-METHODS read_data
     IMPORTING poo TYPE vbeln_va
                .


    CLASS-DATA: lx_bcs_mail TYPE REF TO cx_bcs_mail,
                sy_dt       TYPE sy-datum.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_AUTO_TRI_PO_PRINT IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: date TYPE sy-datum.
    TRY.
*        DATA(return_data) = read_data( date =  '' ) .
    ENDTRY.

  ENDMETHOD.


  METHOD read_data.
    DATA : lv_xml   TYPE string,
           msg      TYPE string,
           template TYPE string,
           result   TYPE string.
      DATA:lv_basic TYPE zpo_data1-netpriceamount.
      DATA:lv_gross TYPE zpo_data1-netpriceamount.
      DATA:lv_ctax TYPE zpo_data1-netpriceamount.
      DATA:lv_stax TYPE zpo_data1-netpriceamount.
      DATA:lv_itax TYPE zpo_data1-netpriceamount.

      DATA:lv_amt_text TYPE string.
      DATA:lv_amt TYPE string.
      data lv_oldgross TYPE string.


    SELECT  FROM i_purchaseorderapi01
    FIELDS
    PurchaseOrder,CompanyCode, yy1_pan_no_pdh,SupplierRespSalesPersonName, Supplier,
    PurchaseOrderDate,yy1_validitystartdate_pdh, yy1_validityenddate_pdh,YY1_Version_Number_PDH
     where PurchaseOrder = @poo  INTO TABLE  @DATA(it).  " WHERE PurchaseOrder = '4900000455' ReleaseIsNotCompleted = '' and

    SORT it BY PurchaseOrder.
    DELETE ADJACENT DUPLICATES FROM IT COMPARING PurchaseOrder.

    loop at it into data(wa).

    SELECT SINGLE FROM  zpo_log_tbl  FIELDS *  WHERE po = @wa-PurchaseOrder and version = @wa-YY1_Version_Number_PDH into  @data(chkk).

    if chkk is INITIAL.
    SELECT FROM  ZPO_REL_DATA  FIELDS *  WHERE purchaseorder = @wa-PurchaseOrder
    and version = @wa-YY1_Version_Number_PDH into TABLE @data(it_MAIN).

*    LOOP AT it_MAIN INTO DATA(wa_tbl).


    SELECT SINGLE plainlongtext FROM I_PurchaseOrderNoteTP_2
    WHERE  PurchaseOrder =  @wa-purchaseorder AND
    TextObjectType = 'F01' AND Language = 'E' INTO @DATA(lv_head_text).

    SELECT SINGLE BusinessPartnerName1,BPAddrStreetName,TaxNumber3,
    CityName,PostalCode,PhoneNumber1
    FROM I_Supplier WHERE Supplier = @wa-Supplier
    INTO @DATA(lv_ven).

    SELECT SINGLE EmailAddress
    FROM I_BPAddressIndependentEmail
    WHERE BusinessPartner EQ @wa-Supplier INTO @DATA(ls_email).

    SELECT SINGLE FROM I_CompanyCode
    FIELDS CompanyCodeName
    WHERE Company EQ @wa-CompanyCode INTO @DATA(comname).

    SELECT SINGLE FROM ZPO_REL_DATA
    FIELDS MAX( version ) AS version
    WHERE purchaseorder = @wa-PurchaseOrder
    into @data(version).
    SELECT SINGLE FROM ZR_MM_PLANT_ADDR
    FIELDS *
    WHERE Plant = @wa-CompanyCode
    into @data(siteadd).

      DATA ver(2) TYPE n.
      ver = version - 01.



      DATA(lv_pan)  = |Pan No:| && |{ wa-yy1_pan_no_pdh }|.
      DATA(lv_contact)  = |Contact Person :| && |{ wa-SupplierRespSalesPersonName }|.
      DATA(lv_order)  = |Order No:| && |{ wa-purchaseorder }|.
      DATA(lv_orderdate)  = |Order Date :| && |{ wa-PurchaseOrderDate+6(2) }| && |.| && |{ wa-PurchaseOrderDate+4(2) }| && |.| && |{ wa-PurchaseOrderDate+0(4) }|.
      DATA(lv_start)  = |Validity Start Date :| && |{ wa-YY1_Validitystartdate_PDH+6(2) }| && |.| && |{  wa-YY1_Validitystartdate_PDH+4(2) }| && |.| && |{  wa-YY1_Validitystartdate_PDH+0(4) }|.
      DATA(lv_end)  = |Validity End Date :| && |{ wa-YY1_ValidityEndDate_PDH+6(2) }| && |.| && |{  wa-YY1_ValidityEndDate_PDH+4(2) }| && |.| && |{  wa-YY1_ValidityEndDate_PDH+0(4) }|.
      DATA(lv_versionold)  = |Version Old :| && |{ ver }|.
      DATA(lv_versionnew)  = |Version New :| && |{ version }|.

        DATA : comp_add  TYPE string,
             comp_add1 TYPE string,
             comp_name type string.

      IF wa-CompanyCode EQ '1000'.
        comp_name = 'NeoLiv Real Estate Private Limited'.
        comp_add = '403, 4th Floor, Tower B, The Capital ,G Block, Bandra Kurla '.
        comp_add1 = ' Complex,Bandra (East),Maharashtra, 400051'.

      ELSEIF wa-CompanyCode EQ '1300'.
        comp_name = 'South Bliss Properties Private Limited'.
        comp_add = '403, 4th Floor, Tower B, The Capital ,G Block, Bandra Kurla '.
        comp_add1 = ' Complex,Bandra (East),Maharashtra, 400051'.

      ELSEIF wa-CompanyCode EQ '1200'.
        comp_name = 'North Bliss Properties Private Limited'.
        comp_add = '403, 4th Floor, Tower B, The Capital,G Block, Bandra Kurla '.
        comp_add1 = 'Complex,Bandra (East),Maharashtra, 400051'.

      ELSEIF wa-CompanyCode EQ '1100'.
        comp_name = 'South West Bliss Private Limited'.
        comp_add = 'Level 6, Wing B , Two Horizon Center,Golf Course Road, '.
        comp_add1 = 'DLF 5, Sector 43,Gurugram, Haryana,122002'.

      ELSEIF wa-CompanyCode EQ '1400'.
        comp_name = 'West Bliss Properties Private Limited '.
        comp_add = '403, 4TH FLOOR,TOWER B, THE CAPITAL, G BLOCK, BKC, '.
        comp_add1 = 'Bandra(East), Mumbai- 400051, Maharashtra, '.

      ENDIF.





      lv_xml = |<form1>| &&
               |<Body>| &&
  |<HEAD>| &&
      |<CCNAME1>| && |{ comp_name }| && |</CCNAME1>| &&
      |<CCNAME2>| && |{ comp_add }|  && |</CCNAME2>| &&
      |<CCNAME3>| && |{ comp_add1 }| && |</CCNAME3>| &&
      |<CCNAME4>| && |WORK / PURCHASE ORDER| && |</CCNAME4>| &&
   |</HEAD>| &&
   |<CCADRESSFROMTO>| &&
      |<TOTABLE>| &&
         |<to>| && |To,| && |</to>| &&
         |<Comp>| && |Company| && |</Comp>| &&
         |<t03>| && |{ lv_ven-BusinessPartnerName1 }| && |</t03>| &&
         |<to4>| && |{ lv_ven-BPAddrStreetName } { lv_ven-CityName } { lv_ven-PostalCode }| && |</to4>| &&
         |<to5>| && |GST NO:{ lv_ven-TaxNumber3 } | && |</to5>| &&
         |<to6>| && |Contact NO:{ lv_ven-PhoneNumber1 } | && |</to6>| &&
         |<to7>| && |Email:{ ls_email }| && |</to7>| &&
         |<to8>| && |{ lv_pan }| && |</to8>| &&
         |<to9>| && |{ lv_contact }| && |</to9>| &&
      |</TOTABLE>| &&
      |<FROMTABLE>| &&
         |<from1>| && |From| && |</from1>| &&
         |<from2>| && |Bill To :| && |</from2>| &&
         |<from3>| && |{ comp_name }| && |</from3>| &&
         |<from4>| && |{ comp_add }| && |</from4>| &&
         |<from5>| && |{ comp_add1 }| && |</from5>| &&
         |<from6>| && |Site Address:| && |</from6>| &&
         |<from7>| && |{ siteadd-Houseno }{ siteadd-Streetno1 }{ siteadd-Streetno2 }| && |</from7>| &&
         |<from8>| && |{ siteadd-City }{ siteadd-Region }{ siteadd-Pincode }{ siteadd-Country }| && |</from8>| &&
         |<from9>| && |</from9>| &&
      |</FROMTABLE>| &&
      |<DATETABle>| &&
         |<date1>| && |{ lv_order }| && |</date1>| &&
         |<date2>| && |{ lv_orderdate }| && |</date2>| &&
         |<date3>| && |</date3>| &&
         |<date4>| && |{ lv_start }| && |</date4>| &&
         |<date5>| && |{ lv_end }| && |</date5>| &&
         |<date6>| && |</date6>| &&
         |<date7>| &&  |{ lv_versionold }| &&  |</date7>| &&
         |<date8>| && |{ lv_versionnew }| && |</date8>| &&
         |<date9>| && |</date9>| &&
      |</DATETABle>| &&
   |</CCADRESSFROMTO>| &&
   |<TermCond>| &&
      |<Term>| && |Please supply the following Materials/items in accordance with your Quotation and subject to following terms and conditions.| && |</Term>| &&
   |</TermCond>| &&   |<PODATA>| &&
      |<POITEM>| .

  loop at it_main into data(wa_data) WHERE purchaseorder = wa-purchaseorder.
   data sno(2) type n VALUE 0.
      SELECT SINGLE plainlongtext FROM I_PURCHASEORDERITEMNOTETP_2
       WHERE  PurchaseOrder =  @wa_data-purchaseorder AND PurchaseOrderItem =  @wa_data-PurchaseOrderItem and
      TextObjectType = 'F01' AND Language = 'E' INTO @DATA(lv_item_text).

     SHIFT wa_data-material LEFT DELETING LEADING '0'.

         if wa_data-del <> 'L'.
            lv_itax =  lv_itax + ( ( wa_data-igst_rate / 100 ) * ( wa_data-orderquantity * wa_data-netpriceamount ) ) .
          lv_ctax =  lv_ctax + ( ( wa_data-cgst_rate / 100 ) * ( wa_data-orderquantity * wa_data-netpriceamount ) ) .
          lv_Stax =  lv_Stax + ( ( wa_data-sgst_rate / 100 ) * ( wa_data-orderquantity * wa_data-netpriceamount ) ) .
*          ENDIF.
          ENDIF.

     sno = sno + 1.

      lv_xml = lv_xml  &&
    |<Row1>| &&
    |<sno>{ sno }</sno>| &&
    |<matcode>{ wa_data-material }</matcode>| &&
    |<hsn>{ wa_data-br_ncm }</hsn>| &&
    |<des>{ wa_data-short_text }</des>| &&
    |<des1>{ lv_item_text }</des1>| &&
    |<unit>{ wa_data-uom }</unit>| &&
    |<rate>{ wa_data-netpriceamount }</rate>| &&
    |<qty>{ wa_data-orderquantity }</qty>| &&
    |<amt>{ wa_data-netpriceamount * wa_data-orderquantity }</amt>| &&
    |</Row1>| .

    lv_basic  = lv_basic + ( wa_data-netpriceamount * wa_data-orderquantity ) .

    clear : wa_data,lv_end,lv_start,lv_orderdate,lv_order,lv_versionnew,lv_versionold,lv_contact,lv_pan,ls_email,
    version,lv_item_text.

    ENDLOOP.

lv_gross = lv_basic + lv_itax + lv_stax + lv_ctax.
 data : amt type string,
 lv_xml1   TYPE string.
 amt = lv_gross.

  CALL METHOD zamt2words=>number2text(
        EXPORTING
          value = amt
        RECEIVING
          text  = lv_amt_text ).

       CALL METHOD zmm_adobe_print1=>format_xml(
        EXPORTING
          xmldata  = lv_head_text
        RECEIVING
          result_xml   = lv_xml1 ).




    lv_xml = lv_xml  &&
           |</POITEM>| &&
        |</PODATA>| &&
|<BASIC_VAL>{ lv_basic }</BASIC_VAL>| &&
|<CGST_AMT>| && |{ lv_ctax }| && |</CGST_AMT>| &&
|<SGST_AMT>| && |{ lv_stax }| && |</SGST_AMT>| &&
|<IGST_AMT>|  && |{ lv_itax }| && |</IGST_AMT>| &&
|<Words>| && |{ lv_amt_text } | && |</Words>| &&
|<GROSS_AMT>{ lv_gross }</GROSS_AMT>| &&
|<HEADTEXT>| && |{ lv_xml1 } | && |</HEADTEXT>| &&
|<text1>| && |For,{ lv_ven-BusinessPartnerName1 }| && |</text1>| &&
|<text2>| && |For, { comname }| && |</text2>| &&
|<sign1>| && |Authorized Signatory| && |</sign1>| &&
|<sign2>| && |Authorized Signatory| && |</sign2>| .




     DATA pre_version TYPE zpo_data_save-version.
      pre_version = wa-YY1_Version_Number_PDH - 01.

      SELECT

      FROM zpo_data_save AS a
      LEFT OUTER JOIN zpo_data_save AS b
        ON a~po     = b~po
       AND a~poitem = b~poitem
       AND b~version           = @pre_version
       FIELDS

          a~po,
          a~poitem,

          " Current fields
          a~Mat       AS curr_mat,
          a~des      AS curr_des,
          a~rate  AS curr_rate,
          a~qty   AS curr_qty,
          ( a~rate * a~qty  ) AS curr_amt,

          " Previous fields
          b~mat        AS pre_mat,
          b~des      AS pre_des,
          b~rate  AS pre_rate,
          b~qty   AS pre_qty,
          ( b~rate * b~qty ) AS pre_amt

      WHERE a~po = @poo
        AND a~version  = @wa-YY1_Version_Number_PDH

      INTO TABLE @DATA(it_com).

 SELECT SINGLE from zpo_data_save
      FIELDS
      qty,
      rate
      WHERE po = @poo
      and version = '01'
      into @data(wa_first).



      LOOP AT it_com INTO DATA(wa_com).

    SHIFT wa_com-poitem LEFT DELETING LEADING '0'.
      SELECT SINGLE from zpo_data_save
      FIELDS
      qty,
      rate
      WHERE po = @wa_com-po and poitem = @wa_com-poitem and version = @wa-YY1_Version_Number_PDH
      and version <> '01'
      into @data(rev_first).


        DATA sno1(2) TYPE n VALUE 0.
        sno1 = sno1 + 1.

        lv_xml = lv_xml  &&
          |<n_Row2>| &&
          |<n_sn>{ sno1 }</n_sn>| &&
          |<n_item>{ wa_com-curr_mat }</n_item>| &&
          |<am_itemno>{ wa_com-poitem }</am_itemno>| &&
          |<n_des>{ wa_com-curr_des }</n_des>| &&
          |<boq_qty>{ wa_first-qty }</boq_qty>| &&
          |<boq_rate>{ wa_first-rate }</boq_rate>| &&
          |<rev_qty>{ rev_first-qty }</rev_qty>| &&
          |<rev_rrate>{ rev_first-rate }</rev_rrate>| &&
          |</n_Row2>| .

        CLEAR : wa_com,rev_first.
        ENDLOOP.
      lv_xml = lv_xml  &&
       |</Body>| &&
       |</form1>|.

      CLEAR :lv_Stax,lv_ctax,lv_itax, comname,lv_gross,lv_basic,lv_ven,lv_amt_text,siteadd,comp_add1,comp_add,comp_name.




*clear :lv_Stax,lv_ctax,lv_itax, comname,lv_gross,lv_basic,lv_ven,lv_amt_text,siteadd,comp_add1,comp_add,comp_name.

    template = 'PO_PRINT/PO_PRINT'.

data result12 type string.
    CALL METHOD zmm_adobe_print1=>getpdf(
      EXPORTING
        xmldata  = lv_xml
        template = template
      RECEIVING
        result   = result12 ).

    DATA print1 TYPE xstring.
    print1 = result12.


    DATA: from_mail(512) TYPE c.
    DATA: cc_mail(512) TYPE c.
    DATA: to_mail(512) TYPE c.
    DATA: to_mail1(512) TYPE c.
    DATA: to_mail2(512) TYPE c.
    DATA: mail(512) TYPE c.
    DATA: companyname(512) TYPE c.
    DATA: Address TYPE string.
    DATA: Adress1  TYPE string .
    DATA: Adress2 TYPE string.

    TYPES : BEGIN OF it_solisti1 ,
              line TYPE c LENGTH 255,
            END OF it_solisti1.

    DATA : i_objtx       TYPE STANDARD TABLE OF it_solisti1,
           i_objtxt      TYPE it_solisti1,
           supplier_name TYPE string,
           lv            TYPE string,
           lv1           TYPE string,
           mail_id(512)  TYPE c,
           indctr        TYPE c.

data : it_tab type TABLE of zpo_log_tbl,
       wa_tab type zpo_log_tbl.

       wa_tab-po = wa-PurchaseOrder.
*       wa_tab-log = 'X'.
       MODIFY zpo_log_tbl FROM @wa_tab.
       CLEAR : wa_tab.

    SELECT  EmailAddress FROM I_BPAddressIndependentEmail WHERE BusinessPartner EQ @wa-Supplier INTO  TABLE @DATA(email).
     read TABLE email into data(wa_email) INDEX 1 .
      to_mail = wa_email .
      clear : wa_email.
      read TABLE email into wa_email INDEX 2 .
      to_mail1 = wa_email .

    CLEAR: i_objtx.
    i_objtxt-line = '<HTML> <BODY>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.

    CONCATENATE '<p style="font-family:Calibri;font-size:16;">' 'Dear Valued Vendor,' INTO i_objtxt-line.
    APPEND i_objtxt TO i_objtx.
    CLEAR : i_objtxt.


    CONCATENATE '<p>' 'This is to inform you that a Purchase Order '  '<b>' wa-PurchaseOrder '</b>'  'has been successfully released and approved in our system.' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .
    CONCATENATE '<p>' 'Please find the attached Purchase Order for your reference and further action. Kindly review the details and proceed as per the agreed terms and conditions.' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .
    CONCATENATE '<p>' 'In case of any clarification or discrepancy, please reach out to us at the earliest.' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .
    CONCATENATE '<p>' 'We look forward to your cooperation.' '<p>' INTO i_objtxt-line SEPARATED BY space.
    APPEND i_objtxt-line TO i_objtx.
    CLEAR : i_objtxt .
     CONCATENATE '<p>' '<b>' 'Regards,' '</b>'  INTO i_objtxt-line SEPARATED BY space.
     APPEND i_objtxt-line TO i_objtx.
     CLEAR : i_objtxt .
     CONCATENATE '<p>' '<b>' 'SAP Communicaton ' '</b>'  INTO i_objtxt-line SEPARATED BY space.
     APPEND i_objtxt-line TO i_objtx.
     CLEAR : i_objtxt .
     CONCATENATE '<p>' 'This is a system-generated email. Please do not reply.'  INTO i_objtxt-line SEPARATED BY space.
     APPEND i_objtxt-line TO i_objtx.
     CLEAR : i_objtxt .


    i_objtxt-line = '</body> </html>'.
    APPEND i_objtxt TO i_objtx.
    CLEAR i_objtxt.


    DATA : v_lines_txt TYPE i,
           v_lines_bin TYPE i.

    v_lines_txt = lines( i_objtx ).

    LOOP  AT i_objtx INTO i_objtxt .
      IF lv = ''.
        lv = i_objtxt.
      ELSE.
        CONCATENATE lv i_objtxt INTO lv.
        CONDENSE lv .
      ENDIF.
    ENDLOOP.

************************************************************************ MAIL ID ***************************************************************
    TRY.
        DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).
        lo_mail->set_sender( 'sap.communication@neoliv.in' ).

        if to_mail is not INITIAL.
        lo_mail->add_recipient( to_mail ).
        endif.
        if to_mail1 is NOT INITIAL.
        lo_mail->add_recipient( to_mail1 ).
        endif.
*         lo_mail->add_recipient( 'sandeep.singh@highbartech.com' ).
*         lo_mail->add_recipient( 'salah.shaikh@highbartech.com' ).
*        lo_mail->add_recipient(
*                               iv_address = 'neoliv.accounts@neoliv.in'
**                                iv_address = 'sandeep.singh@highbartech.com'
*                               iv_copy    = cl_bcs_mail_message=>bcc  ).

************************************************************************************************************************************************
        DATA doc TYPE string.
        doc = 'PurchaseOrder.pdf'.
        lo_mail->set_subject( | 'Purchase Order Released '- { wa-PurchaseOrder } | ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'
        ) ).

        lo_mail->add_attachment( cl_bcs_mail_binarypart=>create_instance(
          iv_content      =  print1
          iv_content_type = 'application/pdf'
          iv_filename     = doc
         ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).

      CATCH cx_bcs_mail INTO lx_bcs_mail.

    ENDTRY.

    CLEAR : lv,i_objtxt,i_objtx.


clear : wa.
endif.
endloop.

  ENDMETHOD.
ENDCLASS.
