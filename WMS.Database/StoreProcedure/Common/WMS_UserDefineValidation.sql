SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_UserDefineValidation')
BEGIN
	DROP PROCEDURE WMS_UserDefineValidation
END
GO

CREATE PROCEDURE [dbo].[WMS_UserDefineValidation]
(
	@ReferenceFormId BIGINT,
	@ReferenceId BIGINT,
	@Actions VARCHAR(20),
	@UserMasterId BIGINT,
	@EntryVersion VARCHAR(20) = '',
	@CreatedDeviceId VARCHAR(50) = '',
	@ReturnValue INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Supported @Actions values:
	-- 'ADD', 'EDIT', 'BEFORE DELETE', 'AFTER DELETE', 'GET'
	-- Example:
	-- IF @ReferenceFormId = 10 AND UPPER(@Actions) = 'BEFORE DELETE'
	-- BEGIN
	--     RAISERROR('User-defined validation message.', 16, 1);
	-- END

	SET @ReturnValue = 1;
	RETURN;
END
GO
