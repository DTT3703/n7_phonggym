using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;
using System.Xml.Linq;

namespace n7_phonggym
{
    internal static class GymDatabase
    {
        private static readonly Lazy<string> LegacyConnection = new Lazy<string>(ReadLegacyConnection);

        internal static string ConnectionString
        {
            get
            {
                var configured = ConfigurationManager.AppSettings["GymDatabase"];
                return string.IsNullOrWhiteSpace(configured) ? LegacyConnection.Value : configured;
            }
        }

        internal static SqlConnection CreateConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        private static string ReadLegacyConnection()
        {
            // Giữ cấu hình riêng của máy đã cài theo mẫu cũ khi cập nhật dự án.
            var path = Path.Combine(HttpRuntime.AppDomainAppPath, "Connections.local.config");
            if (!File.Exists(path)) return null;

            var root = XElement.Load(path);
            return (string)root.Elements("add")
                .FirstOrDefault(entry => (string)entry.Attribute("name") == "GymConnectionString")
                ?.Attribute("connectionString");
        }
    }
}
