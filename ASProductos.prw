#INCLUDE "TOTVS.CH"
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TBICONN.CH"
#INCLUDE "aarray.CH"
#Include "json.ch"
#INCLUDE "RESTFUL.CH"

WSRESTFUL asproductos DESCRIPTION "Productos AS"

	WSDATA limit      AS INTEGER
	WSDATA offset     AS INTEGER
	WSDATA code  AS STRING
	WSMETHOD GET DESCRIPTION "Productos AS" WSSYNTAX "/asproductos"

END WSRESTFUL

WSMETHOD GET WSRECEIVE limit, offset WSSERVICE asproductos
	LOCAL aProds := {}
	local objProducto
	

	::SetContentType("application/json;charset=utf-8")

	OrdenConsul	:= GetNextAlias()
	
	cTipoProd :=	"%%" // filtro por tipo de producto
	cProdCode :="%%" // codigo de producto
	

	if !empty(::code)
		cProdCode := "% AND B1_COD = '"+ ::code +"' %"
	endif



	BeginSql Alias OrdenConsul
		select B1_COD as CODIGO, 
		B1_DESC AS NOMBRE,
		CASE B1_USEGMEN
		WHEN '1'
		THEN 'ACCESORIOS'
		WHEN '2'
		THEN 'AVES'
		WHEN '3'
		THEN 'AVES-CERDOS'
		WHEN '4'
		THEN 'CERDOS'
		WHEN '5'
		THEN 'CULTIVOS AGRICULAS'
		WHEN '6'
		THEN 'MASCOTAS'
		WHEN '7'
		THEN 'PASTURAS'
		WHEN '8'
		THEN 'RUMIANTES' END AS SEGMENTO ,
		Z16.Z16_DESCRI AS FABRICANTE ,  
		Z22.Z22_DESCRI AS DES_, 
		Z24.Z24_DESCRI AS SUB_DES,
		Z15.Z15_DESCRI AS PRINCIPIO_ACTIVO,
		SAH.AH_DESCES AS UNIDAD_MEDIDA,
		Z17.Z17_DESCRI AS TIPO_ACTIVIDAD,
		ISNULL(PVP.DA1_PRCVEN, 0) PRECIO_REF,
		SB2.B2_QATU  AS STOCK
		from SB1010 SB1
		LEFT join  SB5010 SB5 ON SB1.B1_COD = SB5.B5_COD
		left join Z16010 Z16 on SB1.B1_UFABRIC = Z16.Z16_COD
		left join Z17010 Z17 on SB1.B1_USUBCAT  = Z17.Z17_COD
		left join SAH010 SAH on SB1.B1_UM = SAH.AH_UNIMED 
		left join Z15010 Z15 on SB1.B1_UPRINCA = Z15.Z15_COD
		left join Z22010 Z22 on SB1.B1_UDIVISI = Z22.Z22_COD
		left join Z24010 Z24 on SB1.B1_USUBDES = Z24.Z24_COD
		left join SB2010 SB2 on SB1.B1_COD  = SB2.B2_COD  AND SB2.B2_FILIAL ='0105' AND SB2.B2_LOCAL ='01'
		left join DA1010 PVP ON PVP.D_E_L_E_T_ != '*'
		AND SB1.B1_COD = PVP.DA1_CODPRO 
		AND PVP.DA1_CODTAB = '005' AND PVP.DA1_FILIAL = '0105'
		left join DA1010 PVI ON PVI.D_E_L_E_T_ != '*'
		AND SB1.B1_COD = PVI.DA1_CODPRO 
		AND PVI.DA1_CODTAB = '004' AND  PVI.DA1_FILIAL = '0105'
		WHERE SB1.D_E_L_E_T_ =' ' 
		and B1_UESTPRO ='1' 
		AND SB1.B1_LOCPAD !='GG'
		AND SB1.B1_TIPO IN ('ME','SM','MP')
		GROUP BY B1_COD,B1_DESC,B1_USEGMEN,Z16.Z16_DESCRI, Z22.Z22_DESCRI,Z24.Z24_DESCRI,Z15_DESCRI,SAH.AH_DESCES,Z17.Z17_DESCRI,PVP.DA1_PRCVEN,SB2.B2_QATU
	EndSql

	DbSelectArea(OrdenConsul) // seleccionar area Area

	While !(OrdenConsul)->(Eof())

		objProducto := JsonObject():new()
		objProducto['CODIGO']	:= (OrdenConsul)->CODIGO
		objProducto['NOMBRE']	:= ALLTRIM((OrdenConsul)->NOMBRE)
		objProducto['SEGMENTO']	:= ALLTRIM((OrdenConsul)->SEGMENTO)
		objProducto['FABRICANTE']	:= ALLTRIM((OrdenConsul)->FABRICANTE)
		objProducto['DES_']	:= ALLTRIM((OrdenConsul)->DES_)
		objProducto['SUB_DES']	:= ALLTRIM((OrdenConsul)->SUB_DES)
		objProducto['PRINCIPIO_ACTIVO']	:= ALLTRIM((OrdenConsul)->PRINCIPIO_ACTIVO)
		objProducto['UNIDAD_MEDIDA']	:= ALLTRIM((OrdenConsul)->UNIDAD_MEDIDA)
		objProducto['TIPO_ACTIVIDAD']	:= ALLTRIM((OrdenConsul)->TIPO_ACTIVIDAD)
		objProducto['PRECIO_REF']	:= (OrdenConsul)->PRECIO_REF
		objProducto['STOCK']	:= (OrdenConsul)->STOCK
		aadd(aProds,objProducto)
		(OrdenConsul)->(dbSkip())
	END

	cJson := FWJsonSerialize(aProds,.T.,.T.)

	cJson := EncodeUtf8(cJson)
	cJson := DecodeUTF8(cJson)

	::SetResponse(cJson)

Return .T.
