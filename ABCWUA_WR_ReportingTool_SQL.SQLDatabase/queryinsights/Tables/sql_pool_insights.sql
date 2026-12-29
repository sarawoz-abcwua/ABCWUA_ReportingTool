CREATE TABLE [queryinsights].[sql_pool_insights] (
    [sql_pool_name]              NVARCHAR (128) NULL,
    [timestamp]                  DATETIME2 (6)  NULL,
    [max_resource_percentage]    INT            NULL,
    [is_optimized_for_reads]     BIT            NULL,
    [current_workspace_capacity] NVARCHAR (256) NULL,
    [is_pool_under_pressure]     BIT            NULL,
    [cache_cooldown_minutes]     INT            NULL,
    [vnodes_used]                INT            NULL,
    [max_vnodes_available]       INT            NULL,
    [includes_cache_vnodes]      BIT            NULL
);


GO

