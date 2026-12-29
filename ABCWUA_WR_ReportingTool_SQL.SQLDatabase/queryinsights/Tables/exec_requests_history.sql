CREATE TABLE [queryinsights].[exec_requests_history] (
    [distributed_statement_id]       UNIQUEIDENTIFIER NULL,
    [database_name]                  NVARCHAR (200)   NULL,
    [submit_time]                    DATETIME2 (6)    NULL,
    [start_time]                     DATETIME2 (6)    NULL,
    [end_time]                       DATETIME2 (6)    NULL,
    [is_distributed]                 INT              NULL,
    [is_accelerated]                 INT              NULL,
    [statement_type]                 NVARCHAR (128)   NULL,
    [total_elapsed_time_ms]          BIGINT           NULL,
    [login_name]                     NVARCHAR (200)   NULL,
    [row_count]                      BIGINT           NULL,
    [status]                         NVARCHAR (200)   NULL,
    [session_id]                     INT              NULL,
    [connection_id]                  UNIQUEIDENTIFIER NULL,
    [program_name]                   NVARCHAR (128)   NULL,
    [batch_id]                       UNIQUEIDENTIFIER NULL,
    [root_batch_id]                  UNIQUEIDENTIFIER NULL,
    [query_hash]                     NVARCHAR (200)   NULL,
    [label]                          NVARCHAR (MAX)   NULL,
    [result_cache_hit]               INT              NULL,
    [sql_pool_name]                  NVARCHAR (128)   NULL,
    [error_code]                     INT              NULL,
    [error_severity]                 INT              NULL,
    [error_state]                    INT              NULL,
    [allocated_cpu_time_ms]          BIGINT           NULL,
    [data_scanned_remote_storage_mb] DECIMAL (18, 3)  NULL,
    [data_scanned_memory_mb]         DECIMAL (18, 3)  NULL,
    [data_scanned_disk_mb]           DECIMAL (18, 3)  NULL,
    [is_using_external_api]          BIT              NULL,
    [command]                        NVARCHAR (MAX)   NULL
);


GO

