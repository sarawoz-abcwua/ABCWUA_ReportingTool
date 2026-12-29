CREATE TABLE [queryinsights].[active_long_running_queries] (
    [distributed_statement_id] UNIQUEIDENTIFIER NULL,
    [database_name]            NVARCHAR (200)   NULL,
    [status]                   NVARCHAR (7)     NULL,
    [start_time]               DATETIME2 (6)    NULL,
    [statement_type]           NVARCHAR (128)   NULL,
    [total_elapsed_time_ms]    BIGINT           NULL,
    [command]                  NVARCHAR (MAX)   NULL,
    [login_name]               NVARCHAR (200)   NULL,
    [session_id]               INT              NULL,
    [program_name]             NVARCHAR (128)   NULL,
    [label]                    NVARCHAR (MAX)   NULL,
    [query_hash]               NVARCHAR (200)   NULL
);


GO

