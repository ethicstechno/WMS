SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_DataLockGet')
BEGIN
	DROP PROCEDURE WMS_DataLockGet
END
GO

CREATE PROCEDURE [dbo].[WMS_DataLockGet]
(
	@FormId DECIMAL(18, 0) = 0,
	@CompanyMasterId DECIMAL(18, 0) = 0
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Static test data for UI/API testing (replace with Munim003..CategoryWiseDataLock query when ready)
	SELECT
		CAST(0 AS DECIMAL(18, 0)) AS CategoryMasterId,
		'2026-12-20' AS DataLockTillDate
	UNION ALL
	SELECT
		CAST(1 AS DECIMAL(18, 0)) AS CategoryMasterId,
		'2026-12-25' AS DataLockTillDate;
END
GO
