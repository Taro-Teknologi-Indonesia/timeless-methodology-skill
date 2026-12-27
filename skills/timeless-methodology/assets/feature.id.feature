# language: id
Fitur: <nama use case>
  Sebagai <aktor utama>
  Saya ingin <tujuan>
  Agar <manfaat>

  Latar Belakang:
    Dengan <prasyarat yang sama untuk semua skenario, dengan data konkret>

  # --- Skenario Utama ---

  Skenario: <jalur sukses>
    Ketika <tindakan aktor>
    Maka <hasil yang dapat diverifikasi>
    Dan <status akhir>

  # --- Skenario Alternatif ---

  Garis-Besar Skenario: <logika sama, data berbeda>
    Ketika <tindakan aktor dengan "<masukan>">
    Maka <hasil "<hasil>">

    Contoh:
      | masukan | hasil |
      | a       | b     |

  # --- Skenario Pengecualian ---

  Skenario: <apa yang gagal>
    Ketika <tindakan aktor>
    Maka <akibat kegagalan>
    Tetapi <status yang tidak berubah>
