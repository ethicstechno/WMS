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

	
	SELECT ML.*,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(PM.PalletName,'') PalletName,
	ISNULL(AM.AccountName,'') PartyAccountName
	FROM MaterialLoading ML
	LEFT JOIN LocationMaster LM ON ML.LocationMasterId = LM.LocationMasterId
	LEFT JOIN PalletMaster PM ON ML.PalletMasterId = PM.PalletMasterId
	LEFT JOIN Munim002..AccountMaster AM ON ML.PartyAccountMasterId = AM.AccountMasterId
	WHERE ML.MaterialLoadingId = @materialLoadingId

	
	SELECT DISTINCT MLD.*,IM.ItemName ,MLD.Quantity - MLD.PendingQuantity AS UsedQuantity
	,MLD.Quantity AS PreQuantity
	FROM MaterialLoadingDetails MLD
	INNER JOIN	Munim002..ItemMaster IM 
	ON MLD.ItemMasterId=IM.ItemMasterId	
	WHERE MLD.MaterialLoadingId = @materialLoadingId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END