CREATE TABLE [queryinsights].[external_api_call_stats] (
    [distributed_statement_id]      UNIQUEIDENTIFIER NULL,
    [database_name]                 NVARCHAR (200)   NULL,
    [function_name]                 NVARCHAR (258)   NULL,
    [function_type]                 NVARCHAR (32)    NULL,
    [execution_mode]                NVARCHAR (16)    NULL,
    [call_count]                    INT              NULL,
    [batch_call_count]              INT              NULL,
    [row_call_count]                INT              NULL,
    [call_retry_count]              INT              NULL,
    [external_service_wait_time_ms] BIGINT           NULL,
    [data_sent_bytes]               BIGINT           NULL,
    [data_received_bytes]           BIGINT           NULL,
    [rows_total]                    INT              NULL,
    [rows_succeeded]                INT              NULL,
    [rows_failed]                   INT              NULL,
    [rows_throttled]                INT              NULL,
    [rows_content_filtered]         INT              NULL,
    [rows_text_too_long]            INT              NULL,
    [rows_service_error]            INT              NULL
);


GO

