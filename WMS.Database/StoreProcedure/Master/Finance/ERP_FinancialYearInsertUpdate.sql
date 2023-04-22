USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='ERP_FinancialYearInsertUpdate')
BEGIN
	
	DROP PROCEDURE ERP_FinancialYearInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: ERP_FinancialYearInsertUpdate 
* PURPOSE	: For insert the financial year records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [ERP_FinancialYearInsertUpdate]
(
	@financialYearId numeric(18,0),
	@startDate datetime,
	@endDate datetime,
	@yearId int,
	@entryUserMasterId numeric(18,0),
	@entryVersion varchar(12),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	IF NOT EXISTS (SELECT 1 FROM FinancialYear WITH(NOLOCK) WHERE FinancialYearId = @financialYearId)
	BEGIN

		INSERT INTO FinancialYear 
		( 
			StartDate,
			EndDate,
			YearId,
			EntryUserMasterId,
			EntryVersion,
			EntryDateTime,
			DeActivated
		)
		VALUES
		(
			@startDate,
			@endDate,
			@yearId,
			@entryUserMasterId,
			@entryVersion,
			GETDATE(),
			0
		)
	
		SET @returnValue = @@IDENTITY

	END
	ELSE
	BEGIN
	
	UPDATE FinancialYear SET
	StartDate=@startDate,
	EndDate=@endDate,
	YearId=@yearId,
	UpdateDateTime=GETDATE(),
	UpdateUserMasterId=@entryUserMasterId,
	UpdateVersion = @entryVersion
	WHERE
	FinancialYearId=@financialYearId

	SET @returnValue = @financialYearId
	END

	RETURN @returnValue
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END