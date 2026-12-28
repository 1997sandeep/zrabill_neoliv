CLASS zmm_po_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.
    CLASS-METHODS:set_data IMPORTING wa_data TYPE zpo_data1.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZMM_PO_DATA IMPLEMENTATION.


METHOD if_apj_dt_exec_object~get_parameters.




 ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.


  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
*    me->out = out.
    "test run of application job
    "since application job cannot be debugged we test it via F9

    data et_message   type table of BAPIRET2.
   data lv_job_text type cl_apj_rt_api=>ty_job_text value 'Demo_Job'.

    data lv_template_name type cl_apj_rt_api=>ty_template_name.

    data ls_start_info type cl_apj_rt_api=>ty_start_info.
    data ls_scheduling_info type cl_apj_rt_api=>ty_scheduling_info.
    data ls_end_info type cl_apj_rt_api=>ty_end_info.

    data lt_job_parameters type cl_apj_rt_api=>tt_job_parameter_value.
    data ls_job_parameters type cl_apj_rt_api=>ty_job_parameter_value.
    data ls_value type cl_apj_rt_api=>ty_value_range.

    data lv_jobname type cl_apj_rt_api=>ty_jobname.
    data lv_jobcount type cl_apj_rt_api=>ty_jobcount.

    data lv_status type cl_apj_rt_api=>ty_job_status.
    data lv_statustext type cl_apj_rt_api=>ty_job_status_text.

    data lv_txt type string.
    data ls_ret type bapiret2.

" Choose the name of the existing job template.
    lv_template_name = 'ZMM_PO_TEMPLATE'.

" The immediate start can't be used when being called from within a RAP business object
" because the underlying API performs an implicit COMMIT WORK.
"   ls_start_info-start_immediately = 'X'.

" Start the job using a timestamp instead. This will start the job immediately but can have a delay depending on the current workload.
    get time stamp field data(ls_ts1).
" Add 1 hour
    data(ls_ts2) = cl_abap_tstmp=>add( tstmp = ls_ts1
                                       secs  = 5 ).

    ls_start_info-timestamp = ls_ts2.

" Periodicity

**    ls_scheduling_info-periodic_granularity = 'D'.
**    ls_scheduling_info-periodic_value = 1.
**    ls_scheduling_info-test_mode = abap_false.
**    ls_scheduling_info-timezone = 'CET'.
**
**    ls_end_info-type = 'NUM'.
**    ls_end_info-max_iterations = 3.

" Fill parameter table:
" Fill the table only if you want to overrule the parameter values
" which are stored in the template.
" The field names in this program must match the field names of the template.

**    ls_job_parameters-name = 'P_TEST1'.
**
**    ls_value-sign = 'I'.
**    ls_value-option = 'EQ'.
**    ls_value-low = 'Test 1'.
**    append ls_value to ls_job_parameters-t_value.
**
**    append ls_job_parameters to lt_job_parameters.
**    clear ls_job_parameters.

    try.

" Some scenarios require that the job key ( = jobname, jobcount) is already known
" before the job is created. The method generate_jobkey creates a valid job key.
" This key can then be passed later on to the method schedule_job, and a job with
" exactly this key is created.

" Optional. You need this call only if you have to know the job key in advance.
"        cl_apj_rt_api=>generate_jobkey(
"          importing
"            ev_jobname  = lv_jobname
"            ev_jobcount = lv_jobcount ).

" If you pass the table lt_job_parameters , then the parameters
" contained in this table are used.
" If you don't pass the table, the parameters contained in the
" job template are used.

        cl_apj_rt_api=>schedule_job(
          exporting
            iv_job_template_name   = lv_template_name
            iv_job_text            = lv_job_text
            is_start_info          = ls_start_info
            is_scheduling_info     = ls_scheduling_info
            is_end_info            = ls_end_info
            it_job_parameter_value = lt_job_parameters
" The following two parameters are optional. If you pass them, they must have been generated
" with the optional call generate_jobkey above.
"           iv_jobname             = lv_jobname
"           iv_jobcount            = lv_jobcount
          importing
            ev_jobname             = lv_jobname
            ev_jobcount            = lv_jobcount
            et_message             = et_message
        ).
catch cx_apj_rt into data(exc).
        lv_txt = exc->get_longtext( ).
        ls_ret = exc->get_bapiret2( ).
        data(ls_ttt) = exc->get_text( ).
        out->write( 'ERROR:' ).
        out->write( lv_txt ).
        out->write( 'msg type =' ).
        out->write( ls_ret-type ).
        out->write( 'msg id =' ).
        out->write( ls_ret-id ).
        out->write( 'msg number =' ).
        out->write( ls_ret-number ).
        out->write( 'msg message =' ).
        out->write( ls_ret-message ).
    endtry.
        out->write( lv_jobname ).
        out->write( lv_jobcount ).

*        cl_apj_rt_api=>get_job_status(
*          exporting
*            iv_jobname         = lv_jobname
*            iv_jobcount        = lv_jobcount
*          importing
*            ev_job_status      = lv_status
*            ev_job_status_text = lv_statustext
*        ).
*
*        out->write( lv_status ).
*        out->write( lv_statustext ).

" Via the following method you can cancel the job
" in the application job context 'cancel' means (as in the Fiori app):
" 1. if the job is running, it will be canceled
" 2. if the job has not yet started, it will be deleted.
" In case the job is periodic, the whole periodicity chain is deleted.

*        cl_apj_rt_api=>cancel_job(
*          exporting
*            iv_jobname  = lv_jobname
*            iv_jobcount = lv_jobcount
*        ).
*

  ENDMETHOD.


 METHOD:set_data .
    DATA:it_po_data TYPE STANDARD TABLE OF zpo_data1.
    DATA: it_po_ver TYPE STANDARD TABLE OF zreason_tbl.
    SELECT MAX( version ) FROM zpo_data1 WHERE PurchaseOrder = @wa_data-purchaseorder INTO @DATA(lv_ver) .
    lv_ver = lv_ver + 1.

      """"""""""""""""""""""""""""""""""""""""""""""""""po f4 insert-start""""""""""""""""""""""""""""

     data : it_tbl type TABLE of zreason_tbl,
        wa_tbl type zreason_tbl.
 SELECT SINGLE FROM I_PurchaseOrderAPI01
 FIELDS
 PurchaseOrder,
 yy1_reason_pdh,
 YY1_Version_Number_PDH
 WHERE PurchaseOrder = @wa_data-purchaseorder
 INTO @DATA(povr).

 wa_tbl-po = povr-PurchaseOrder.
 wa_tbl-version = povr-yy1_version_number_pdh.
 wa_tbl-reason = povr-yy1_reason_pdh.
 wa_tbl-cuky = ''.
 wa_tbl-amt = ''.


 MODIFY zreason_tbl FROM @wa_tbl.
 CLEAR wa_tbl.
"""""""""""""""""""""""""""""""""""""""""""""""""""end""""""""""""""""""""""""""""""""""""""""

 SELECT SINGLE FROM I_PurchaseOrderAPI01
 FIELDS
 PurchaseOrder,
 ReleaseIsNotCompleted
 WHERE PurchaseOrder = @wa_data-purchaseorder
 INTO @DATA(ind).

    SELECT PurchaseOrder,
       @lv_ver  AS version,
       purchaseorderitem,
       material,
       YY1_TAXRATE_PDI,
       PURCHASEORDERITEMTEXT,
       ProductPurchasePointsQtyUnit AS  qtyunit,
       BASEUNIT,
       'INR' AS zcurr,
       br_ncm,
       NetPriceAmount,
       OrderQuantity
       FROM I_PurchaseOrderItemAPI01  WHERE PurchaseOrder = @wa_data-purchaseorder INTO TABLE @DATA(it_po).
    IF sy-subrc IS INITIAL.
      it_po_data = VALUE #(  FOR ls_data IN it_po
                            ( purchaseorder = ls_data-PurchaseOrder
                              purchaseorderitem = ls_data-PurchaseOrderItem
                              material = ls_data-Material
                              version  = ls_data-version
                              qtyunit = ls_data-BASEUNIT
                              br_ncm = ls_data-br_ncm
                              tax_rate = ls_data-YY1_TAXRATE_PDI
                              short_text = ls_data-PURCHASEORDERITEMTEXT
                              netpriceamount = ls_data-NetPriceAmount
                              orderquantity = ls_data-OrderQuantity
                              ind = ind-ReleaseIsNotCompleted )
       ).
      MODIFY zpo_data1 FROM TABLE @it_po_data.
      it_po_ver = VALUE #(  FOR ls_data IN it_po
                            ( po = ls_data-PurchaseOrder
                              version = ls_data-version
                              reason = ''
                              amt  = ''
                              cuky = ''
                             )
       ).
      MODIFY zreason_tbl FROM TABLE @it_po_ver.


    ENDIF.

    CLEAR:lv_ver.
    FREE:it_po_data.
  ENDMETHOD.
ENDCLASS.
