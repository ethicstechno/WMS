USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsGet 
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsGet]
(
	@locationTransferId numeric(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @dataLock BIT =0
	

	SELECT SR.*,ISNULL(GM.GodownName,'') GodownName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(LM.LocationName,'') CurrentLocationName,
	ISNULL(PM.PalletName,'') PalletName,
	@dataLock as DataLock
	FROM LocationTransfer SR
	LEFT JOIN  Munim002..GodownMaster GM ON SR.GodownMasterId=GM.GodownMasterId
	LEFT JOIN LocationMaster LM ON SR.CurrentLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON SR.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON SR.PalletMasterId = PM.PalletMasterId
	WHERE SR.LocationTransferId = @locationTransferId

	
	SELECT DISTINCT SOD.*,IM.ItemName
	FROM LocationTransferDetails SOD
	INNER JOIN	Munim002..ItemMaster IM 
	ON SOD.ItemMasterId=IM.ItemMasterId	
	where LocationTransferId = @locationTransferId 

	

	



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END