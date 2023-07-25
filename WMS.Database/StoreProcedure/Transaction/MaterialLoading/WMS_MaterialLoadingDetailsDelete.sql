USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsDelete]
(
	@materialLoadingDetailsId NUMERIC(18,0),
	@returnValue bit OUT
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @documentType VARCHAR(50);
	DECLARE @count int;
	DECLARE @Counter INT 
	SET @Counter=1

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetails  WITH(NOLOCK) WHERE MaterialLoadingDetailsId =@materialLoadingDetailsId)
	BEGIN
		DELETE FROM MaterialLoadingDetails where MaterialLoadingDetailsId=@materialLoadingDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END