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

	
	SELECT IC.*,ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName
	FROM ItemConvert IC
	LEFT JOIN LocationMaster LM ON IC.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON IC.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON IC.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON IC.ToPalletMasterId = PM1.PalletMasterId
	WHERE IC.ItemConvertId = @itemConvertId

	
	SELECT DISTINCT ICD.FromItemMasterId AS ItemMasterId,ICD.*,IM.ItemName AS ItemName
	,IM1.ItemName AS ToItemName,ICD.Quantity - ICD.PendingQuantity AS UsedQuantity
	FROM ItemConvertDetails ICD
	LEFT JOIN	Munim002..ItemMaster IM 
	ON ICD.FromItemMasterId=IM.ItemMasterId	
	LEFT JOIN	Munim002..ItemMaster IM1 
	ON ICD.ToItemMasterId=IM1.ItemMasterId
	WHERE ItemConvertId = @itemConvertId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END