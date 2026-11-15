import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = {
  title: "Ketentuan Layanan — BUMILOGI",
  description: "Aturan memakai situs BUMILOGI dan aplikasi BUMILOGI Guru.",
};

// Linked from the site footer next to /privasi.
export default function TermsPage() {
  return (
    <article className="container legal">
      <h1>Ketentuan Layanan</h1>
      <p className="lead">
        Ketentuan ini berlaku untuk situs BUMILOGI dan aplikasi BUMILOGI Guru. BUMILOGI adalah proyek riset kampus di Universitas Sebelas
        Maret, Surakarta, bukan layanan komersial. Dengan membuat akun atau memakai aplikasi, Anda menyetujui ketentuan ini.
      </p>
      <p>Berlaku sejak 9 Desember 2026.</p>

      <h2>Layanan</h2>
      <ul>
        <li>Situs dan aplikasi BUMILOGI Guru gratis dipakai.</li>
        <li>
          Aplikasi membantu guru mencatat jawaban anak saat bermain papan koding BUMILOGI, memeriksa jawaban tersebut, dan melihat kemajuan
          kelas.
        </li>
        <li>
          Karena ini proyek riset, fitur bisa berubah, dan layanan bisa berhenti setelah riset selesai. Kami akan memberi tahu guru lebih dulu
          lewat email agar data kelas sempat diekspor.
        </li>
      </ul>

      <h2>Akun guru</h2>
      <ul>
        <li>Akun dipakai oleh satu orang. Jaga kerahasiaan kata sandi Anda.</li>
        <li>Isi nama dan email yang benar, agar tautan atur ulang kata sandi sampai kepada Anda.</li>
        <li>Kami dapat menutup akun yang palsu atau disalahgunakan.</li>
      </ul>

      <h2>Kewajiban guru terhadap data anak</h2>
      <ul>
        <li>Minta persetujuan tertulis dari orang tua atau wali sebelum menambahkan seorang anak.</li>
        <li>Tulis nama depan anak saja. Jangan memasukkan nama lengkap, foto, tanggal lahir, atau alamat.</li>
        <li>Catat jawaban sesuai yang benar-benar disusun anak, karena data ini dipakai untuk riset.</li>
        <li>Hapus data seorang anak bila orang tuanya memintanya.</li>
      </ul>
      <p>
        Cara kami menyimpan dan memakai data dijelaskan di <Link href="/privasi">Kebijakan Privasi</Link>.
      </p>

      <h2>Pembelian mainan</h2>
      <p>Mainan BUMILOGI dibuat berdasarkan pesanan. Harga, pembayaran, dan pengiriman disepakati saat Anda memesan.</p>

      <h2>Batasan</h2>
      <p>
        Layanan diberikan apa adanya. Kami berusaha menjaga data tetap aman dan tersedia, tetapi tidak bisa menjamin layanan selalu bebas
        gangguan. Ekspor data kelas (CSV) secara berkala sebagai cadangan.
      </p>

      <h2>Perubahan ketentuan</h2>
      <p>Bila ketentuan ini berubah, tanggal berlaku di atas ikut diperbarui. Perubahan penting akan kami kirim lewat email kepada guru.</p>

      <h2>Kontak</h2>
      <p>
        Pertanyaan tentang ketentuan ini: <a href="mailto:bumilogi.edu@gmail.com">bumilogi.edu@gmail.com</a>
      </p>
    </article>
  );
}
