&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12
&ANALYZE-RESUME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Procedure 
/*
Author: Lana - SSCorp
Template Name: DBO
Template Library: CSTDDK
Template Version: 1.04
*/
/* Template Definitions ---                                                 */
&SCOPED-DEFINE DBOName          bolyo001
&SCOPED-DEFINE DBOVersion       1.00.00.000

&SCOPED-DEFINE DBOTable         ss-genero
&SCOPED-DEFINE DBOTempTable     tt-{&DBOTable}
&SCOPED-DEFINE DBOQuery         DBOQry

&SCOPED-DEFINE keyField1        id-genero

DEF QUERY {&DBOQuery} FOR {&DBOTable} SCROLLING .
DEF TEMP-TABLE {&DBOTempTable} NO-UNDO LIKE {&DBOTable}
    FIELD r-rowid AS ROWID
    .
DEF TEMP-TABLE tt-constraint NO-UNDO
    FIELD livre_1       AS CHAR
    .
CREATE tt-constraint .

/* Datasul ERP Includes                                                     */
{include/i-prgvrs.i {&DBOName} {&DBOVersion}}

/* Template Includes                                                        */
{cstddk/include/dbocstDefinitions.i}

/* ***************************  Definitions  ***************************    */

/* Parameters Definitions ---                                               */

/* Local Variable Definitions ---                                           */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Procedure
&Scoped-define DB-AWARE no



/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Procedure
   Allow: 
   Frames: 0
   Add Fields to: Neither
   Other Settings: CODE-ONLY
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* DESIGN Window definition (used by the UIB) 
  CREATE WINDOW Procedure ASSIGN
         HEIGHT             = 15.71
         WIDTH              = 44.72.
/* END WINDOW DEFINITION */
                                                                        */
&ANALYZE-RESUME

 


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Procedure 


/* ***************************  Main Block  *************************** */
{cstddk/include/dbocstMainBlock.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&IF DEFINED(EXCLUDE-beforeCreateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE beforeCreateRecord Procedure 
PROCEDURE beforeCreateRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

IF {&DBOTempTable}.id-genero = 0 OR {&DBOTempTable}.id-genero = ? THEN DO:
    ASSIGN {&DBOTempTable}.id-genero = NEXT-VALUE(seq-ss-genero).  
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-openQueryMain) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE openQueryMain Procedure 
PROCEDURE openQueryMain :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
OPEN QUERY {&DBOQuery} FOR EACH {&DBOTable} NO-LOCK INDEXED-REPOSITION .
/**/
RETURN "OK":U .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

&IF DEFINED(EXCLUDE-validateRecord) = 0 &THEN

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validateRecord Procedure 
PROCEDURE validateRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER p-type  AS CHAR NO-UNDO .

/*Chave Duplicada*/
IF p-type = "Create":U THEN DO:
    IF CAN-FIND(FIRST {&DBOTable}
        WHERE {&DBOTable}.id-genero = {&DBOTempTable}.id-genero) THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE
            (INPUT 8 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
             INPUT "J  existe um registro com a chave informada":U , 
             INPUT "":U ) 
            .
    END.
END.

/*Relacionamentos com chave externa*/
IF p-type = "Create":U OR p-type = "Update":U THEN DO:

    IF CAN-FIND(FIRST {&DBOTable}
        WHERE {&DBOTable}.descricao = {&DBOTempTable}.descricao
        AND {&DBOTable}.id-genero <> {&DBOTempTable}.id-genero)  THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE
            (INPUT 8 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
             INPUT "Descri‡Æo j  existente.":U , 
             INPUT "":U ) 
            .
    END.
    
    IF CAN-FIND (FIRST {&DBOTempTable}
        WHERE {&DBOTempTable}.descricao = ?
        OR TRIM({&DBOTempTable}.descricao) = "") THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE
            (INPUT 8 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
             INPUT "Descri‡Æo ‚ obrigat¢ria.":U , 
             INPUT "":U ) 
            .
    END.

END.

/*Relacionamentos com filhos*/
IF p-type = "Delete":U THEN DO:

    /*IF CAN-FIND(FIRST ss-livro OF {&DBOTempTable}) 
    THEN DO:
        RUN insertErrorManual IN THIS-PROCEDURE
            (INPUT 17242 , INPUT "EMS":U , INPUT "ERROR":U , INPUT "":U ,
             INPUT "Registro possui rela‡äes ativas com a tabela Livro":U , 
             INPUT "Tabela: ss-livro":U ) 
            .
    END.   */

END.

/**/
IF CAN-FIND(FIRST RowErrors WHERE RowErrors.ErrorSubType = "ERROR") THEN RETURN "NOK":U .
RETURN "OK":U .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ENDIF

