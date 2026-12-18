using System;
using System.Data.SqlClient;
namespace HastaTakipSistemi
{
    internal class frmSqlBaglanti
    {
        string adres = @"Data Source=localhost;Initial Catalog=db_HastaneYonetim;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;";
        public SqlConnection baglan()
        {
           SqlConnection baglanti = new SqlConnection( adres );
            baglanti.Open();
            return baglanti;
        }

    }
}
