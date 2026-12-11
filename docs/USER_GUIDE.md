# Panduan Penggunaan Q-Inspect (QA/QC & NDT)

1. **Buat Proyek Baru**: Masuk ke menu **Project Management -> Create Project**. Isi Project Number, Project Name, Client, Contractor, dan Lokasi. Setiap proyek terisolasi penuh.
2. **Generate Daftar Material (OCR / File)**: Buka **Material Inspection -> AI Material List (OCR)**. Ambil foto daftar material atau unggah file `.xlsx` / `.docx` / `.csv` / `.pdf`. Periksa baris yang ditandai kuning (*Needs Verification*), koreksi jika perlu, lalu klik **Confirm & Generate**.
3. **Inspeksi Material (Dual View Mode)**:
   - Gunakan **Spreadsheet View** untuk edit cepat banyak item sekaligus, filter status, copy-paste baris, dan klik sel foto untuk mengambil foto langsung.
   - Klik **Material ID** (mis. `MAT-001`) atau ubah ke **Detail Material View** untuk mengisi checklist kondisi fisik, verifikasi selisih quantity, verifikasi Heat Number, dan melengkapi 4 kategori foto wajib (**Quantity**, **Physical**, **Heat Number**, **Certificate**).
4. **Verifikasi Material Certificate (MTC)**: Masuk ke **Material Certificate -> Upload MTC**. Sistem membantu membaca data sertifikat dan menampilkan tabel perbandingan (*Material List vs Actual vs Certificate*). Satu sertifikat dapat dihubungkan ke banyak material tanpa menggandakan file.
5. **NDT Penetrant Test (PT)**: Masuk ke **NDT Inspection -> New PT Inspection**. Isi parameter PT (Penetrant/Developer/Cleaner Batch, Suhu, Dwell/Development Time), tambahkan Joint, dan dokumentasikan foto **Before** & **After** serta hasil evaluasi.
6. **Ekspor Laporan**: Masuk ke **Report Generator**, atur logo perusahaan/klien, nomor laporan, ukuran kertas, dan tanda tangan digital, lalu pilih **Preview & Export PDF**, **Export Excel (.xlsx)**, atau **Export Word (.docx)** yang dapat diedit ulang di Microsoft Office.
7. **Backup & Restore**: Masuk ke **Backup & Restore -> Export Full Backup (.zip)** secara berkala untuk menyimpan seluruh database dan foto asli ke dalam satu file ZIP.
