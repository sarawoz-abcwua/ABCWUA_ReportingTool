CREATE TABLE [ABCWUA_WR_RT].[AOP_Settings] (
    [ID]                              INT            NULL,
    [URL_BillingDataFolder]           VARCHAR (8000) NULL,
    [DataflowID_BillingData]          VARCHAR (8000) NULL,
    [DataflowID_GoldSim_Inputs]       VARCHAR (8000) NULL,
    [URL_GoldSimInputFileFolder]      VARCHAR (8000) NULL,
    [URL_GoldSimOutputFileFolder]     VARCHAR (8000) NULL,
    [DataflowID_GoldSim_Outputs]      VARCHAR (8000) NULL,
    [URL_GoldSimOutputsCheck]         VARCHAR (8000) NULL,
    [URL_FederalForecastFolder]       VARCHAR (8000) NULL,
    [DataflowID_FederalForecast]      VARCHAR (150)  NULL,
    [DataflowID_Calculate]            VARCHAR (150)  NULL,
    [URL_Templates]                   VARCHAR (8000) NULL,
    [URL_Deliverables]                VARCHAR (8000) NULL,
    [PageID_Figure1]                  VARCHAR (50)   NULL,
    [PageID_Figure2]                  VARCHAR (50)   NULL,
    [PageID_Support1]                 VARCHAR (50)   NULL,
    [PageID_Support2]                 VARCHAR (50)   NULL,
    [PageID_Support3]                 VARCHAR (50)   NULL,
    [DataflowID_FinalAccountingModel] VARCHAR (8000) NULL,
    [URL_FinalAccountingModelFolder]  VARCHAR (8000) NULL
);


GO