#INCLUDE "TOTVS.CH"
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TBICONN.CH"
#INCLUDE "aarray.CH"
#Include "json.ch"
#INCLUDE "RESTFUL.CH"

WSRESTFUL asvendedores DESCRIPTION "Vend Agro Sales"

	//WSDATA limit      AS INTEGER
	//WSDATA offset     AS INTEGER
	//WSDATA code  AS STRING
	WSMETHOD GET DESCRIPTION "Vend AgroSales" WSSYNTAX "/asvendedores"

END WSRESTFUL

WSMETHOD GET WSRECEIVE limit, offset, code WSSERVICE asvendedores
	LOCAL aClientes := {}
	local objClientes
	

	::SetContentType("application/json;charset=utf-8")

	OrdenConsul	:= GetNextAlias()
	BeginSql Alias OrdenConsul
		select A3_COD AS CODIGO,s.A3_NOME AS NOMBRE,s.A3_USUCVEN  AS SUCURSAL_VENDEDOR, CASE 
		WHEN s.A3_MSBLQL ='1'  THEN 'Inactivo' 
		WHEN  s.A3_MSBLQL  ='2'  THEN 'Activo' 
		ELSE 'Sin asignar'
		END AS ESTATUS   from SA3010 s WHERE s.D_E_L_E_T_ =' '
		
	EndSql

	DbSelectArea(OrdenConsul) // seleccionar area Area

	While !(OrdenConsul)->(Eof())

objClientes := JsonObject():new()
		objClientes['CODIGO']	:= (OrdenConsul)->CODIGO
		objClientes['NOMBRE']	:= ALLTRIM((OrdenConsul)->NOMBRE)
		objClientes['SUCURSAL_VENDEDOR']	:= ALLTRIM((OrdenConsul)->SUCURSAL_VENDEDOR)
		objClientes['ESTATUS']	:= ALLTRIM((OrdenConsul)->ESTATUS)
		aadd(aClientes,objClientes)
		(OrdenConsul)->(dbSkip())
	END

	cJson := FWJsonSerialize(aClientes,.T.,.T.)

	cJson := EncodeUtf8(cJson)
	cJson := DecodeUTF8(cJson)

	::SetResponse(cJson)

Return .T.
