USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_PalletMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletMasterDelete 
* PURPOSE	: For delete the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_PalletMasterDelete
(
	@palletMasterId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (SELECT 1 FROM PalletMaster  WITH(NOLOCK) WHERE PalletMasterId=@palletMasterId)
	BEGIN
		DELETE FROM PalletMaster WHERE PalletMasterId=@palletMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
