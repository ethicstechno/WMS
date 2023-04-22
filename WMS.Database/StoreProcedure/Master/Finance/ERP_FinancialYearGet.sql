USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='ERP_FinancialYearGet')
BEGIN
	
	DROP PROCEDURE ERP_FinancialYearGet

END
GO
/*******************************************************************
* PROCEDURE	: ERP_FinancialYearGet 
* PURPOSE	: For get the financial year records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE ERP_FinancialYearGet

WITH ENCRYPTION
AS 
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		SELECT FinancialYearId,YearId, 
		CONVERT(varchar(10), StartDate,121) as StartDate,
		CONVERT(varchar(10), EndDate,121) as EndDate
		FROM FinancialYear 
	    WHERE DeActivated = 0	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END