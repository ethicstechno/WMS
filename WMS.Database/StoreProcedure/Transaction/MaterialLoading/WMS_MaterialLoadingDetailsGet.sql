USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsGet  0
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsGet]
(
	@materialLoadingId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT LT.*,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(PM.PalletName,'') PalletName
	FROM MaterialLoading LT
	LEFT JOIN LocationMaster LM ON LT.LocationMasterId = LM.LocationMasterId
	LEFT JOIN PalletMaster PM ON LT.PalletMasterId = PM.PalletMasterId
	WHERE LT.MaterialLoadingId = @materialLoadingId

	
	SELECT DISTINCT LTD.*,IM.ItemName ,LTD.Quantity - LTD.PendingQuantity AS UsedQuantity
	FROM MaterialLoadingDetails LTD
	INNER JOIN	Munim002..ItemMaster IM 
	ON LTD.ItemMasterId=IM.ItemMasterId	
	WHERE LTD.MaterialLoadingId = @materialLoadingId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END