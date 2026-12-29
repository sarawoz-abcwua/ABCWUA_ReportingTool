CREATE TABLE [dbo].[KnowledgeBase] (
    [AutoID]           INT            IDENTITY (1, 1) NOT NULL,
    [Title]            VARCHAR (255)  NOT NULL,
    [Contents]         VARCHAR (MAX)  NULL,
    [CreatedDate]      DATETIME2 (0)  NOT NULL,
    [CreatedUsername]  VARCHAR (255)  NOT NULL,
    [ModifiedDate]     DATETIME2 (0)  NULL,
    [ModifiedUsername] VARCHAR (255)  NULL,
    [Category]         VARCHAR (100)  NULL,
    [Subcategory]      VARCHAR (100)  NULL,
    [URL]              VARCHAR (MAX)  NULL,
    [Tags]             VARCHAR (8000) NULL,
    PRIMARY KEY CLUSTERED ([AutoID] ASC)
);


GO

