CREATE TABLE [dbo].[KnowledgeBase_Subcategory] (
    [AutoID]      INT           IDENTITY (1, 1) NOT NULL,
    [CategoryID]  INT           NULL,
    [Subcategory] NVARCHAR (50) NULL,
    PRIMARY KEY CLUSTERED ([AutoID] ASC)
);


GO

