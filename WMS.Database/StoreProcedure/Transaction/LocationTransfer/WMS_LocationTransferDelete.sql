USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDelete')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDelete 
* PURPOSE	: For delete the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDelete]
(
	@locationTransferId numeric(18,0),
	@returnValue bit out
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (select 1 from LocationTransfer  WITH(NOLOCK) where LocationTransferId=@locationTransferId)
	BEGIN
		DELETE FROM LocationTransferDetails where LocationTransferId=@locationTransferId
		DELETE FROM LocationTransfer where LocationTransferId=@locationTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END