using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace HastaTakipSistemi
{
    public partial class frmistatistik : Form
    {
        public frmistatistik()
        {
            InitializeComponent();
        }
        frmSqlBaglanti bgl = new frmSqlBaglanti();

        private void frmistatistik_Load(object sender, EventArgs e)
        {
            toplamHasta();
            yasOrtalama();
            erkekHastaSayisi();
            kadinHastaSayisi();
            exHastaSayisi();
        }
        private void toplamHasta()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand toplam = new SqlCommand("sp_ToplamHastaSayisi", con))
            {
                toplam.CommandType = CommandType.StoredProcedure;
                label3.Text = toplam.ExecuteScalar().ToString();
            }
        }
        private void yasOrtalama()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand ortalama = new SqlCommand("sp_YasOrtalamasi", con))
            {
                ortalama.CommandType = CommandType.StoredProcedure;
                double yas = Convert.ToDouble(ortalama.ExecuteScalar());
                label5.Text = Math.Round(yas, 1).ToString("0.#");
            }
        }
        private void erkekHastaSayisi()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand erkek = new SqlCommand("sp_ErkekHastaSayisi", con))
            {
                erkek.CommandType = CommandType.StoredProcedure;
                label7.Text = erkek.ExecuteScalar().ToString();
            }
        }
        private void kadinHastaSayisi()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand kadin = new SqlCommand("sp_KadinHastaSayisi", con))
            {
                kadin.CommandType = CommandType.StoredProcedure;
                label9.Text = kadin.ExecuteScalar().ToString();
            }
        }
        private void exHastaSayisi()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand ex = new SqlCommand("sp_ExHastaSayisi", con))
            {
                ex.CommandType = CommandType.StoredProcedure;
                label11.Text = ex.ExecuteScalar().ToString();
            }
        }
    }
}