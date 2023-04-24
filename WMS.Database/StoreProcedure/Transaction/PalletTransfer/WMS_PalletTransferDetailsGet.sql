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
	@palletTransferId numeric(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @dataLock BIT =0
	

	SELECT PT.*,ISNULL(LM.LocationName,'') LocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,
	@dataLock as DataLock
	FROM PalletTransfer PT
	LEFT JOIN LocationMaster LM ON PT.LocationMasterId = LM.LocationMasterId
	LEFT JOIN PalletMaster PM ON PT.FromPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON PT.ToPalletMasterId = PM1.PalletMasterId
	WHERE PT.PalletTransferId = @palletTransferId

	
	SELECT DISTINCT PTD.*,IM.ItemName
	FROM PalletTransferDetails PTD
	INNER JOIN	Munim002..ItemMaster IM 
	ON PTD.ItemMasterId=IM.ItemMasterId	
	where PalletTransferId = @palletTransferId 

	

	



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END