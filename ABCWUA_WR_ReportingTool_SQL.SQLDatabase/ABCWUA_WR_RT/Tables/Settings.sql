CREATE TABLE [ABCWUA_WR_RT].[Settings] (
    [ID]                              INT             NULL,
    [Password]                        NVARCHAR (50)   NULL,
    [CurrentDate]                     DATE            NULL,
    [LogDate]                         DATE            NULL,
    [Month]                           SMALLINT        NULL,
    [Quarter]                         SMALLINT        NULL,
    [Year]                            INT             NULL,
    [UploadedBy]                      NVARCHAR (200)  NULL,
    [ServerName]                      NVARCHAR (500)  NULL,
    [DatabaseName]                    NVARCHAR (500)  NULL,
    [DataflowGroupID]                 NVARCHAR (500)  NULL,
    [Email_Admin]                     NVARCHAR (1000) NULL,
    [Email_User]                      NVARCHAR (1000) NULL,
    [URL_Prefix]                      NVARCHAR (MAX)  NULL,
    [Email_SendFrom]                  NVARCHAR (100)  NULL,
    [Path_MAS_UserSOP]                NVARCHAR (500)  NULL,
    [URL_Prefix_LibraryName]          NVARCHAR (100)  NULL,
    [DataflowID_DataSourceFileExists] NVARCHAR (50)   NULL,
    [DataflowID_MASTotalUsage]        NVARCHAR (50)   NULL,
    [ReportID]                        NVARCHAR (50)   NULL,
    [URL_Prefix_LibraryName_Friendly] NVARCHAR (50)   NULL
);


GO

