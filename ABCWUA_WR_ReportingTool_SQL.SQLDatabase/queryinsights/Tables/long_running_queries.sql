CREATE TABLE [queryinsights].[long_running_queries] (
    [database_name]                  NVARCHAR (200)   NULL,
    [median_total_elapsed_time_ms]   FLOAT (53)       NULL,
    [last_run_total_elapsed_time_ms] BIGINT           NULL,
    [last_run_start_time]            DATETIME2 (6)    NULL,
    [last_dist_statement_id]         UNIQUEIDENTIFIER NULL,
    [last_run_session_id]            INT              NULL,
    [number_of_runs]                 INT              NULL,
    [number_of_accelerated_runs]     INT              NULL,
    [query_hash]                     NVARCHAR (200)   NULL,
    [last_run_command]               NVARCHAR (MAX)   NULL
);


GO

