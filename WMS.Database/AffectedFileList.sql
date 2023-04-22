-------------------------------FUNCTION 
--WMSF_SplitNumeric
------------------------------- RECORD 
-- MenuScript
-------------------------------SP FOLDER NAME
--Global
--LocationMaster
--Login
--MenuMaster
--PalletMaster
--UserMaster
--UserRole
--UserRoleDetails
-----------------------------TABLE
--LocationMaster
--MasterCode
--MenuMaster
--PalletMaster
--StockReceipt
--StockReceiptDetails
--UserMaster
--UserRole
--UserRoleDetails
---------------------------------------------------------------------------------END 20/04/2023


ALTER TABLE StockReceiptDetails ADD PendingQuantity Decimal(18,3) default (0)
ALTER TABLE StockReceiptDetails ADD ForwardTransactionDetailsId Decimal(18,0) default (0)
ALTER TABLE StockReceiptDetails ADD ForwardTransactionType Varchar(100) default space(0)


