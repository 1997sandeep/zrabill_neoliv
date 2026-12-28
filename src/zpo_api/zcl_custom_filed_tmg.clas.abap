CLASS zcl_custom_filed_tmg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CUSTOM_FILED_TMG IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
  DATA: lt_response TYPE TABLE OF zf4_testtmg.
      DATA:WA1 TYPE zf4_testtmg.
      DATA:lt_current_output TYPE TABLE OF zf4_testtmg.

    DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
    DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
    DATA(lt_clause)        = io_request->get_filter( )->get_as_sql_string( ).
    DATA(lt_fields)        = io_request->get_requested_elements( ).
    DATA(lt_sort)          = io_request->get_sort_elements( ).
    DATA(GET_AGGE)         = io_request->get_aggregation(  ) .
    DATA(GET_AGGE1)         = io_request->get_aggregation(  )->co_standard_aggregation_method .


TRY.
        DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
    ENDTRY.

SELECT  from ztbl_companycode WITH PRIVILEGED ACCESS as a
FIELDS
a~companycode,
a~businessplace,
a~sectioncode
INTO TABLE @DATA(IT) .

MOVE-CORRESPONDING IT TO lt_response .
IF io_request->is_data_requested( ).

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*Paging way to return huge amount of data.

      DATA(lv_offset) = io_request->get_paging( )->get_offset( ).
      DATA(lv_page_size) = io_request->get_paging( )->get_page_size( ).
      DATA(lv_max_rows) = COND #( WHEN lv_page_size = if_rap_query_paging=>page_size_unlimited
                                  THEN 0 ELSE lv_page_size ).
**sorting
      DATA(sort_elements) = io_request->get_sort_elements( ).
      DATA(lt_sort_criteria) = VALUE string_table( FOR sort_element IN sort_elements
                                                 ( sort_element-element_name && COND #( WHEN sort_element-descending = abap_true THEN ` descending`
                                                                                                                                 ELSE ` ascending` ) ) ).
      DATA(lv_sort_string)  = COND #( WHEN lt_sort_criteria IS INITIAL THEN '                                   '
                                                                       ELSE concat_lines_of( table = lt_sort_criteria sep = `, ` ) ).
**requested elements
      DATA(lt_req_elements) = io_request->get_requested_elements( ).
**aggregate
      DATA(lt_aggr_element) = io_request->get_aggregation( )->get_aggregated_elements( ).

      IF lt_aggr_element IS NOT INITIAL.
        LOOP AT lt_aggr_element ASSIGNING FIELD-SYMBOL(<fs_aggr_element>).
          DELETE lt_req_elements WHERE table_line = <fs_aggr_element>-result_element.
          DATA(lv_aggregation) = |{ <fs_aggr_element>-aggregation_method }( { <fs_aggr_element>-input_element } ) as { <fs_aggr_element>-result_element }|.
          APPEND lv_aggregation TO lt_req_elements.
        ENDLOOP.
      ENDIF.
      DATA(lv_req_elements)  = concat_lines_of( table = lt_req_elements sep = `, ` ).
****grouping
      DATA(lt_grouped_element) = io_request->get_aggregation( )->get_grouped_elements( ).
      DATA(lv_grouping) = concat_lines_of(  table = lt_grouped_element sep = `, ` ).



      IF lv_sort_string IS INITIAL .

        SELECT (lv_req_elements) FROM    @lt_response AS a
*                          WHERE (lt_clause)
                               GROUP BY (lv_grouping)
*                                       ORDER BY (lv_sort_string)
                               INTO CORRESPONDING FIELDS OF TABLE @lt_current_output
*                                        OFFSET @lv_offset
                               UP TO @lv_max_rows ROWS.

      ELSE.

        SELECT (lv_req_elements) FROM    @lt_response AS a
*                          WHERE (lt_clause)
                              GROUP BY (lv_grouping)
                                           ORDER BY (lv_sort_string)
                              INTO CORRESPONDING FIELDS OF TABLE @lt_current_output
                                            OFFSET @lv_offset
                              UP TO @lv_max_rows ROWS.

      ENDIF .

    ENDIF .


    TRY.
        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


        io_response->set_total_number_of_records( lines( lt_current_output ) ).
        io_response->set_data( lt_current_output ).

      CATCH cx_root INTO DATA(lv_exception).
        DATA(lv_exception_message) = cl_message_helper=>get_latest_t100_exception( lv_exception )->if_message~get_longtext( ).
    ENDTRY.


  ENDMETHOD.
ENDCLASS.
