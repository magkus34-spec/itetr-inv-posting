class /ITETR/CL_INVP_OPERATIONS definition
  public
  final
  create public .

public section.

  methods GET_INCOMING_INV_DATA
    importing
      !IV_BUKRS type BUKRS
      !IV_INVNO type /ITETR/INVP_TT_INVNO optional
      !IV_LIFNR type /ITETR/INVP_TT_LIFNR optional
      !IV_BLDAT type /ITETR/INVP_TT_BLDAT optional
      !IV_GJAHR type /ITETR/INVP_TT_GJAHR optional
      !IV_TAXID type /ITETR/INVP_TT_TAXID optional
      !IV_BSART type /ITETR/INVP_TT_BSART optional
      !IV_SAPPR type /ITETR/INVP_TT_SAPPR optional
      !IV_EKGRP type /ITETR/INVP_TT_EKGRP optional
      !IV_FIELD type CHAR1 optional
    returning
      value(ET_INV_DATA) type /ITETR/INVP_TT_INCMNG_INV_LIST .
protected section.
private section.
ENDCLASS.



CLASS /ITETR/CL_INVP_OPERATIONS IMPLEMENTATION.


  METHOD get_incoming_inv_data.
    CASE iv_field.
      WHEN abap_true.
        SELECT invh~* ,
               ekko~ekgrp,
               ekko~bsart,
               ekko~waers AS po_waers,
               ekko~wkurs AS po_kursf,
               ekko~zterm
               FROM /itetr/invp_invh AS invh
               LEFT JOIN ekko ON ekko~ebeln EQ invh~orderid
               WHERE invh~bukrs     EQ @iv_bukrs
                 AND invh~invno     IN @iv_invno
                 AND invh~bldat     IN @iv_bldat
                 AND invh~gjahr     IN @iv_gjahr
                 AND invh~lifnr     IN @iv_lifnr
                 AND invh~taxid     IN @iv_taxid
                 AND ekko~bsart     IN @iv_bsart
                 AND invh~sap_belnr EQ @space
                  OR EXISTS ( SELECT belnr FROM rbkp  WHERE rbkp~belnr EQ invh~belnr
                                                        AND rbkp~gjahr EQ invh~gjahr
                                                        AND rbkp~stblg IS NOT INITIAL )
               INTO CORRESPONDING FIELDS OF TABLE @et_inv_data
.
      WHEN abap_false.
        SELECT invh~* ,
               ekko~ekgrp,
               ekko~bsart,
               ekko~waers AS po_waers,
               ekko~wkurs AS po_kursf,
               ekko~zterm
               FROM /itetr/invp_invh AS invh
               LEFT JOIN ekko ON ekko~ebeln EQ invh~orderid
               WHERE invh~bukrs     EQ @iv_bukrs
                 AND invh~invno     IN @iv_invno
                 AND invh~bldat     IN @iv_bldat
                 AND invh~gjahr     IN @iv_gjahr
                 AND invh~lifnr     IN @iv_lifnr
                 AND invh~taxid     IN @iv_taxid
                 AND ekko~bsart     IN @iv_bsart
                 AND ( invh~sap_belnr NE @space OR invh~sap_belnr IN ( SELECT belnr FROM rbkp  WHERE rbkp~belnr EQ invh~belnr
                                                                                                 AND rbkp~gjahr EQ invh~gjahr
                                                                                                 AND rbkp~stblg EQ @space ) )
               INTO CORRESPONDING FIELDS OF TABLE @et_inv_data.
    ENDCASE.


    SELECT desp~*
           FROM @et_inv_data AS inv_data
           INNER JOIN /itetr/invp_desp AS desp ON  desp~docui EQ inv_data~docui
           INTO TABLE @DATA(lt_despatch).

    SELECT inv_data~lifnr,
           lfm1~zterm
           FROM lfm1
           INNER JOIN @et_inv_data AS inv_data ON inv_data~lifnr EQ lfm1~lifnr
           INTO TABLE @DATA(lt_vendor_payment_terms).

    SELECT inv_data~docui,
           wf~wf_decision_desc,
           wf_status_date,
           wf_status_time
           FROM @et_inv_data AS inv_data
           INNER JOIN /itetr/inc_wfstp AS wf ON wf~docui EQ inv_data~docui
           ORDER BY inv_data~docui
           INTO TABLE @DATA(lt_workflow_info).

    SORT lt_workflow_info DESCENDING BY wf_status_date wf_status_time.
    DELETE ADJACENT DUPLICATES FROM lt_workflow_info COMPARING docui.


    LOOP AT et_inv_data ASSIGNING FIELD-SYMBOL(<ls_inv_data>).
      <ls_inv_data>-logic = icon_history.
      IF <ls_inv_data>-staic IS INITIAL.
        <ls_inv_data>-staic = icon_yellow_light.
*        <ls_inv_data>-staic_color = 'Y'.
      ENDIF.

      READ TABLE lt_workflow_info INTO DATA(ls_wf_info) WITH KEY docui = <ls_inv_data>-docui
                                                                 BINARY SEARCH.
      IF sy-subrc EQ 0.
        <ls_inv_data>-wf_decision_descrptn = ls_wf_info-wf_decision_desc.
      ENDIF.
      CLEAR ls_wf_info.


    ENDLOOP.

  ENDMETHOD.
ENDCLASS.