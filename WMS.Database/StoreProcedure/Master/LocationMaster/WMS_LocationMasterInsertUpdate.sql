USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterInsertUpdate

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationMasterInsertUpdate 
* PURPOSE	: For insert the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_LocationMasterInsertUpdate
(
	@locationMasterId NUMERIC(18,0),
	@locationName VARCHAR(50),
	@locationCode VARCHAR(10),
	@godownMasterId NUMERIC(18,0),
	@entryLocationMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@qrCodeURL VARCHAR(1000),
	@deActivated BIT,
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF NOT EXISTS (SELECT * FROM LocationMaster WHERE LocationMasterId = @LocationMasterId)
	BEGIN
		INSERT INTO LocationMaster(
			LocationCode
			,LocationName
			,GodownMasterId
			,EntryUserMasterId
			,EntryDateTime
			,EntryVersion
			,DeActivated
			,QRCodeUrl
		) VALUES
		(
			@locationCode
			,@Locationname
			,@godownMasterId
			,@entryLocationMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
			,@qrCodeURL
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		
		UPDATE LocationMaster SET
			LocationCode = @locationCode
			,LocationName = @Locationname
			,GodownMasterId = @godownMasterId
			,EditUserMasterId = @entryLocationMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
			,QRCodeUrl = @qrCodeURL
		WHERE LocationMasterId = @LocationMasterId

		SET @returnValue = @LocationMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
