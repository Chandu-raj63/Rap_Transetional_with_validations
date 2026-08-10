CLASS lhc_yabtr_r_so DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR yabtr_r_so RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR yabtr_r_so RESULT result.

    METHODS salestime FOR VALIDATE ON SAVE
      IMPORTING keys FOR yabtr_r_so~salestime.

    METHODS determinapprovtime FOR DETERMINE ON SAVE
      IMPORTING keys FOR yabtr_r_so~determinapprovtime.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR yabtr_r_so RESULT result.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION yabtr_r_so~approve RESULT result.

ENDCLASS.

CLASS lhc_yabtr_r_so IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD salestime.

   DATA: lv_timezone TYPE sy-zonlo,
         lv_date    TYPE sy-datum,
         lv_time    TYPE sy-uzeit.


  READ ENTITIES OF yabtr_r_so
    ENTITY yabtr_r_so
    ALL FIELDS
    with CORRESPONDING #( keys )
    RESULT DATA(li_result).

    LOOP AT li_result INTO DATA(ls_result) .

    CONVERT TIME STAMP  ls_result-SalesTimestamp TIME ZONE lv_timezone INTO
        date lv_date time lv_time.

        if lv_date LT sy-datum.
         APPEND VALUE #(
                          %key = ls_result-%key
                          %msg = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = 'Not Allowed: sales date is in the past'
                                 )


                            ) TO reported-yabtr_r_so.

          ENDIF.


    endloop.


  ENDMETHOD.

  METHOD determinapprovtime.

  DATA: lv_timezeone TYPE sy-zonlo,
        lv_date      TYPE sy-datum,
        lv_time      TYPE sy-uzeit.

  DATA lv_timestamp TYPE timestamp.

   READ ENTITIES OF yabtr_r_so
    ENTITY yabtr_r_so
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(li_result)
    FAILED DATA(li_failed).

    LOOP AT li_result INTO DATA(ls_result).

      CONVERT TIME STAMP ls_result-SalesTimestamp TIME ZONE lv_timezeone INTO DATE lv_date TIME lv_time.

         lv_date = lv_date + 2.

         CONVERT DATE lv_date TIME lv_time INTO TIME STAMP lv_timestamp TIME ZONE 'UTC'.

         MODIFY ENTITIES OF yabtr_r_so
          ENTITY yabtr_r_so
          UPDATE FIELDS ( ApprovalTimestamp )
          WITH VALUE #( (  %key = ls_result-%key  ApprovalTimestamp = lv_timestamp ) ).

    ENDLOOP.


  ENDMETHOD.

  METHOD get_instance_features.

  READ ENTITIES OF yabtr_r_so
       ENTITY yabtr_r_so
       ALL FIELDS
       WITH CORRESPONDING #( keys )
       RESULT DATA(ls_result)
       FAILED DATA(ls_failed).

  result = VALUE #(  FOR  li_result in ls_result

                        LET ApprovalTimestamp = COND #(

                                                WHEN li_result-ApprovalTimestamp IS INITIAL

                                                THEN if_abap_behv=>fc-o-enabled

                                                 ELSE if_abap_behv=>fc-o-disabled


                                                       )

                        IN ( %key = li_result-%key  %action-approve = approvaltimestamp )


                        )  .


  ENDMETHOD.

  METHOD approve.

  DATA lv_timestamp TYPE timestamp.

  READ ENTITIES OF yabtr_r_so
       ENTITY yabtr_r_so
       ALL FIELDS
       WITH CORRESPONDING #( keys )
       RESULT DATA(ls_result)
       FAILED DATA(ls_failed).

    LOOP AT ls_result INTO DATA(li_result) .

    CONVERT DATE sy-datum TIME sy-timlo INTO TIME STAMP lv_timestamp TIME ZONE 'UTC'.

    MODIFY ENTITIES OF yabtr_r_so
           ENTITY yabtr_r_so
           UPDATE FIELDS ( ApprovalTimestamp )
           WITH VALUE #( ( %key = li_result-%key  ApprovalTimestamp = lv_timestamp ) ).

    ENDLOOP.

    READ ENTITIES OF yabtr_r_so
         ENTITY yabtr_r_so
         ALL FIELDS
         WITH CORRESPONDING #( keys )
         RESULT  DATA(ls_result2)
         FAILED  DATA(ls_failed2).

   result = VALUE #( FOR li_result2 IN ls_result2


                    ( %key = li_result2-%key  %param = li_result2 )

                )  .


  ENDMETHOD.

ENDCLASS.
