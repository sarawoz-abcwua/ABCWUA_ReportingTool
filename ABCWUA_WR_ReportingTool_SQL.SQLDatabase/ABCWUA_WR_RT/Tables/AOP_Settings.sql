CREATE TABLE [ABCWUA_WR_RT].[AOP_Settings] (
    [ID]                              INT            NULL,
    [URL_BillingDataFolder]           NVARCHAR (MAX) NULL,
    [DataflowID_BillingData]          NVARCHAR (MAX) NULL,
    [DataflowID_GoldSim_Inputs]       NVARCHAR (MAX) NULL,
    [URL_GoldSimInputFileFolder]      NVARCHAR (MAX) NULL,
    [URL_GoldSimOutputFileFolder]     NVARCHAR (MAX) NULL,
    [DataflowID_GoldSim_Outputs]      NVARCHAR (MAX) NULL,
    [URL_GoldSimOutputsCheck]         NVARCHAR (MAX) NULL,
    [URL_FederalForecastFolder]       NVARCHAR (MAX) NULL,
    [DataflowID_FederalForecast]      NVARCHAR (150) NULL,
    [DataflowID_Calculate]            NVARCHAR (150) NULL,
    [URL_Templates]                   NVARCHAR (MAX) NULL,
    [URL_Deliverables]                NVARCHAR (MAX) NULL,
    [PageID_Figure1]                  NVARCHAR (50)  NULL,
    [PageID_Figure2]                  NVARCHAR (50)  NULL,
    [PageID_Support1]                 NVARCHAR (50)  NULL,
    [PageID_Support2]                 NVARCHAR (50)  NULL,
    [PageID_Support3]                 NVARCHAR (50)  NULL,
    [DataflowID_FinalAccountingModel] NVARCHAR (MAX) NULL,
    [URL_FinalAccountingModelFolder]  NVARCHAR (MAX) NULL
);


GO

