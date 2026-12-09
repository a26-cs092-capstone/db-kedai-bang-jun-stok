<div align="center">

# 🍽️ Kedai Bang Jun
### Database Stok Bahan Baku

*Digitalisasi pengelolaan stok bahan baku untuk UMKM kuliner di Samarinda*

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Capstone](https://img.shields.io/badge/Capstone-Asah%20A26--CS092-FF6B35?style=for-the-badge)
![Data](https://img.shields.io/badge/Data-Simulasi-F4B400?style=for-the-badge)

</div>

---

> ⚠️ **Semua data di repo ini adalah data simulasi (sintetis) dari tim Data Science, bukan data asli Kedai Bang Jun.** Jangan dipakai untuk menyimpulkan kondisi kedai.

## ✨ Sekilas

| 🥬 Bahan baku | 🔄 Transaksi | 📅 Periode | 🧮 Tabel utama |
|:---:|:---:|:---:|:---:|
| **69** | **4.800** | **90 hari** | **2** |
| 11 kategori | 649 masuk, 4.151 keluar | 7 Sep - 5 Des 2026 | + 1 view stok |

## 📁 Isi Repo

| File | Fungsi |
|---|---|
| 🧱 `01_tabel.sql` | Membuat tabel `bahan_baku` dan `transaksi_stok` |
| 🥗 `master_bahan_baku_kedai_bang_jun_final.csv` | Data 69 bahan (dari tim DS) |
| 🧾 `transaksi_stok_kedai_bang_jun_90_hari_final.csv` | Data 4.800 transaksi (dari tim DS) |
| ⚙️ `02_setelah_impor.sql` | Nomor otomatis, view stok, dan pengaman transaksi |
| 🔐 `.env.example` | Contoh koneksi database (tanpa rahasia) |

## 🗺️ ERD

```mermaid
erDiagram
    BAHAN_BAKU ||--o{ TRANSAKSI_STOK : memiliki
    BAHAN_BAKU {
        text ingredient_id PK
        text ingredient_name UK
        text category
        text stock_unit
        text source_status
        text notes
        numeric stok_minimum
        boolean is_aktif
    }
    TRANSAKSI_STOK {
        text transaction_id PK
        date transaction_date
        text ingredient_id FK
        text transaction_type
        numeric quantity
        text unit
        text reason
        text data_source
        boolean is_synthetic
        text assumption_id
    }
```

Satu bahan baku punya banyak transaksi. Bahan baru boleh belum punya transaksi.

## 📏 Aturan Stok

```
stok saat ini = total MASUK − total KELUAR
```

- 📥 **MASUK**: alasan `STOK_AWAL` atau `PEMBELIAN`
- 📤 **KELUAR**: alasan `TERPAKAI` atau `RUSAK`
- 🚫 Stok keluar yang melebihi stok yang ada **ditolak** database
- 📐 Satuan transaksi harus sama dengan `stock_unit` bahan
- 🔢 Jumlah harus lebih dari 0, maksimal 3 angka desimal
- 🧮 Stok tidak disimpan sebagai kolom. Selalu dihitung dari transaksi lewat view `v_stok_bahan`, sehingga tidak bisa berbeda dari riwayatnya
- 🆔 Bahan baru mendapat ID `B070`, `B071`, dst. Transaksi baru mendapat `TX004801`, dst.

## 🚀 Cara Membuat Database

Siapkan database PostgreSQL kosong (misalnya proyek baru di Supabase), lalu ikuti urutan ini:

1. **Buat tabel.** Buka *SQL Editor*, tempel isi `01_tabel.sql`, klik *Run*.
2. **Impor bahan.** Di *Table Editor*, buka `bahan_baku`, klik *Insert*, *Import data from CSV*, lalu pilih file CSV bahan.
3. **Impor transaksi.** Lakukan hal yang sama untuk `transaksi_stok` dengan file CSV transaksi.
4. **Pasang pengaman.** Tempel isi `02_setelah_impor.sql` di *SQL Editor*, lalu *Run*.

> 💡 Urutan ini penting. Nomor otomatis dan pengaman baru dipasang **setelah** impor supaya impor CSV tidak bentrok.

**Cek hasilnya:**

```sql
select count(*) from bahan_baku;        -- 69
select count(*) from transaksi_stok;    -- 4800
select * from v_stok_bahan order by ingredient_id limit 5;
```

Stok yang benar untuk B001 sampai B005: `2,515`, `0,747`, `1,029`, `24`, dan `45`.

## 🔌 Menyambungkan dari Aplikasi

Backend membaca `DATABASE_URL` dari file `.env`. Salin `.env.example` menjadi `.env`, lalu isi dengan connection string dari tombol **Connect** di dashboard Supabase.

> 🔒 **Jangan pernah meng-commit file `.env`.** Jika password sempat terunggah, segera ganti password database di Supabase.

## 🤝 Catatan untuk Frontend dan Backend

- Ambil stok dan status dari view `v_stok_bahan`.
- Pilihan alasan **Stok Masuk**: `STOK_AWAL`, `PEMBELIAN`. Form di Figma tidak punya field alasan, jadi isi otomatis dengan `PEMBELIAN`.
- Pilihan alasan **Stok Keluar**: `TERPAKAI`, `RUSAK`.
- Kolom `transaction_date` otomatis terisi tanggal hari ini (WITA) jika tidak dikirim.

<details>
<summary>📌 <b>Masih asumsi atau menunggu keputusan</b></summary>

<br>

- `stok_minimum` masih kosong untuk semua bahan, jadi status stok (Normal, Menipis, Kritis) belum bisa dihitung.
- Belum ada view riwayat transaksi dengan stok sebelum dan sesudah.
- Satuan dan takaran adalah asumsi simulasi, belum dikonfirmasi ke pemilik kedai.
- Belum ada alasan untuk penyesuaian stok manual.
- Keamanan akses (RLS) sudah aktif tanpa kebijakan akses. Backend memakai koneksi langsung, sehingga tidak terpengaruh.

</details>

---

<div align="center">

Dibuat untuk **Capstone Asah A26-CS092** 🎓

</div>
