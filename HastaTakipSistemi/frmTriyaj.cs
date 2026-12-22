using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Windows.Forms;

namespace HastaTakipSistemi
{
    public partial class frmTriyaj : Form
    {
        public frmTriyaj()
        {
            InitializeComponent();
        }

        frmSqlBaglanti bgl = new frmSqlBaglanti();

        private void frmTriyaj_Load(object sender, EventArgs e)
        {
            TriyajListele();
        }

        private void btnYenile_Click(object sender, EventArgs e)
        {
            TriyajListele();
        }

        private void btnKapat_Click(object sender, EventArgs e)
        {
            Close();
        }

        private void TriyajListele()
        {
            try
            {
                using (SqlConnection con = bgl.baglan())
                using (SqlCommand triyaj = new SqlCommand("sp_AkilliTriyaj", con))
                {
                    triyaj.CommandType = CommandType.StoredProcedure;

                    SqlDataAdapter da = new SqlDataAdapter(triyaj);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    dgvTriyaj.DataSource = dt;
                    BasliklariAyarla();
                    Renklendir();
                }
            }
            catch (SqlException ex)
            {
                MessageBox.Show("Triyaj listesi yüklenemedi.\n\n" + ex.Message,
                    "Veritabanı Hatası", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void BasliklariAyarla()
        {
            if (dgvTriyaj.Columns.Count == 0)
                return;

            dgvTriyaj.Columns["HastaID"].HeaderText = "ID";
            dgvTriyaj.Columns["AdSoyad"].HeaderText = "Ad Soyad";
            dgvTriyaj.Columns["Yas"].HeaderText = "Yaş";
            dgvTriyaj.Columns["Sikayet"].HeaderText = "Şikâyet";
            dgvTriyaj.Columns["Durum"].HeaderText = "Durum";
            dgvTriyaj.Columns["Bolum"].HeaderText = "Bölüm";
            dgvTriyaj.Columns["TriyajPuani"].HeaderText = "Puan";
            dgvTriyaj.Columns["Seviye"].HeaderText = "Öncelik";
            dgvTriyaj.Columns["Gerekce"].HeaderText = "Puan Gerekçesi";

            dgvTriyaj.Columns["HastaID"].FillWeight = 38;
            dgvTriyaj.Columns["AdSoyad"].FillWeight = 125;
            dgvTriyaj.Columns["Yas"].FillWeight = 42;
            dgvTriyaj.Columns["Sikayet"].FillWeight = 135;
            dgvTriyaj.Columns["Durum"].FillWeight = 80;
            dgvTriyaj.Columns["Bolum"].FillWeight = 125;
            dgvTriyaj.Columns["TriyajPuani"].FillWeight = 55;
            dgvTriyaj.Columns["Seviye"].FillWeight = 75;
            dgvTriyaj.Columns["Gerekce"].FillWeight = 260;

            dgvTriyaj.Columns["HastaID"].DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
            dgvTriyaj.Columns["Yas"].DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
            dgvTriyaj.Columns["TriyajPuani"].DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
            dgvTriyaj.Columns["Seviye"].DefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleCenter;
        }

        private void Renklendir()
        {
            int kirmizi = 0, sari = 0, yesil = 0;

            foreach (DataGridViewRow row in dgvTriyaj.Rows)
            {
                if (row.IsNewRow)
                    continue;

                string seviye = Convert.ToString(row.Cells["Seviye"].Value);
                Color arka, yazi, seciliArka;

                if (seviye == "Kırmızı")
                {
                    arka = Color.FromArgb(254, 226, 226);
                    yazi = Color.FromArgb(153, 27, 27);
                    seciliArka = Color.FromArgb(252, 165, 165);
                    kirmizi++;
                }
                else if (seviye == "Sarı")
                {
                    arka = Color.FromArgb(254, 243, 199);
                    yazi = Color.FromArgb(146, 64, 14);
                    seciliArka = Color.FromArgb(253, 230, 138);
                    sari++;
                }
                else
                {
                    arka = Color.FromArgb(220, 252, 231);
                    yazi = Color.FromArgb(22, 101, 52);
                    seciliArka = Color.FromArgb(187, 247, 208);
                    yesil++;
                }

                row.DefaultCellStyle.BackColor = arka;
                row.DefaultCellStyle.ForeColor = yazi;
                row.DefaultCellStyle.SelectionBackColor = seciliArka;
                row.DefaultCellStyle.SelectionForeColor = yazi;
            }

            lblKirmizi.Text = "KIRMIZI\n" + kirmizi + " hasta\nAcil öncelik";
            lblSari.Text = "SARI\n" + sari + " hasta\nÖncelikli";
            lblYesil.Text = "YEŞİL\n" + yesil + " hasta\nNormal sıra";
            lblToplam.Text = "Toplam " + dgvTriyaj.Rows.Count + " hasta listeleniyor";
        }
    }
}
