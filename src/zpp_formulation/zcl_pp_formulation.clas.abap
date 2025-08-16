CLASS zcl_pp_formulation DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_pp_formulation IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
*    IF io_request->is_data_requested(  ).
    DATA: lt_response    TYPE TABLE OF zdd_formulation,
          ls_response    LIKE LINE OF lt_response,
          lt_responseout LIKE lt_response,
          ls_responseout LIKE LINE OF lt_responseout.
    DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
    DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
    DATA(lv_max_rows) = COND #( WHEN lv_top = if_rap_query_paging=>page_size_unlimited THEN 0
                                ELSE lv_top ).
    DATA(lt_parameter)     = io_request->get_parameters( ).
    DATA(lt_fields)        = io_request->get_requested_elements( ).
    DATA(lt_sort)          = io_request->get_sort_elements( ).
    TRY.
        DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
        DATA(lv_catch) = 1.
    ENDTRY.

    """"  write logic """""""""""""""""

    LOOP AT lt_filter_cond INTO DATA(ls_filter_cond).
      IF ls_filter_cond-name = 'PRODUCT'.
        DATA(lt_itemcode) = ls_filter_cond-range[].
      ENDIF.
      IF ls_filter_cond-name = 'PRODUCT_DES'.
        DATA(lt_prod_des) = ls_filter_cond-range[].
      ENDIF.
    ENDLOOP.


    IF lt_itemcode IS NOT INITIAL.
      LOOP AT lt_itemcode INTO DATA(wa_itemcode).

        DATA : var1 TYPE c LENGTH 18.

        IF wa_itemcode-low IS NOT INITIAL.
          var1 = wa_itemcode-low.
          wa_itemcode-low = |{ var1 ALPHA = IN }|.    " add leading zero
        ENDIF.

        IF wa_itemcode-high IS NOT INITIAL.
          CLEAR var1.
          var1 = wa_itemcode-high.
          wa_itemcode-high = |{ var1 ALPHA = IN }|.
        ENDIF.
        MODIFY lt_itemcode FROM wa_itemcode.
      ENDLOOP.
    ENDIF.

    IF lt_prod_des IS NOT INITIAL.
      LOOP AT lt_prod_des INTO DATA(wa_prod_des).
        IF wa_prod_des-low IS NOT INITIAL.
          wa_prod_des-low = to_upper( wa_prod_des-low ).
        ENDIF.
        IF wa_prod_des-high IS NOT INITIAL.
          wa_prod_des-high = to_upper( wa_prod_des-high ).
        ENDIF.
        modify lt_prod_des from wa_prod_des.
      ENDLOOP.
    ENDIF.





    SELECT FROM
    i_product AS a
    LEFT JOIN I_ProductText AS b ON a~product = b~Product AND b~Language = 'E'
    LEFT JOIN I_ProductionVersion AS c ON a~product = c~Material
    FIELDS
    a~product,
    b~ProductName,
    c~ProductionVersionText,
    c~ProductionVersionIsLocked
    WHERE a~ProductType = 'ZSFC' AND
    a~Product IN @lt_itemcode AND
    b~ProductName IN @lt_prod_des
    INTO TABLE @DATA(lt).

    LOOP AT lt INTO DATA(wa).
      ls_response-product = wa-Product.
      SHIFT ls_response-product  LEFT DELETING LEADING '0'.
      ls_response-product_des = wa-ProductName.
      ls_response-formula_no = wa-ProductionVersionText.
      IF wa-ProductionVersionIsLocked IS INITIAL.
        ls_response-formula_status = 'Active'.
      ELSEIF wa-ProductionVersionIsLocked = '1'.
        ls_response-formula_status = 'Lock'.
      ELSEIF wa-ProductionVersionIsLocked = '2'.
        ls_response-formula_status = 'Locked For Automatic Sourcing'.
      ENDIF.

      APPEND ls_response TO lt_response.
      CLEAR wa.
      CLEAR ls_response.
    ENDLOOP.


    """"""""""""""""""""""""""""""""""""

    lv_max_rows = lv_skip + lv_top.
    IF lv_skip > 0.
      lv_skip = lv_skip + 1.
    ENDIF.

    CLEAR lt_responseout.
    LOOP AT lt_response ASSIGNING FIELD-SYMBOL(<lfs_out_line_item>) FROM lv_skip TO lv_max_rows.
      ls_responseout = <lfs_out_line_item>.
      APPEND ls_responseout TO lt_responseout.
    ENDLOOP.

    io_response->set_total_number_of_records( lines( lt_response ) ).
    io_response->set_data( lt_responseout ).

*    ENDIF.
  ENDMETHOD.
ENDCLASS.
