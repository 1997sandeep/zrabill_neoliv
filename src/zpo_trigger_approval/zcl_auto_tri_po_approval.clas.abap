CLASS zcl_auto_tri_po_approval DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .


    CLASS-METHODS read_data
      IMPORTING poo  TYPE vbeln_va
                lvll TYPE n.
*                companycode type str
*                cbuser type sy-uname.

    CLASS-DATA: lx_bcs_mail TYPE REF TO cx_bcs_mail,
                sy_dt       TYPE sy-datum.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_AUTO_TRI_PO_APPROVAL IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*    DATA: date TYPE sy-datum.
*    TRY.
*        DATA(return_data) = read_data( cbuser = '12345' companycode = '1000' poo = 234567  ) .
*    ENDTRY.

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
    DATA lv_oldgross TYPE string.


    SELECT  FROM i_purchaseorderapi01
    FIELDS
    PurchaseOrder,CompanyCode, yy1_pan_no_pdh,SupplierRespSalesPersonName, Supplier,
    PurchaseOrderDate,yy1_validitystartdate_pdh, yy1_validityenddate_pdh,YY1_Version_Number_PDH,PurchaseOrderType,PurchasingGroup
     WHERE PurchaseOrder = @poo  INTO TABLE  @DATA(it).  " WHERE PurchaseOrder = '4900000455'



    SORT it BY PurchaseOrder.
    DELETE ADJACENT DUPLICATES FROM it COMPARING PurchaseOrder.

    SELECT   FROM I_PurchaseOrderNoteTP_2
    FIELDS
    plainlongtext
    FOR ALL ENTRIES IN @it
    WHERE  PurchaseOrder =  @it-purchaseorder AND
    TextObjectType = 'F01' AND Language = 'E' INTO TABLE @DATA(lv_head_text).

    LOOP AT it INTO DATA(wa).


      SELECT FROM  I_PurchaseOrderItemAPI01  FIELDS *  WHERE purchaseorder = @wa-PurchaseOrder AND PurchasingDocumentDeletionCode <> 'L' INTO TABLE @DATA(it_MAIN).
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

      SELECT SINGLE FROM i_purchaseorderapi01
      FIELDS YY1_Version_Number_PDH
      WHERE purchaseorder = @wa-PurchaseOrder
      INTO @DATA(version).
      SELECT SINGLE FROM zr_mm_plant_addr
      FIELDS *
      WHERE Plant = @wa-CompanyCode
      INTO @DATA(siteadd).

      DATA ver(2) TYPE n.
      ver = version - 01.


      DATA(lv_pan)  = |Pan No:| && |{ wa-yy1_pan_no_pdh }|.
      DATA(lv_contact)  = |Contact Person :| && |{ wa-SupplierRespSalesPersonName }|.
      DATA(lv_order)  = |Order No:| && |{ wa-purchaseorder }|.
      DATA(lv_orderdate)  = |Order Date :| && |{ wa-PurchaseOrderDate+6(2) }| && |.| && |{ wa-PurchaseOrderDate+4(2) }| && |.| && |{ wa-PurchaseOrderDate+0(4) }|.
      DATA(lv_start)  = |Validity Start Date :| && |{ wa-YY1_Validitystartdate_PDH+6(2) }| && |.| && |{  wa-YY1_Validitystartdate_PDH+4(2) }| && |.| && |{  wa-YY1_Validitystartdate_PDH+0(4) }|.
      DATA(lv_end)  = |Validity End Date :| && |{ wa-YY1_ValidityEndDate_PDH+6(2) }| && |.| && |{  wa-YY1_ValidityEndDate_PDH+4(2) }| && |.| && |{  wa-YY1_ValidityEndDate_PDH+0(4) }|.
      DATA(lv_versionold)  = |Version Old :| && |{ ver }|.
      DATA(lv_versionnew)  = |Version New :| && |{ wa-YY1_Version_Number_PDH }|.

      DATA : comp_add  TYPE string,
             comp_add1 TYPE string,
             comp_name TYPE string.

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
*        comp_name = 'North Bliss Properties Private Limited'.
        comp_name = 'WEST BLISS PROPERTIES PRIVATE LIMITED'.
        comp_add = '403, 4th Floor, Tower B, The Capital'.
        comp_add1 = 'G Block, Bandra Kurla Complex, Bandra (East), Maharashtra, 400051'.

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

      SORT it_main by PurchaseOrder PurchaseOrderItem.

      LOOP AT it_main INTO DATA(wa_data) WHERE purchaseorder = wa-purchaseorder.

        SELECT SINGLE FROM I_PurchaseOrderAPI01
        FIELDS
        YY1_Version_Number_PDH
        WHERE PurchaseOrder = @wa_data-PurchaseOrder
        INTO @DATA(wa_ver).

        SELECT SINGLE plainlongtext FROM i_purchaseorderitemnotetp_2
       WHERE  PurchaseOrder =  @wa_data-purchaseorder AND PurchaseOrderItem =  @wa_data-PurchaseOrderItem AND
      TextObjectType = 'F01' AND Language = 'E' INTO @DATA(lv_item_text).
        DATA : it_tbl TYPE zpo_data_save,
               wa_tbl TYPE zpo_data_save.

        SHIFT wa_data-material LEFT DELETING LEADING '0'.
        SHIFT wa_data-PurchaseOrderItem LEFT DELETING LEADING '0'.
        wa_tbl-po = wa_data-PurchaseOrder.
        wa_tbl-poitem = wa_data-PurchaseOrderItem.
        wa_tbl-version = wa-YY1_Version_Number_PDH.
        wa_tbl-mat = wa_data-Material.
        wa_tbl-des = wa_data-PurchaseOrderItemText.
        wa_tbl-rate = wa_data-NetPriceAmount.
        wa_tbl-qty = wa_data-OrderQuantity.
        wa_tbl-amt = wa_data-NetPriceAmount * wa_data-OrderQuantity .
        INSERT zpo_data_save FROM @wa_tbl.
        CLEAR : wa_tbl,wa_ver.



        DATA sno(2) TYPE n VALUE 0.
        SELECT SINGLE FROM zfit_tax_perc FIELDS * WHERE taxcode = @wa_data-TaxCode INTO @DATA(Taxp).


        lv_itax =  lv_itax + ( ( taxp-igst_rate / 100 ) * ( wa_data-orderquantity * wa_data-netpriceamount ) ) .
        lv_ctax =  lv_ctax + ( ( taxp-cgst_rate / 100 ) * ( wa_data-orderquantity * wa_data-netpriceamount ) ) .
        lv_Stax =  lv_Stax + ( ( taxp-sgst_rate / 100 ) * ( wa_data-orderquantity * wa_data-netpriceamount ) ) .


        sno = sno + 1.

        lv_xml = lv_xml  &&
      |<Row1>| &&
      |<sno>{ sno }</sno>| &&
      |<matcode>{ wa_data-material }</matcode>| &&
      |<itemno>{ wa_data-PurchaseOrderItem }</itemno>| &&
      |<hsn>{ wa_data-br_ncm }</hsn>| &&
      |<des1>{ wa_data-PurchaseOrderItemText }</des1>| &&
      |<des>{ lv_item_text }</des>| &&
      |<unit>{ wa_data-BaseUnit }</unit>| &&
      |<rate>{ wa_data-netpriceamount }</rate>| &&
      |<qty>{ wa_data-orderquantity }</qty>| &&
      |<amt>{ wa_data-netpriceamount * wa_data-orderquantity }</amt>| &&
      |</Row1>| .

        lv_basic  = lv_basic + ( wa_data-netpriceamount * wa_data-orderquantity ) .

        CLEAR : wa_data,lv_end,lv_start,lv_orderdate,lv_order,lv_versionnew,lv_versionold,lv_contact,lv_pan,ls_email,
        version ,Taxp,lv_item_text.

      ENDLOOP.

      lv_gross = lv_basic + lv_itax + lv_stax + lv_ctax.
      DATA : amt     TYPE string,
             lv_xml1 TYPE string.
      amt = lv_gross.

      CALL METHOD zamt2words=>number2text(
        EXPORTING
          value = amt
        RECEIVING
          text  = lv_amt_text ).

      READ TABLE lv_head_text INTO DATA(head) INDEX 1.

      CALL METHOD zmm_adobe_print1=>format_xml(
        EXPORTING
          xmldata    = head-PlainLongText
        RECEIVING
          result_xml = lv_xml1 ).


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

        SELECT SINGLE FROM zpo_data_save
        FIELDS
        qty,
        rate
        WHERE po = @poo
        AND version = '01'
        INTO @DATA(wa_first).

SORT it_com by po poitem.

      LOOP AT it_com INTO DATA(wa_com).
        SHIFT wa_com-poitem LEFT DELETING LEADING '0'.

        SELECT SINGLE FROM zpo_data_save
        FIELDS
        qty,
        rate
        WHERE po = @wa_com-po AND poitem = @wa_com-poitem AND version = @wa-YY1_Version_Number_PDH
        AND version <> '01'
        INTO @DATA(rev_first).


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

      template = 'PO_PRINT_APPROVAL/PO_PRINT_APPROVAL'.

      DATA result12 TYPE string.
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
             indctr        TYPE c,
             recevie(512)  TYPE c,
             recevie1(512) TYPE c,
             recevie2(512) TYPE c,
             recevie3(512) TYPE c.

      DATA : it_tab TYPE TABLE OF ztbl_po_app_log,
             wa_tab TYPE ztbl_po_app_log.


      SELECT SINGLE FROM i_purchasinggroup
      FIELDS
      PurchasingGroupName WHERE PurchasingGroup EQ @wa-PurchasingGroup INTO @DATA(po_gpn).

      SELECT SINGLE FROM I_Supplier
      FIELDS
      SupplierName
      WHERE Supplier = @wa-Supplier
      INTO @DATA(supp).

      DATA supplier TYPE string.
      supplier = supp.

      SELECT SINGLE FROM I_PurchaseOrderItemAPI01
      FIELDS
      SUM( NetAmount ) AS amt
      WHERE PurchaseOrder = @wa-PurchaseOrder
      INTO @DATA(amount1).

      DATA amtt TYPE string.
      amtt = amount1.
      DATA: lv_level TYPE n LENGTH 1,
            lv_exist TYPE ztbl_po_app_log-email.


*      SELECT SINGLE FROM ztbl_po_app_log
*      FIELDS
*      MAX( num ) AS num
*      WHERE po = @poo
*      INTO @DATA(lvl).
      SELECT SINGLE FROM I_PurchaseOrderAPI01
      FIELDS
      PurchaseOrder,
      CompanyCode,
      PurchaseOrderType,
      YY1_Version_Number_PDH
      WHERE PurchaseOrder = @poo
      INTO @DATA(pur).

      wa_tab-po    = wa-PurchaseOrder.
*    wa_tab-email = recevie.
      wa_tab-num   = lvll.
      wa_tab-date1 = cl_abap_context_info=>get_system_date( ).
      wa_tab-log = pur-YY1_Version_Number_PDH.
      INSERT ztbl_po_app_log FROM @wa_tab.



      SELECT SINGLE FROM ztbl_po_appr_up
      FIELDS
      email
      WHERE companycode = @pur-CompanyCode
      AND type = @pur-PurchaseOrderType
      AND level1 = @lvll
      INTO @DATA(appemail).


     recevie = appemail.

      """""""""""""""""""""""""""""""""""""""""""""""""""""""ztable upadte for po aging report---start"""""""""""""""""""""""

      """""""po
      SELECT SINGLE  FROM I_WorkflowStatusOverview AS a
     LEFT OUTER JOIN I_WorkflowRecipients_V2 AS b ON a~WorkflowInternalID = b~WorkflowInternalID
     FIELDS
     a~NmbrOfCmpltdWrkflwDialogTasks,
     b~WorkflowTaskRecipient,
     b~WorkflowInternalID
     WHERE a~SAPBusinessObjectNodeKey1 = @poo
     INTO @DATA(poapp).

      SELECT SINGLE FROM I_user
      FIELDS
      UserDescription
      WHERE UserID = @poapp-WorkflowTaskRecipient
      INTO @DATA(poappname).

      """""""SES
      SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01
      FIELDS
      PurchasingHistoryDocument
      WHERE PurchaseOrder = @poo
      AND PurchasingHistoryDocumentType IN ( 'S' ,'1' )
      INTO @DATA(sesappr).

      SELECT SINGLE  FROM I_WorkflowStatusOverview AS a
     LEFT OUTER JOIN I_WorkflowRecipients_V2 AS b ON a~WorkflowInternalID = b~WorkflowInternalID
     FIELDS
     a~NmbrOfCmpltdWrkflwDialogTasks,
     b~WorkflowTaskRecipient,
     b~WorkflowInternalID
     WHERE a~SAPBusinessObjectNodeKey1 = @sesappr
     INTO @DATA(SESapp).

      SELECT SINGLE FROM I_user
      FIELDS
      UserDescription
      WHERE UserID = @SESapp-WorkflowTaskRecipient
      INTO @DATA(sesappname).

      """"Invoice
      SELECT SINGLE FROM I_PurchaseOrderHistoryAPI01
      FIELDS
      PurchasingHistoryDocument
       WHERE PurchaseOrder = @poo
        AND PurchasingHistoryDocumentType = '2'
        INTO @DATA(invappr).
      SELECT SINGLE  FROM I_WorkflowStatusOverview AS a
     LEFT OUTER JOIN I_WorkflowRecipients_V2 AS b ON a~WorkflowInternalID = b~WorkflowInternalID
     FIELDS
     a~NmbrOfCmpltdWrkflwDialogTasks,
     b~WorkflowTaskRecipient,
     b~WorkflowInternalID
     WHERE a~SAPBusinessObjectNodeKey1 = @poo
     INTO @DATA(invapprid).

      SELECT SINGLE FROM I_user
      FIELDS
      UserDescription
      WHERE UserID = @invapprid-WorkflowTaskRecipient
      INTO @DATA(invappname).

      DATA : it_app1 TYPE TABLE OF zposesinv_app_1,
             wa_app1 TYPE zposesinv_app_1.


      wa_app1-po    = wa-PurchaseOrder.
      wa_app1-pono   =  1.
      wa_app1-pocbuser = poapp-WorkflowTaskRecipient.
      wa_app1-pocbusername = poappname.
      wa_app1-ses = sesappr.
      wa_app1-sescbuser = SESapp-WorkflowTaskRecipient .
      wa_app1-sesbusername = sesappname .
      wa_app1-inv = invappr.
      wa_app1-invcbuser = invapprid-WorkflowTaskRecipient.
      wa_app1-invbusername = invappname .
      MODIFY zposesinv_app_1 FROM @wa_app1.


      """"""""""""""""""""""""""""""""""""""""""""""""""""""""end""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA : it_ver TYPE TABLE OF ZPO_VERSION_SAVE,
           wa_verr TYPE ZPO_VERSION_SAVE.
           SELECT SINGLE from ZPO_VERSION_SAVE
           FIELDS
           max( version ) as version
           WHERE purchaseorder = @wa-PurchaseOrder
           into @data(veerr).
           if veerr is INITIAL.
             wa_verr-purchaseorder    = wa-PurchaseOrder.
             wa_verr-version   =  01.
             MODIFY ZPO_VERSION_SAVE FROM @wa_verr.
           else.
            wa_verr-purchaseorder    = wa-PurchaseOrder.
            wa_verr-version   = wa_verr-version + 01.
             MODIFY ZPO_VERSION_SAVE FROM @wa_verr.
            endif.





      CLEAR: i_objtx.
      i_objtxt-line = '<HTML> <BODY>'.
      APPEND i_objtxt TO i_objtx.
      CLEAR : i_objtxt.

      CONCATENATE '<p style="font-family:Calibri;font-size:16;">' 'Dear Sir/Madam,' INTO i_objtxt-line.
      APPEND i_objtxt TO i_objtx.
      CLEAR : i_objtxt.


      CONCATENATE '<p>' 'Please approve the Purchase/Work Order'  '<b>' wa-PurchaseOrder '</b>' 'is created for' '<b>' supplier '</b>' '<p>'
      'Purchase/Work Order Net Amount is' '<b>' amtt '</b>' INTO i_objtxt-line SEPARATED BY space.
      APPEND i_objtxt-line TO i_objtx.
      CLEAR : i_objtxt .

      CONCATENATE '<p><b><a href="https://my419699.s4hana.cloud.sap/ui#ChangeRecord-displayInbox?allItems=true&showAdditionalAttributes=true&/empty_view">'
               'Click here to approve the PO'
               '</a></b></p>'
      INTO i_objtxt-line SEPARATED BY space.
      APPEND i_objtxt-line TO i_objtx.
      CLEAR : i_objtxt .

      CONCATENATE '<p>' 'Kindly do the needful.'  INTO i_objtxt-line SEPARATED BY space.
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

          IF recevie IS NOT INITIAL.
            lo_mail->add_recipient( recevie ).
          ENDIF.

************************************************************************************************************************************************
          DATA doc TYPE string.
          doc = 'PurchaseOrder.pdf'.
          lo_mail->set_subject( | 'Approval for Purchase Order '{ po_gpn }-{ wa-PurchaseOrder } 'is Pending' | ).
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


      CLEAR : wa.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
