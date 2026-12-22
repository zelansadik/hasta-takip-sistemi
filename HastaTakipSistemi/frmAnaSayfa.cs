using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics.Eventing.Reader;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace HastaTakipSistemi
{
    public partial class frmAnaSayfa : Form
    {
        public frmAnaSayfa()
        {
            InitializeComponent();
        }
        frmSqlBaglanti bgl = new frmSqlBaglanti();
        private void frmAnaSayfa_Load(object sender, EventArgs e)
        {
            Listele();
            durumDoldur();
            bolumDoldur();
        }
        private void Listele()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand listele = new SqlCommand("listele", con))
            {
                listele.CommandType = CommandType.StoredProcedure;
                SqlDataAdapter da = new SqlDataAdapter(listele);
                DataTable dt = new DataTable();
                da.Fill(dt);
                dataGridView1.DataSource = dt;
            }
        }
        private void durumDoldur()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand durum = new SqlCommand("durumDoldur", con))
            {
                durum.CommandType = CommandType.StoredProcedure;
                SqlDataAdapter da = new SqlDataAdapter(durum);
                DataTable dt = new DataTable();
                da.Fill(dt);
                txtDurum.DataSource = dt;
                txtDurum.DisplayMember = "durumAd";
                txtDurum.ValueMember = "durumID";
            }
        }
        private void bolumDoldur()
        {
            using (SqlConnection con = bgl.baglan())
            using (SqlCommand bolum = new SqlCommand("bolumDoldur", con))
            {
                bolum.CommandType = CommandType.StoredProcedure;
                SqlDataAdapter da = new SqlDataAdapter(bolum);
                DataTable dt = new DataTable();
                da.Fill(dt);
                txtBolum.DataSource = dt;
                txtBolum.DisplayMember = "bolumAd";
                txtBolum.ValueMember = "bolumID";
            }
        }




        private void btnListele_Click(object sender, EventArgs e)
        {
            Listele();
        }

        private void dataGridView1_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            int secilen = dataGridView1.SelectedCells[0].RowIndex;
            txtID.Text = dataGridView1.Rows[secilen].Cells[0].Value.ToString();
            txtAD.Text = dataGridView1.Rows[secilen].Cells[1].Value.ToString();
            txtSoyad.Text = dataGridView1.Rows[secilen].Cells[2].Value.ToString();
            txtTc.Text = dataGridView1.Rows[secilen].Cells[3].Value.ToString();
            txtTelefon.Text = dataGridView1.Rows[secilen].Cells[4].Value.ToString();
            txtYas.Text = dataGridView1.Rows[secilen].Cells[5].Value.ToString();
            txtCinsiyet.Text = dataGridView1.Rows[secilen].Cells[6].Value.ToString();
            txtSikayet.Text = dataGridView1.Rows[secilen].Cells[7].Value.ToString();
            txtTarih.Text = dataGridView1.Rows[secilen].Cells[8].Value.ToString();
            txtDurum.SelectedValue = dataGridView1.Rows[secilen].Cells[9].Value.ToString();
            txtBolum.SelectedValue = dataGridView1.Rows[secilen].Cells[10].Value.ToString();
            lblEx.Text = dataGridView1.Rows[secilen].Cells[11].Value.ToString();

        }

        private void rbEvet_CheckedChanged(object sender, EventArgs e)
        {
            if (rbEvet.Checked == true)
            {
                lblEx.Text = "True";
            }
            else
            {
                lblEx.Text = "False";
            }
        }

        private void rbHayir_CheckedChanged(object sender, EventArgs e)
        {

        }

        private void lblEx_TextChanged(object sender, EventArgs e)
        {
            if (lblEx.Text == "True")
            {
                rbEvet.Checked = true;
            }
            else
            {
                rbHayir.Checked = true;
            }
            
        }

        private void btnKaydet_Click(object sender, EventArgs e)
        {
            if (txtAD.Text != "" && txtBolum.Text != "" && txtCinsiyet.Text != "" && txtDurum.Text != "" && txtSikayet.Text != "" && txtSoyad.Text != "" && txtTc.Text != "" && txtYas.Text != "") 
            {
                Kaydet();
            }
            else
            {
                MessageBox.Show("Lütfen Tüm Alanları Doldurunuz!","Kayıt Başarısız", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }

        }
        private void Kaydet()
        {
            SqlCommand kaydet = new SqlCommand("Kaydet",bgl.baglan());
            kaydet.CommandType = CommandType.StoredProcedure;
            kaydet.Parameters.AddWithValue("ad",txtAD.Text);
            kaydet.Parameters.AddWithValue("soyad",txtSoyad.Text);
            kaydet.Parameters.AddWithValue("tc",txtTc.Text);
            kaydet.Parameters.AddWithValue("tel",txtTelefon.Text);
            kaydet.Parameters.AddWithValue("yas",int.Parse(txtYas.Text.ToString()));
            kaydet.Parameters.AddWithValue("cins",txtCinsiyet.Text);
            kaydet.Parameters.AddWithValue("sikayet",txtSikayet.Text);
            kaydet.Parameters.AddWithValue("tarih",DateTime.Now);
            kaydet.Parameters.AddWithValue("durum",txtDurum.SelectedValue);
            kaydet.Parameters.AddWithValue("bolum",txtBolum.SelectedValue);
            if (lblEx.Text == "True")
            {
                kaydet.Parameters.AddWithValue("ex", 1);
            }
            else
            {
                kaydet.Parameters.AddWithValue("ex", 0);

            }
            kaydet.ExecuteNonQuery();
            MessageBox.Show("Kayıt Başarılı!","kayıt başarılı", MessageBoxButtons.OK,MessageBoxIcon.Information);
            Listele();
        }

        private void btnSil_Click(object sender, EventArgs e)
        {
            sil();
        }
        private void sil()
        {
            DialogResult dr = MessageBox.Show($"{txtID.Text} numaralı kayıt silinecek. onaylıyor musunuz?", "Onay", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (dr == DialogResult.Yes)
            {
                SqlCommand sil = new SqlCommand("sil", bgl.baglan());
                sil.CommandType = CommandType.StoredProcedure;
                sil.Parameters.AddWithValue("id", int.Parse(txtID.Text));
                sil.ExecuteNonQuery();
                MessageBox.Show("Kayıt Silme Başarılı!", "kayıt Silme başarılı", MessageBoxButtons.OK, MessageBoxIcon.Information);
                Listele();
            }
        }

        private void btnGuncelle_Click(object sender, EventArgs e)
        {
            DialogResult dr = MessageBox.Show($"{txtID.Text} numaralı kayıt Güncellenecek. Onaylıyor musunuz?", "Onay", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            if (dr == DialogResult.Yes)
            {
                guncelle();
            }
            
        }
        private void guncelle()
        {
            SqlCommand guncelle = new SqlCommand("guncelle", bgl.baglan());
            guncelle.CommandType = CommandType.StoredProcedure;
            guncelle.Parameters.AddWithValue("id", int.Parse(txtID.Text));
            guncelle.Parameters.AddWithValue("ad", txtAD.Text);
            guncelle.Parameters.AddWithValue("soyad", txtSoyad.Text);
            guncelle.Parameters.AddWithValue("tc", txtTc.Text);
            guncelle.Parameters.AddWithValue("tel", txtTelefon.Text);
            guncelle.Parameters.AddWithValue("yas", int.Parse(txtYas.Text.ToString()));
            guncelle.Parameters.AddWithValue("cins", txtCinsiyet.Text);
            guncelle.Parameters.AddWithValue("sikayet", txtSikayet.Text);
            guncelle.Parameters.AddWithValue("tarih", DateTime.Now);
            guncelle.Parameters.AddWithValue("durum", txtDurum.SelectedValue);
            guncelle.Parameters.AddWithValue("bolum", txtBolum.SelectedValue);
            if (lblEx.Text == "True")
            {
                guncelle.Parameters.AddWithValue("ex", 1);
            }
            else
            {
                guncelle.Parameters.AddWithValue("ex", 0);

            }
            guncelle.ExecuteNonQuery();
            MessageBox.Show("Güncelleme Başarılı!", "Güncelleme başarılı", MessageBoxButtons.OK, MessageBoxIcon.Information);
            Listele();
        }
        private void temizle()
        {
            txtAD.Text = "";
            txtBolum.Text = "";
            txtCinsiyet.Text = "";
            txtDurum.Text = "";
            txtID.Text = "";
            txtSikayet.Text = "";
            txtSoyad.Text = "";
            txtTarih.Text = "";
            txtTc.Text = "";
            txtCinsiyet.Text = "";
            txtTelefon.Text = "";
            txtYas.Text = "";
            rbHayir.Checked = true;
            lblEx.Text = "False";
        }

        private void btnFormuTemizle_Click(object sender, EventArgs e)
        {
            temizle();
        }

        private void btnİstatistik_Click(object sender, EventArgs e)
        {
            frmistatistik fr = new frmistatistik();
            fr.Show();
        }

        private void btnTriyaj_Click(object sender, EventArgs e)
        {
            frmTriyaj fr = new frmTriyaj();
            fr.Show();
        }
    }
}
