------------------------------------Pallet Master REPORT

INSERT INTO Report(ReportSPName,ReportName,DeActivated,SerialNo)
VALUES('RptSP_PalletMaster','Pallet Master',0,1)

INSERT INTO ReportParameterDetails(ReportId,SPName,ControlName,Criteria,DatabasefieldName,LableName,CompareCriteria,ParameterOrder,ParameterType)
VALUES(CONVERT(decimal(18,0),(select ReportId from Report where ReportName = 'Pallet Master')),'RptSp_PalletMasterGet','Pallet','','PalletMasterId','Pallet','=',1,'string')

------------------------------------Pallet Master REPORT END