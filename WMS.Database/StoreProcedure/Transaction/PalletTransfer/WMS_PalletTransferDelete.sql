USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDelete')
BEGIN
	DROP PROCEDURE WMS_PalletTransferDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDelete 
* PURPOSE	: For delete the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDelete]
(
	@palletTransferId NUMERIC(18,0),
	@returnValue bit OUT
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (SELECT 1 FROM PalletTransfer  WITH(NOLOCK) WHERE PalletTransferId=@palletTransferId)
	BEGIN
		DELETE FROM PalletTransferDetails where palletTransferId=@palletTransferId
		DELETE FROM PalletTransfer where palletTransferId=@palletTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END