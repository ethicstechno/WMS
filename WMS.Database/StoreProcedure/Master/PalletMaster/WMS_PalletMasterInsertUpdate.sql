USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletMasterInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_PalletMasterInsertUpdate

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletMasterInsertUpdate 
* PURPOSE	: For insert the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PalletMasterInsertUpdate
(
	@palletMasterId NUMERIC(18,0),
	@palletName VARCHAR(50),
	@palletCode VARCHAR(10),
	@entryPalletMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@qrCodeURL VARCHAR(1000),
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF NOT EXISTS (SELECT * FROM PalletMaster WHERE PalletMasterId = @palletMasterId)
	BEGIN
		INSERT INTO PalletMaster(
			PalletCode
			,PalletName
			,EntryUserMasterId
			,EntryDateTime
			,EntryVersion
			,DeActivated
			,QRCodeUrl
		) VALUES
		(
			@palletCode
			,@palletName
			,@entryPalletMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
			,@qrCodeURL
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		
		UPDATE PalletMaster SET
			PalletCode = @palletCode
			,PalletName = @palletName
			,EditUserMasterId = @entryPalletMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
			,QRCodeUrl = @qrCodeURL
		WHERE PalletMasterId = @palletMasterId

		SET @returnValue = @palletMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
