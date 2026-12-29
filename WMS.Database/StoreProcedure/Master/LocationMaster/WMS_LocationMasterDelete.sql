IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationMasterDelete 
* PURPOSE	: For delete the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_LocationMasterDelete
(
	@locationMasterId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM LocationMaster  WITH(NOLOCK) WHERE LocationMasterId=@locationMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO LocationMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationMasterId, LocationCode, LocationName, GodownMasterId,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationMasterId, LocationCode, LocationName, GodownMasterId,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		FROM LocationMaster WITH(NOLOCK)
		WHERE LocationMasterId = @locationMasterId;

		DELETE FROM LocationMaster WHERE LocationMasterId=@locationMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
