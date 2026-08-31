*&---------------------------------------------------------------------*
*& Report /ITETR/INVP_COCKPIT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT /itetr/invp_cockpit.

INCLUDE /itetr/invp_cockpit_data.
INCLUDE /itetr/invp_cockpit_clsd.
INCLUDE /itetr/invp_cockpit_clsi.
INCLUDE /itetr/invp_cockpit_pbo.
INCLUDE /itetr/invp_cockpit_pai.

INITIALIZATION.
  go_main = lcl_main=>get_instance( ).
  go_main->initialization( ).

AT SELECTION-SCREEN OUTPUT.
  go_main->selection_screen_output( ).

AT SELECTION-SCREEN.
  go_main->selection_screen_input( ).

START-OF-SELECTION.
  go_main->start_of_selection( ).

END-OF-SELECTION.
  go_main->end_of_selection( ).