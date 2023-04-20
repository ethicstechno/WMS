USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MasterCodeInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MasterCodeInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MasterCodeInsertUpdate 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 20.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MasterCodeInsertUpdate]
(
	@formId smallint,
	@code varchar(10)
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	IF NOT EXISTS (SELECT 1 FROM MasterCode WITH(NOLOCK) WHERE FormId = @formId )
	BEGIN
		
		INSERT INTO MasterCode
		(
			FormId,
			Code
		)
		VALUES
		(		
			@formId,	
			@code
		)

	END
	ELSE
	BEGIN

		UPDATE MasterCode SET 	
		FormId = @formId,	
		Code = @code
		WHERE  FormId = @formId 

	END
	
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END