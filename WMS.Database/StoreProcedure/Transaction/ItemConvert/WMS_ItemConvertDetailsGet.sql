USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsGet 
* PURPOSE	: For get the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsGet]
(
	@itemConvertId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT PT.*,ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName
	FROM ItemConvert PT
	LEFT JOIN LocationMaster LM ON PT.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON PT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON PT.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON PT.ToPalletMasterId = PM1.PalletMasterId
	WHERE PT.ItemConvertId = @itemConvertId

	
	SELECT DISTINCT PTD.FromItemMasterId AS ItemMasterId,PTD.*,IM.ItemName AS ItemName,IM1.ItemName AS ToItemName
	FROM ItemConvertDetails PTD
	LEFT JOIN	Munim002..ItemMaster IM 
	ON PTD.FromItemMasterId=IM.ItemMasterId	
	LEFT JOIN	Munim002..ItemMaster IM1 
	ON PTD.ToItemMasterId=IM1.ItemMasterId
	WHERE ItemConvertId = @itemConvertId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END