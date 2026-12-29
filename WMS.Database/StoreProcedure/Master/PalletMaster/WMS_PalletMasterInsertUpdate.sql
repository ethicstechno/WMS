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
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@qrCodeURL VARCHAR(1000),
	@returnValue NUMERIC(18,0) OUT,
	@actionReason VARCHAR(1000) = NULL
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;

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
			,@entryUserMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
			,@qrCodeURL
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO PalletMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletMasterId, PalletCode, PalletName,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			PalletMasterId, PalletCode, PalletName,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		FROM PalletMaster WITH(NOLOCK)
		WHERE PalletMasterId = @palletMasterId;

		SET @historyId = SCOPE_IDENTITY();
		
		UPDATE PalletMaster SET
			PalletCode = @palletCode
			,PalletName = @palletName
			,EditUserMasterId = @entryUserMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
			,QRCodeUrl = @qrCodeURL
			,HistoryId = @historyId
		WHERE PalletMasterId = @palletMasterId

		SET @returnValue = @palletMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
