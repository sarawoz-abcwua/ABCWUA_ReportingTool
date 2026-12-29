CREATE TABLE [ABCWUA_WR_RT].[Settings] (
    [ID]                              INT            NULL,
    [Password]                        VARCHAR (50)   NULL,
    [CurrentDate]                     DATE           NULL,
    [LogDate]                         DATE           NULL,
    [Month]                           SMALLINT       NULL,
    [Quarter]                         SMALLINT       NULL,
    [Year]                            INT            NULL,
    [UploadedBy]                      VARCHAR (200)  NULL,
    [ServerName]                      VARCHAR (500)  NULL,
    [DatabaseName]                    VARCHAR (500)  NULL,
    [DataflowGroupID]                 VARCHAR (500)  NULL,
    [Email_Admin]                     VARCHAR (1000) NULL,
    [Email_User]                      VARCHAR (1000) NULL,
    [URL_Prefix]                      VARCHAR (8000) NULL,
    [Email_SendFrom]                  VARCHAR (100)  NULL,
    [Path_MAS_UserSOP]                VARCHAR (500)  NULL,
    [URL_Prefix_LibraryName]          VARCHAR (100)  NULL,
    [DataflowID_DataSourceFileExists] VARCHAR (50)   NULL,
    [DataflowID_MASTotalUsage]        VARCHAR (50)   NULL,
    [ReportID]                        VARCHAR (50)   NULL,
    [URL_Prefix_LibraryName_Friendly] VARCHAR (50)   NULL
);


GO