USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsDelete]
(
	@locationTransferDetailsId numeric(18,0),
	@returnValue bit out
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (select 1 from LocationTransferDetails  WITH(NOLOCK) where LocationTransferDetailsId =@locationTransferDetailsId)
	BEGIN
		DELETE FROM LocationTransferDetails where LocationTransferDetailsId=@locationTransferDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END