CLASS lhc_buffer DEFINITION.
* 1) define the data buffer
  PUBLIC SECTION.
    TYPES tt_posting     TYPE TABLE OF zmm_po_file .
    CLASS-DATA mt_buffer TYPE  tt_posting.
ENDCLASS.
CLASS lhc_ZPO_REL_DATA DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zpo_rel_data RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zpo_rel_data.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zpo_rel_data.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zpo_rel_data.

    METHODS read FOR READ
      IMPORTING keys FOR READ zpo_rel_data RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zpo_rel_data.

ENDCLASS.

CLASS lhc_ZPO_REL_DATA IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    DATA: msg      TYPE string,
          lv_xml   TYPE string,
          lv_xml1   TYPE string,
          lv_tax_text type string,
          template TYPE string,
          result12 TYPE xstring,
          result   TYPE string.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entities>).

      SELECT SINGLE PurchaseOrderType, yy1_pan_no_pdh,SupplierRespSalesPersonName,PurchaseOrderDate,yy1_validitystartdate_pdh, yy1_validityenddate_pdh,
      Supplier,companycode FROM i_purchaseorderapi01 WHERE PurchaseOrder = @<ls_entities>-purchaseorder  INTO @DATA(wa_head).
      DATA:lv_prev_ver TYPE zpo_data1-version.

      lv_prev_ver = <ls_entities>-version.
      SELECT SINGLE plainlongtext FROM I_PurchaseOrderNoteTP_2 WHERE  PurchaseOrder =  @<ls_entities>-purchaseorder AND
                       TextObjectType = 'F01' AND Language = 'E' INTO @DATA(lv_head_text).

      SELECT SINGLE BusinessPartnerName1,BPAddrStreetName,TaxNumber3,CityName,PostalCode,PhoneNumber1 FROM I_Supplier WHERE Supplier = @wa_head-Supplier
      INTO @DATA(lv_ven).

      SELECT SINGLE EmailAddress
        FROM I_BPAddressIndependentEmail WHERE BusinessPartner EQ @wa_head-Supplier INTO @DATA(ls_email).
      SELECT SINGLE FROM ZMM_PLANT_ADDR FIELDS houseno,streetno1,streetno2,pincode
        WHERE plant EQ @wa_head-CompanyCode INTO @DATA(siteadd).

      DATA : comp_add  TYPE string,
             comp_add1 TYPE string,
             comp_add2 TYPE string,
             comp_name type string.
      IF wa_head-CompanyCode EQ '1000'.
        comp_name = 'NEOLIV REAL ESTATE PRIVATE LIMITED'.
        comp_add = '403, 4th Floor, Tower B, The Capital G Block,'.
        comp_add1 = 'Bandra Kurla Complex, Bandra (East), Maharashtra, 400051'.
      ELSEIF wa_head-CompanyCode EQ '1300'.
        comp_name = 'SOUTH BLISS PROPERTIES PRIVATE LIMITED'.
        comp_add = '403, 4th Floor, Tower B, The Capital G Block,'.
        comp_add1 = 'Bandra Kurla Complex, Bandra (East), Maharashtra, 400051'.
      ELSEIF wa_head-CompanyCode EQ '1200'.
        comp_name = 'NORTH BLISS PROPERTIES PRIVATE LIMITED'.
         comp_add = '403, 4th Floor, Tower B, The Capital G Block,'.
        comp_add1 = 'Bandra Kurla Complex, Bandra (East), Maharashtra, 400051'.
      ELSEIF wa_head-CompanyCode EQ '1100'.
        comp_name = 'SOUTH WEST BLISS PRIVATE LIMITED'.
        comp_add = 'Level 6, Wing B , Two Horizon Center, Golf Course '.
        comp_add1 = 'Road, DLF 5, Sector 43, Gurugram, Haryana,122002'.
      ENDIF.

      REPLACE ALL OCCURRENCES OF '&' IN lv_ven-BPAddrStreetName WITH 'And'.
      REPLACE ALL OCCURRENCES OF '&' IN lv_ven-BusinessPartnerName1  WITH 'And'.

      DATA(lv_pan)  = |Pan No:| && |{ wa_head-yy1_pan_no_pdh }|.
      DATA(lv_contact)  = |Contact Person :| && |{ wa_head-SupplierRespSalesPersonName }|.
      DATA(lv_order)  = |Order No:| && |{ <ls_entities>-purchaseorder }|.
      DATA(lv_orderdate)  = |Order Date :| && |{ wa_head-PurchaseOrderDate+6(2) }| && |.| && |{ wa_head-PurchaseOrderDate+4(2) }| && |.| && |{ wa_head-PurchaseOrderDate+0(4) }|.
      DATA(lv_start)  = |Validity Start Date :| && |{ wa_head-YY1_Validitystartdate_PDH+6(2) }| && |.| && |{  wa_head-YY1_Validitystartdate_PDH+4(2) }| && |.| && |{  wa_head-YY1_Validitystartdate_PDH+0(4) }|.
      DATA(lv_end)  = |Validity End Date :| && |{ wa_head-YY1_ValidityEndDate_PDH+6(2) }| && |.| && |{  wa_head-YY1_ValidityEndDate_PDH+4(2) }| && |.| && |{  wa_head-YY1_ValidityEndDate_PDH+0(4) }|.
      DATA(lv_versionold)  = |Version Old :| && |{ <ls_entities>-version }|.
      DATA(lv_versionnew)  = |Version New :| && |{ <ls_entities>-version2 }|.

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
         |<from7>| && |{ siteadd-houseno }{ siteadd-streetno1 }| && |</from7>| &&
         |<from8>| && |{ siteadd-streetno2 }-{ siteadd-pincode }| && |</from8>| &&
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
      |<POITEM>| &&
         |<HeaderRow/>|.
      DATA:lv_basic TYPE zpo_data1-netpriceamount.
      DATA:lv_oldbasic TYPE zpo_data1-netpriceamount.
      DATA:lv_gross TYPE zpo_data1-netpriceamount.
      DATA:lv_tax TYPE zpo_data1-netpriceamount.
      DATA:lv_ctax TYPE zpo_data1-netpriceamount.
      DATA:lv_stax TYPE zpo_data1-netpriceamount.
      DATA:lv_itax TYPE zpo_data1-netpriceamount.
      DATA:lv_oldctax TYPE zpo_data1-netpriceamount.
      DATA:lv_oldstax TYPE zpo_data1-netpriceamount.
      DATA:lv_olditax TYPE zpo_data1-netpriceamount.
****+Common Table Expression
      IF wa_head-PurchaseOrderType  = 'ZP03' OR wa_head-PurchaseOrderType = 'ZP04' .
        WITH
              +prev_ver AS ( SELECT * FROM zpo_rel_data WHERE purchaseorder =  @<ls_entities>-purchaseorder AND version = @lv_prev_ver ),
              +ver AS ( SELECT * FROM zpo_rel_data WHERE purchaseorder =  @<ls_entities>-purchaseorder AND version = @<ls_entities>-version2 )
              SELECT a~purchaseorder,a~version,a~purchaseorderitem,a~material,a~br_ncm,a~short_text,A~DEL,
                    a~uom, b~netpriceamount AS prev_rate,a~tax_rate,a~igst_rate,a~cgst_rate,a~sgst_rate,
                     b~orderquantity AS prev_qty,b~del as perdel,b~igst_rate as old_igst,b~cgst_rate as old_cgst,b~sgst_rate as old_sgst,
                     a~netpriceamount AS curr_rate,a~orderquantity AS curr_qty,
                     ( b~netpriceamount * b~orderquantity  ) AS prev_amt,
                     ( a~netpriceamount * a~orderquantity  ) AS curr_amt
                     FROM +prev_ver AS b
                     LEFT OUTER JOIN +ver AS a ON a~purchaseorder = b~purchaseorder AND a~purchaseorderitem = b~purchaseorderitem
                     INTO  TABLE @DATA(it_tab).
              SORT it_tab by purchaseorder purchaseorderitem.

*        lv_tax_text = 'Total Tax'.
        lv_tax_text = 'CGST'.
        LOOP AT it_tab INTO DATA(wa_tab).
*          lv_basic = lv_basic + wa_tab-curr_amt.
          lv_tax =  lv_tax + ( ( wa_tab-tax_rate / 100 ) * ( wa_tab-curr_amt ) ) .
           if wa_tab-del <> 'L'.
*           IF wa_tab-igst_rate GT 0.
            lv_itax =  lv_itax + ( ( wa_tab-igst_rate / 100 ) * ( wa_tab-curr_amt ) ) .
            lv_olditax =  lv_olditax + ( ( wa_tab-old_igst / 100 ) * ( wa_tab-prev_amt ) ) .
*          ELSE.
          lv_ctax =  lv_ctax + ( ( wa_tab-cgst_rate / 100 ) * ( wa_tab-curr_amt ) ) .
          lv_Stax =  lv_Stax + ( ( wa_tab-sgst_rate / 100 ) * ( wa_tab-curr_amt ) ) .
          lv_oldstax =  lv_oldstax + ( ( wa_tab-old_sgst / 100 ) * ( wa_tab-prev_amt ) ) .
          lv_oldctax =  lv_oldctax + ( ( wa_tab-old_cgst / 100 ) * ( wa_tab-prev_amt ) ) .
*          ENDIF.
          ENDIF.

          DATA(lv_code) = |{ wa_tab-br_ncm }| && | TaxRate- | && |{ wa_tab-tax_rate }| && | % |.
          SHIFT wa_tab-material LEFT DELETING LEADING '0'.
          replace all OCCURRENCES OF '&' in wa_tab-short_text with 'and'.

        IF wa_tab-del = 'L'.
       DATA curr_qty TYPE STRING.
       DATA CURR_rate TYPE STRING.
       DATA curr_amt TYPE STRING.
       DATA prev_amt TYPE STRING.
       curr_qty = '0.00' .
       CURR_rate = '0.00' .
       curr_amt = '0.00' .
       prev_amt = '0.00' .
       ELSE.
       curr_qty =  wa_tab-curr_qty.
       CURR_rate =   wa_tab-CURR_rate.
       curr_amt =  wa_tab-curr_amt.
       prev_amt =  wa_tab-prev_amt.
       ENDIF.
       lv_basic = lv_basic + curr_amt.
       lv_oldbasic = lv_oldbasic + prev_amt.

*       lv_ctax = lv_ctax / 2.
*       lv_Stax = lv_Stax / 2.
 DATA:oldbaseamt TYPE p DECIMALS 2.
   oldbaseamt = oldbaseamt +  wa_tab-prev_amt.

   replace ALL OCCURRENCES OF '&' in wa_tab-short_text with 'and'.
          lv_xml = lv_xml  &&
                   |<Row1>| &&
                      |<Cell1>| && |{ sy-tabix }| && |</Cell1>| &&
                      |<Cell2>| && |{ wa_tab-material }| && |</Cell2>| &&
                      |<Cell3>| && |{ lv_code }| && |</Cell3>| &&
                      |<short>| && |{ wa_tab-short_text } | && |</short>| &&
                      |<Cell4>| &&  |</Cell4>| &&
                      |<Cell5>| && |{ wa_tab-uom }| && |</Cell5>| &&
                      |<Cell6>| && |{ curr_qty }| && |</Cell6>| &&
*                      |<Cell6>| && |{ wa_tab-curr_qty }| && |</Cell6>| &&
*                      |<Cell7>| && |{ wa_tab-CURR_rate }| && |</Cell7>| &&
                      |<Cell7>| && |{ CURR_rate }| && |</Cell7>| &&
                      |<Cell8>| && |{ wa_tab-prev_qty }| && |</Cell8>| &&
                      |<Cell9>| && |{ wa_tab-prev_rate }| && |</Cell9>| &&
                      |<Cell10>| && |{ wa_tab-prev_amt }| && |</Cell10>| &&
*                      |<Cell11>| && |{ wa_tab-curr_amt }| && |</Cell11>| &&
                      |<Cell11>| && |{ curr_amt }| && |</Cell11>| &&
                   |</Row1>|.
                clear : curr_qty,curr_amt,curr_rate,wa_tab.

        ENDLOOP.
      ELSEIF wa_head-PurchaseOrderType  = 'ZP05' OR wa_head-PurchaseOrderType = 'ZP06' .
        WITH
        +prev_ver AS ( SELECT * FROM zpo_rel_data WHERE purchaseorder =  @<ls_entities>-purchaseorder AND version = @lv_prev_ver  ),
        +ver AS ( SELECT * FROM zpo_rel_data WHERE purchaseorder =  @<ls_entities>-purchaseorder AND version = @<ls_entities>-version2  )
        SELECT a~purchaseorder,a~version,a~purchaseorderitem,a~material,a~br_ncm,a~short_text,a~long_text,A~DEL,
              a~uom, b~netpriceamount AS prev_rate,a~tax_rate,b~igst_rate as old_igst,b~cgst_rate as old_cgst,b~sgst_rate as old_sgst,
               b~orderquantity AS prev_qty,
               a~netpriceamount AS curr_rate,a~orderquantity AS curr_qty,
               ( b~netpriceamount * b~orderquantity  ) AS prev_amt,
               ( a~netpriceamount * a~orderquantity  ) AS curr_amt,a~igst_rate,a~cgst_rate,a~sgst_rate,a~hirachy,B~DEL AS DELETE
               FROM +ver AS a
               LEFT OUTER JOIN +prev_ver AS b ON a~purchaseorder = b~purchaseorder AND a~purchaseorderitem = b~purchaseorderitem
               INTO  TABLE @DATA(it_tab_srv).
             sort it_tab_srv by purchaseorder purchaseorderitem.
                lv_tax_text = 'CGST'.
        LOOP AT it_tab_srv INTO DATA(wa_tab_srv).
*          lv_basic = lv_basic + wa_tab_srv-curr_amt.
          if wa_tab_srv-del <> 'L'.
*          IF wa_tab_srv-igst_rate GT 0.
            lv_itax =  lv_itax + ( ( wa_tab_srv-igst_rate / 100 ) * ( wa_tab_srv-curr_amt ) ) .
             lv_olditax =  lv_olditax + ( ( wa_tab_srv-old_igst / 100 ) * ( wa_tab_srv-prev_amt ) ) .
*          ELSE.
          lv_ctax =  lv_ctax + ( ( wa_tab_srv-cgst_rate / 100 ) * ( wa_tab_srv-curr_amt ) ) .
          lv_Stax =  lv_Stax + ( ( wa_tab_srv-sgst_rate / 100 ) * ( wa_tab_srv-curr_amt ) ) .
           lv_oldstax =  lv_oldstax + ( ( wa_tab_srv-old_sgst / 100 ) * ( wa_tab_srv-prev_amt ) ) .
          lv_oldctax =  lv_oldctax + ( ( wa_tab_srv-old_cgst / 100 ) * ( wa_tab_srv-prev_amt ) ) .
*          ENDIF.
          ENDIF.

          lv_code = |{ wa_tab_srv-br_ncm }| && | TaxRate- | && |{ wa_tab_srv-igst_rate + wa_tab_srv-cgst_rate + wa_tab_srv-sgst_rate   }| && | % |.
          SHIFT wa_tab_srv-material LEFT DELETING LEADING '0'.
          CALL METHOD zmm_adobe_print1=>format_xml(
        EXPORTING
          xmldata  = wa_tab_srv-long_text
        RECEIVING
          result_xml   = lv_xml1 ).

       IF wa_tab_srv-del = 'L'.
*       DATA curr_qty TYPE STRING.
*       DATA CURR_rate TYPE STRING.
*       DATA curr_amt TYPE STRING.
       curr_qty = '0.00' .
       CURR_rate = '0.00' .
       curr_amt = '0.00' .
       prev_amt = '0.00' .
       ELSE.
       curr_qty =  wa_tab_srv-curr_qty.
       CURR_rate =   wa_tab_srv-CURR_rate.
       curr_amt =  wa_tab_srv-curr_amt.
       prev_amt =  wa_tab_srv-prev_amt.
       ENDIF.
       lv_basic = lv_basic + curr_amt.
       lv_oldbasic = lv_oldbasic + prev_amt.
    data sno(2) type c.
    sno = sno + 1.
*    DATA:oldbaseamt TYPE string.
   oldbaseamt = oldbaseamt + wa_tab_srv-prev_amt.

replace ALL OCCURRENCES OF '&' in wa_tab_srv-short_text with 'and'.
replace ALL OCCURRENCES OF '&' in lv_xml1 with 'and'.
          lv_xml = lv_xml  &&
                   |<Row1>| &&
*                      |<Cell1>| && |{ wa_tab_srv-hirachy }| && |</Cell1>| &&
                      |<Cell1>| && |{ sno }| && |</Cell1>| &&
                      |<Cell2>| && |{ wa_tab_srv-material }| && |</Cell2>| &&
                      |<Cell3>| && |{ lv_code }| && |</Cell3>| &&
                      |<short>| && |{ wa_tab_srv-short_text } | && |</short>| &&
                      |<Cell4>| && |{ lv_xml1 }| && |</Cell4>| &&
                      |<Cell5>| && |{ wa_tab_srv-uom }| && |</Cell5>| &&
*                      |<Cell6>| && |{ wa_tab_srv-curr_qty }| && |</Cell6>| &&
                      |<Cell6>| && |{ curr_qty }| && |</Cell6>| &&
*                      |<Cell7>| && |{ wa_tab_srv-CURR_rate }| && |</Cell7>| &&
                      |<Cell7>| && |{ CURR_rate }| && |</Cell7>| &&
                      |<Cell8>| && |{ wa_tab_srv-prev_qty }| && |</Cell8>| &&
                      |<Cell9>| && |{ wa_tab_srv-prev_rate }| && |</Cell9>| &&
                      |<Cell10>| && |{ wa_tab_srv-prev_amt }| && |</Cell10>| &&
*                      |<Cell11>| && |{ wa_tab_srv-curr_amt }| && |</Cell11>| &&
                      |<Cell11>| && |{ curr_amt }| && |</Cell11>| &&
                   |</Row1>|.

                   clear : lv_xml1,curr_qty,CURR_rate,curr_amt.
        ENDLOOP.
      ENDIF.



*       lv_ctax = lv_ctax / 2.
*       lv_Stax = lv_Stax / 2.

      DATA:lv_amt_text TYPE string.
      DATA:lv_amt TYPE string.
      data lv_oldgross TYPE string.


      lv_gross =   lv_basic + lv_ctax + lv_stax + lv_itax  ."+ lv_tax.
      lv_oldgross =   oldbaseamt + lv_oldctax + lv_oldstax + lv_olditax  ."+ lv_tax.
      lv_amt =  lv_gross.
      CALL METHOD zamt2words=>number2text(
        EXPORTING
          value = lv_amt
        RECEIVING
          text  = lv_amt_text ).

CALL METHOD zmm_adobe_print1=>format_xml(
        EXPORTING
          xmldata  = lv_head_text
        RECEIVING
          result_xml   = lv_xml1 ).

replace ALL OCCURRENCES OF '&' in lv_ven-BusinessPartnerName1 with 'and'.


      lv_xml = lv_xml  &&
             |</POITEM>| &&
          |</PODATA>| &&
|<Footer>| &&
|<FOOTER>| &&
|<Row1>| &&
|<BASIC>| && |Basic| && |</BASIC>| &&
|<BASICAMT>| && | { oldbaseamt } | && |</BASICAMT>| &&
|<BASIC_VAL>| && |{ lv_basic }| && |</BASIC_VAL>| &&
|</Row1>| &&
|<Row2>| &&
|<CGST>| && |{ lv_tax_text }| && |</CGST>| &&
|<OLDCGST>| && |{ lv_oldctax }| && |</OLDCGST>| &&
|<CGST_AMT>| && |{ lv_ctax }| && |</CGST_AMT>| &&
|</Row2>| &&
|<Row3>| &&
|<SGST>|  && |SGST| && |</SGST>| &&
|<OLDSGST>|  && |{ lv_oldstax }| && |</OLDSGST>| &&
|<SGST_AMT>| && |{ lv_stax }| && |</SGST_AMT>| &&
|</Row3>| &&
|<Row4>| &&
|<IGST>| && |IGST| && |</IGST>| &&
|<OLDIGST>|  && |{ lv_olditax }| && |</OLDIGST>| &&
|<IGST_AMT>|  && |{ lv_itax }| && |</IGST_AMT>| &&
|</Row4>| &&
|<Row5>| &&
|<GROSS>| && |Gross Amt| && |</GROSS>| &&
|<OLDGROSS>| && |{ lv_oldgross }| && |</OLDGROSS>| &&
|<GROSS_AMT>| && |{ lv_gross }| && |</GROSS_AMT>| &&
|</Row5>| &&
|</FOOTER>| &&
|<Words>| && |{ lv_amt_text } | && |</Words>| &&
|<HEADTEXT>| && |{ lv_xml1 } | && |</HEADTEXT>| &&
|</Footer>| &&
|<PAGEFOOTER>| &&
|<PAGEFOOT>| &&
|<Row1>| &&
|<text1>| && |For,{ lv_ven-BusinessPartnerName1 }| && |</text1>| &&
|<text2>| && |For, { comp_name }| && |</text2>| &&
|</Row1>| &&
|<Row2>| &&
|<Cell1>| &&  |</Cell1>| &&
|<Cell2>| && |</Cell2>| &&
|</Row2>| &&
|<Row3>| &&
|<Cell1>| &&  |</Cell1>| &&
|<Cell2>| &&  |</Cell2>| &&
|</Row3>| &&
|<Row4>| &&
|<sign1>| && |Authorized Signatory| && |</sign1>| &&
|<sign2>| && |Authorized Signatory| && |</sign2>| &&
|</Row4>| &&
|</PAGEFOOT>| &&
|</PAGEFOOTER>| &&
|</Body>| &&
|</form1>|.

      template = 'POAMDFORM/POAMDFORM'.



      CALL METHOD zmm_adobe_print1=>getpdf(
        EXPORTING
          xmldata  = lv_xml
          template = template
        RECEIVING
          result   = result12 ).

      IF  result12 IS NOT INITIAL.
        result = result12.

        INSERT VALUE #( purchaseorder = <ls_entities>-purchaseorder version = <ls_entities>-version version2 = <ls_entities>-version2 file_contents = result )
        INTO TABLE lhc_buffer=>mt_buffer.

      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZPO_REL_DATA DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZPO_REL_DATA IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    TYPES tt_posting TYPE TABLE OF zmm_po_file.
    DATA: lt_data TYPE  tt_posting.
    DATA: wa_buffer LIKE LINE OF lt_data.

    lt_data = lhc_buffer=>mt_buffer.

    MODIFY zmm_po_file FROM TABLE @lt_data.

  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
