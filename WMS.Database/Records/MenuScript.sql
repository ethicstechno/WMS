INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/',1,'Root','','',null,'','','','',1,0)
-------------- Master ----------------
INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/1/',2,'Master','Master','',1,'','','fa fa-user-secret','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/1/1/',3,'User Master','User Master','',2,'User','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/1/2/',4,'User Role Master','User Role Master','',2,'UserRole','','','',1,0)


INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/1/3/',5,'Pallet Master','Pallet Master','',2,'Pallet','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/1/4/',6,'Location Master','Location Master','',2,'Location','','','',1,0)


INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/1/5/',13,'QR Code Generate','QR Code Generate','',2,'QRCode','fa fa-solid fa-qrcode','','',1,0)
-------------- Transaction ----------------
INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/',7,'Transaction','Transaction','',1,'','','fa fa-user-secret','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/1/',8,'Stock Receipt','Stock Receipt','',7,'StockReceipt','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/2/',9,'Location Transfer','Location Transfer','',7,'LocationTransfer','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/3/',10,'Pallet Transfer','Pallet Transfer','',7,'PalletTransfer','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/4/',11,'Item Convert','Item Convert','',7,'ItemConvert','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/5/',12,'Material Loading','Material Loading','',7,'MaterialLoading','','','',1,0)

----------------------------------------------------------------- Report ---------------------------------------------------------------------------
INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/3/',14,'Report','Report','',1,'','','fa fa-user-secret','',1,0)

-------------------------------------------------------------- 13/09/2023 ---------------------------------------------------------------------------

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/6/',15,'Production Receipt At Job Worker','Production Receipt At Job Worker','',7,'ProdRecAtJobWorker','','','',1,0)

INSERT INTO MenuMaster(MenuHierarchy,FormId,MenuText,MenuDescription,NavigationUrl,ParentId,Controller,Action,Class,ImageSrc,DisplayRank,DeActivated) 
VALUES('/1/2/7/',16,'Item Covert Prod Rec At Job Worker','Item Covert Prod Rec At Job Worker','',7,'ItemConvertProdRecAtJobWorker','','','',1,0)