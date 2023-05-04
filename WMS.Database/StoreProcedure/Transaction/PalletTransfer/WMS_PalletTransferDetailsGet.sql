USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDetailsGet 
* PURPOSE	: For get the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDetailsGet]
(
	@palletTransferId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT PT.*,ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FROMPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName
	FROM PalletTransfer PT
	LEFT JOIN LocationMaster LM ON PT.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON PT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON PT.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON PT.ToPalletMasterId = PM1.PalletMasterId
	WHERE PT.PalletTransferId = @palletTransferId

	
	SELECT DISTINCT PTD.*,IM.ItemName,PTD.Quantity - PTD.PendingQuantity AS UsedQuantity
	,PTD.Quantity AS PreQuantity
	FROM PalletTransferDetails PTD
	INNER JOIN	Munim002..ItemMaster IM 
	ON PTD.ItemMasterId=IM.ItemMasterId	
	WHERE PalletTransferId = @palletTransferId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END