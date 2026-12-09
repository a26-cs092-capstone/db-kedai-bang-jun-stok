# Database - Kedai Bang Jun

Database stok bahan baku (PostgreSQL di Supabase) untuk capstone Asah A26-CS092.

> **Data sintetis.** 69 bahan dan 4.800 transaksi (90 hari, 7 September - 5 Desember 2026) dari tim Data Science. Bukan data asli kedai.

## Isi repo
| File | Fungsi |
|---|---|
| `01_tabel.sql` | Membuat tabel |
| `master_bahan_baku_kedai_bang_jun_final.csv` | Data bahan |
| `transaksi_stok_kedai_bang_jun_90_hari_final.csv` | Data transaksi |
| `02_setelah_impor.sql` | Nomor otomatis, view stok, pengaman transaksi |
| `.env.example` | Contoh koneksi (tanpa rahasia) |

## ERD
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

## Cara membuat database (database kosong)
1. Jalankan `01_tabel.sql` di SQL Editor Supabase.
2. Impor CSV bahan ke `bahan_baku` lewat Table Editor.
3. Impor CSV transaksi ke `transaksi_stok`.
4. Jalankan `02_setelah_impor.sql`.

## Aturan untuk backend dan frontend
- Stok = total MASUK - total KELUAR, ambil dari view `v_stok_bahan`.
- `transaction_type`: `MASUK`, `KELUAR`.
- `reason`: `STOK_AWAL`, `PEMBELIAN` (masuk), `TERPAKAI`, `RUSAK` (keluar). Pasangan jenis dan alasan dijaga oleh aplikasi.
- Satuan transaksi harus sama dengan `stock_unit` bahan.
- Stok keluar yang melebihi stok ditolak.
- ID baru otomatis mulai `B070` dan `TX004801`.
- Koneksi: simpan `DATABASE_URL` di `.env`. Jangan di-commit.

## Belum ada
- Nilai `stok_minimum` dan status stok.
- View riwayat (stok sebelum dan sesudah transaksi).
