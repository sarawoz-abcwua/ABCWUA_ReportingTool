CREATE TABLE [queryinsights].[frequently_run_queries] (
    [database_name]                  NVARCHAR (200)   NULL,
    [number_of_runs]                 INT              NULL,
    [number_of_accelerated_runs]     INT              NULL,
    [min_run_total_elapsed_time_ms]  BIGINT           NULL,
    [max_run_total_elapsed_time_ms]  BIGINT           NULL,
    [avg_total_elapsed_time_ms]      BIGINT           NULL,
    [number_of_successful_runs]      INT              NULL,
    [number_of_failed_runs]          INT              NULL,
    [number_of_canceled_runs]        INT              NULL,
    [last_run_total_elapsed_time_ms] BIGINT           NULL,
    [last_run_start_time]            DATETIME2 (6)    NULL,
    [last_dist_statement_id]         UNIQUEIDENTIFIER NULL,
    [query_hash]                     NVARCHAR (200)   NULL,
    [last_run_command]               NVARCHAR (MAX)   NULL
);


GO

