using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using WMS.Model.Common;

namespace WMS.Repository
{
    /// <summary>
    /// Async Dapper database context for high-performance stored procedure execution and pagination.
    /// </summary>
    public interface IDapperContext
    {
        IDbConnection CreateConnection(string? connectionString = null);
        Task<IReadOnlyList<T>> QueryAsync<T>(string storedProcedure, object? parameters = null, string? connectionString = null, CancellationToken cancellationToken = default);
        Task<T?> QueryFirstOrDefaultAsync<T>(string storedProcedure, object? parameters = null, string? connectionString = null, CancellationToken cancellationToken = default);
        Task<int> ExecuteAsync(string storedProcedure, object? parameters = null, string? connectionString = null, CancellationToken cancellationToken = default);
        Task<PagedResult<T>> QueryPagedAsync<T>(string storedProcedure, PagedRequest request, object? extraParameters = null, string? connectionString = null, CancellationToken cancellationToken = default);
    }

    public class DapperContext : IDapperContext
    {
        private readonly string _defaultConnectionString;

        public DapperContext(IConfiguration configuration)
        {
            _defaultConnectionString = configuration.GetConnectionString("WMSConnectionString")
                ?? throw new InvalidOperationException("Connection string 'WMSConnectionString' is not configured.");
        }

        public IDbConnection CreateConnection(string? connectionString = null)
        {
            return new SqlConnection(string.IsNullOrWhiteSpace(connectionString) ? _defaultConnectionString : connectionString);
        }

        public async Task<IReadOnlyList<T>> QueryAsync<T>(string storedProcedure, object? parameters = null, string? connectionString = null, CancellationToken cancellationToken = default)
        {
            using var conn = (SqlConnection)CreateConnection(connectionString);
            await conn.OpenAsync(cancellationToken);
            var command = new CommandDefinition(storedProcedure, parameters, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            var result = await conn.QueryAsync<T>(command);
            return result.AsList();
        }

        public async Task<T?> QueryFirstOrDefaultAsync<T>(string storedProcedure, object? parameters = null, string? connectionString = null, CancellationToken cancellationToken = default)
        {
            using var conn = (SqlConnection)CreateConnection(connectionString);
            await conn.OpenAsync(cancellationToken);
            var command = new CommandDefinition(storedProcedure, parameters, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            return await conn.QueryFirstOrDefaultAsync<T>(command);
        }

        public async Task<int> ExecuteAsync(string storedProcedure, object? parameters = null, string? connectionString = null, CancellationToken cancellationToken = default)
        {
            using var conn = (SqlConnection)CreateConnection(connectionString);
            await conn.OpenAsync(cancellationToken);
            var command = new CommandDefinition(storedProcedure, parameters, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            return await conn.ExecuteAsync(command);
        }

        public async Task<PagedResult<T>> QueryPagedAsync<T>(string storedProcedure, PagedRequest request, object? extraParameters = null, string? connectionString = null, CancellationToken cancellationToken = default)
        {
            var dynParams = new DynamicParameters(extraParameters);
            dynParams.Add("@PageNumber", request.PageNumber, DbType.Int32);
            dynParams.Add("@PageSize", request.PageSize, DbType.Int32);
            dynParams.Add("@SearchText", request.SearchText, DbType.String);
            dynParams.Add("@SortColumn", request.SortColumn, DbType.String);
            dynParams.Add("@SortDirection", request.SortDirection, DbType.String);
            dynParams.Add("@TotalRecords", dbType: DbType.Int32, direction: ParameterDirection.Output);

            using var conn = (SqlConnection)CreateConnection(connectionString);
            await conn.OpenAsync(cancellationToken);
            var command = new CommandDefinition(storedProcedure, dynParams, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            List<T> rows;
            Dictionary<string, decimal>? totals = null;

            using (var multi = await conn.QueryMultipleAsync(command))
            {
                rows = (await multi.ReadAsync<T>()).AsList();

                if (!multi.IsConsumed)
                {
                    var totRow = await multi.ReadFirstOrDefaultAsync();
                    if (totRow is IDictionary<string, object> dict)
                    {
                        totals = new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase);
                        foreach (var kv in dict)
                        {
                            if (kv.Value != null && kv.Value is not DBNull)
                            {
                                totals[kv.Key] = Convert.ToDecimal(kv.Value);
                            }
                        }
                    }
                }
            }

            int totalRecords = dynParams.Get<int?>("@TotalRecords") ?? rows.Count;

            return new PagedResult<T>
            {
                Draw = request.Draw,
                PageNumber = request.PageNumber,
                PageSize = request.PageSize,
                RecordsTotal = totalRecords,
                RecordsFiltered = totalRecords,
                Data = rows,
                Totals = totals
            };
        }
    }
}
