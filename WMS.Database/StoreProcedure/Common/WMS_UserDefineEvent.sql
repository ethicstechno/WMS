SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_UserDefineEvent')
BEGIN
	DROP PROCEDURE WMS_UserDefineEvent
END
GO

CREATE PROCEDURE [dbo].[WMS_UserDefineEvent]
(
	@ReferenceFormId BIGINT,
	@ReferenceId BIGINT,
	@Actions VARCHAR(20) = 'EDIT',
	@UserMasterId BIGINT,
	@EntryVersion VARCHAR(20) = '',
	@CreatedDeviceId VARCHAR(50) = '',
	@ReturnValue INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Supported @Actions values:
	-- 'ADD', 'EDIT', 'BEFORE DELETE', 'AFTER DELETE'
	-- Example:
	-- IF @ReferenceFormId = 10
	-- BEGIN
	--     IF UPPER(@Actions) IN ('ADD', 'EDIT', 'AMEND', 'INSERT', 'UPDATE')
	--     BEGIN
	--         -- Post save event
	--     END
	--     ELSE IF UPPER(@Actions) = 'BEFORE DELETE'
	--     BEGIN
	--         -- Pre delete event
	--     END
	--     ELSE IF UPPER(@Actions) = 'AFTER DELETE'
	--     BEGIN
	--         -- Post delete event
	--     END
	-- END

	SET @ReturnValue = 1;
	RETURN;
END
GO
