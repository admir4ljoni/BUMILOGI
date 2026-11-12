import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Kebijakan Privasi — BUMILOGI",
  description: "Data apa yang disimpan situs dan aplikasi BUMILOGI Guru, untuk apa, dan cara menghapusnya.",
};

// Google requires this page before the app's Google sign-in can leave "Testing".
// Keep it in step with what lib/db/schema.ts actually stores.
export default function PrivacyPage() {
  return (
    <article className="container privacy">
      <h1>Kebijakan Privasi</h1>
      <p className="lead">
        BUMILOGI adalah proyek riset kampus di Universitas Sebelas Maret, Surakarta, tentang perkembangan berpikir komputasional anak usia 4–6
        tahun. Halaman ini menjelaskan data yang kami simpan lewat situs ini dan aplikasi BUMILOGI Guru, untuk apa data itu dipakai, dan cara
        menghapusnya.
      </p>
      <p>Berlaku sejak 9 Desember 2026.</p>

      <h2>Data yang kami simpan</h2>
      <ul>
        <li>
          <strong>Akun guru:</strong> nama, alamat email, dan kata sandi dalam bentuk tersandi (hash). Jika masuk dengan Google, kami menerima
          nama, email, dan foto profil akun Google Anda.
        </li>
        <li>
          <strong>Sesi masuk:</strong> alamat IP dan jenis perangkat atau peramban, agar Anda tetap masuk dan akun tetap aman.
        </li>
        <li>
          <strong>Data kelas:</strong> nama kelas, nama depan anak, level yang diberikan, dan jawaban anak (urutan keping arah, hasilnya, dan
          waktunya).
        </li>
      </ul>
      <p>
        Kami <strong>tidak</strong> menyimpan nama lengkap, foto, tanggal lahir, atau alamat anak. Situs ini tidak memakai iklan atau alat
        pelacak; cookie hanya dipakai untuk masuk.
      </p>

      <h2>Persetujuan orang tua</h2>
      <p>Guru meminta persetujuan tertulis dari orang tua atau wali sebelum menambahkan seorang anak ke aplikasi.</p>

      <h2>Untuk apa data dipakai</h2>
      <ul>
        <li>Menjalankan aplikasi: memeriksa jawaban anak dan menampilkan grafik kemajuan kepada gurunya.</li>
        <li>Riset BUMILOGI tentang perkembangan berpikir komputasional anak. Laporan riset tidak menyebut nama anak.</li>
        <li>Email hanya dipakai untuk masuk dan mengirim tautan atur ulang kata sandi.</li>
      </ul>
      <p>Kami tidak menjual data dan tidak membagikannya untuk iklan.</p>

      <h2>Siapa yang bisa melihat data</h2>
      <ul>
        <li>Guru hanya bisa melihat kelas, anak, dan jawaban miliknya sendiri.</li>
        <li>Tim peneliti BUMILOGI, untuk keperluan riset.</li>
        <li>
          Penyedia layanan yang kami pakai: Vercel (server situs), Neon (database, di Singapura), Google (masuk dengan Google), dan Gmail
          (email atur ulang kata sandi).
        </li>
      </ul>

      <h2>Menghapus data</h2>
      <ul>
        <li>Guru bisa menghapus jawaban, data anak (beserta semua jawabannya), dan kelas kapan saja dari aplikasi.</li>
        <li>Orang tua yang ingin data anaknya dihapus dapat meminta kepada guru, atau menghubungi kami langsung.</li>
        <li>Untuk menghapus akun guru, kirim email kepada kami dari alamat email akun tersebut.</li>
      </ul>

      <h2>Kontak</h2>
      <p>
        Pertanyaan atau permintaan hapus data: <a href="mailto:bumilogi.edu@gmail.com">bumilogi.edu@gmail.com</a>
      </p>
    </article>
  );
}
