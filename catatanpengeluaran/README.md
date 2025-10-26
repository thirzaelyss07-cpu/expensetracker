# catatanpengeluaran 

Deskripsi Aplikasi Expense Tracker (Pencatat Pengeluaran Pribadi)

Aplikasi Expense Tracker ini dapat membantu pengguna mencatat, memantau, dan mengelola pengeluaran pribadi secara efisien dan praktis.
Aplikasi ini menggunakan penyimpanan lokal (Hive Database) sehingga:
- Dapat digunakan tanpa koneksi internet.
- Data pengguna tersimpan aman di perangkat.
- Performa aplikasi cepat dan ringan.

Fitur Utama Aplikasi
1. Menambahkan Data Pengeluaran
    Pengguna dapat menambahkan pengeluaran baru melalui form input yang meliputi:
    - Judul / Deskripsi singkat pengeluaran. 
    - Kategori pengeluaran, seperti makanan, transportasi, hiburan, dan lain-lain. 
    - Nominal (jumlah uang) yang dikeluarkan. 
    - Tanggal transaksi (otomatis diisi atau dapat disesuaikan). 
    - Gambar bukti transaksi (opsional), seperti foto struk atau nota. 
    Data tersimpan secara lokal menggunakan Hive box (expensesBox), tanpa memerlukan koneksi internet.

2. Menampilkan Daftar Pengeluaran 
    Semua data pengeluaran yang telah dimasukkan ditampilkan dalam bentuk list.
    Setiap item pengeluaran menampilkan:
    - Kategori transaksi. 
    - Tanggal transaksi. 
    - Deskripsi atau judul. 
    - Nominal dalam format Rupiah (Rp).
    Daftar ini diperbarui secara otomatis (real-time) menggunakan ValueListenableBuilder, sehingga setiap perubahan (penambahan, pengeditan, atau penghapusan data) langsung terlihat tanpa perlu memuat ulang halaman.

3. Fitur Pencarian (Search)
    Tersedia kolom pencarian di bagian atas halaman daftar pengeluaran.
    Pengguna dapat mencari transaksi berdasarkan:
    - Kategori, 
    - Judul/Deskripsi, 
    - atau Nominal.
    Fitur ini memudahkan pengguna menemukan data tertentu dengan cepat.

4. Menampilkan Detail Transaksi
    Setiap item dalam daftar dapat ditekan untuk membuka halaman detail transaksi.
    Di halaman ini pengguna dapat melihat:
    - Tanggal transaksi. 
    - Kategori pengeluaran. 
    - Deskripsi atau catatan tambahan. 
    - Nominal pengeluaran dalam format Rupiah. 
    - Gambar bukti transaksi, jika tersedia. 
   Jika gambar ada, pengguna dapat mengetuknya untuk melihat versi penuh.

5. Menampilkan Gambar Bukti (Full Image View)
    Halaman FullImagePage memungkinkan pengguna memperbesar gambar bukti transaksi.
    Fitur ini mendukung:
    - Zoom in / out, 
    - Geser (pan) untuk melihat bagian gambar tertentu.

6. Menghapus Pengeluaran 
    Setiap data pengeluaran dapat dihapus secara permanen dari Hive. Jika pengguna menekan “Delete”, maka:
    - Data akan dihapus dari Hive. 
    - Muncul SnackBar notifikasi

Alur Penggunaan Aplikasi

1. Buka Aplikasi
   Aplikasi otomatis menginisialisasi Hive dan membuka box expensesBox. 
2. Tambah Pengeluaran Baru 
   Tekan tombol +, isi data pengeluaran, lalu tekan simpan. Data baru langsung muncul di daftar pengeluaran.
3. Cari atau Lihat Riwayat 
   Gunakan kolom pencarian atau gulir daftar untuk menemukan transaksi tertentu.
4. Edit Pengeluaran
   Tekan ikon pensil pada transaksi yang ingin diperbarui.
   Data lama akan dimuat ke form, lalu pengguna dapat mengubah kategori, nominal, tanggal, atau catatan.
   Setelah disimpan, perubahan langsung menggantikan data sebelumnya di Hive.
5. Lihat Detail Transaksi
   Tekan salah satu item daftar untuk membuka halaman detail transaksi.
6. Perbesar Bukti Gambar (opsional)
   Jika ada gambar, tekan untuk melihatnya dalam tampilan penuh.
7. Hapus Pengeluaran (jika diperlukan)
   Tekan ikon tempat sampah → konfirmasi → data akan dihapus secara permanen.
