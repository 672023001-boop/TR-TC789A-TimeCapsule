# Kapsul Waktu Digital (TimeCapsule) — Implementasi Blockchain Ethereum

**Mata Kuliah:** Teknologi Blockchain (TC789A)
**Program Studi:** Teknik Informatika — Fakultas Teknologi Informasi (FTI), Universitas Kristen Satya Wacana
**Dosen Pengampu:** Teguh Indra Bayu, Ph.D.
**Semester:** Genap 2026/2027

**Anggota Tim:**
| Nama | NIM |
|---|---|
| Muhammad Rafif | 672023001 |
| Isna Dian Pratiwi | 672023124 |

---

## 1. Deskripsi Aplikasi

**TimeCapsule** adalah aplikasi terdesentralisasi (DApp) yang memungkinkan pengguna mengunci sebuah pesan (resolusi, pesan rahasia, atau janji pada diri sendiri) ke dalam smart contract Ethereum. Pesan tersebut **tidak dapat dibaca** sampai waktu buka (`unlockTime`) yang ditentukan tercapai, memanfaatkan `block.timestamp` pada EVM sebagai mekanisme *time-lock*.

Aplikasi ini dibangun di atas fondasi node Ethereum lokal (Anvil, bagian dari Foundry) sebagai pemenuhan Tugas Rancang (TR) TC789A, sekaligus mendemonstrasikan konsep private network Ethereum (Chapter 12) melalui opsi Geth Clique PoA.

## 2. Struktur Folder

```
MUHAMMAD RAFIF_672023001_ISNA DIAN PRATIWI_672023124_TR/
├── genesis.json                          # Genesis file jaringan privat Geth (Clique PoA)
├── src/
│   ├── SimpleStorage.sol                 # Smart contract latihan fondasi
│   └── TimeCapsule.sol                   # Smart contract aplikasi (fungsi utama)
├── foundry.toml, test/, script/          # Konfigurasi proyek Foundry + unit test
├── app/
│   └── app.js                            # Aplikasi CLI (Node.js + ethers.js)
├── README.md                             # Dokumen ini
├── bukti_deploy.txt                      # Bukti alamat kontrak, tx hash, gas terpakai
└── laporan_TR_NAMA1_NIM1_NAMA2_NIM2.docx # Laporan TR lengkap beserta analisis
```

## 3. Prasyarat & Environment

| Komponen | Versi / Keterangan |
|---|---|
| OS | WSL2 — Ubuntu 24.04 LTS |
| Toolchain | Foundry (forge, cast, anvil) v1.7.x |
| Geth (opsional, Langkah 6) | v1.13.15-stable (Clique PoA) |
| Node.js & npm | untuk pustaka `ethers.js` |
| RPC endpoint utama (aplikasi) | `http://127.0.0.1:8545` (Anvil) — **Chain ID 31337** |
| RPC node privat (opsional, konsep Chapter 12) | `http://127.0.0.1:8546` (Geth Clique PoA) — **Network ID 786** |

> Catatan: deployment seluruh smart contract aplikasi (SimpleStorage & TimeCapsule) **wajib** dilakukan di node Anvil (port 8545). Node Geth privat (port 8546) hanya digunakan untuk mendemonstrasikan konsep private net & sealing PoA sesuai Chapter 12, bukan untuk deployment aplikasi.

## 4. Cara Menjalankan Fondasi Ethereum Lokal

```bash
# 1. Jalankan node lokal Anvil (biarkan terminal ini tetap terbuka)
anvil

# 2. (Terminal baru) Masuk ke folder proyek
cd my-dapp

# 3. Set private key akun #0 Anvil (bawaan, aman untuk praktikum lokal)
PK=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# 4. Kompilasi seluruh smart contract
forge build
```

### (Opsional) Menjalankan Private Net Geth (Clique PoA) — Konsep Chapter 12

```bash
mkdir ~/ethpriv && cd ~/ethpriv
echo "pass123" > pwd.txt
geth account new --datadir . --password pwd.txt      # catat alamat sebagai <SIGNER>
geth --datadir . init genesis.json
geth --datadir . --networkid 786 --http --http.addr 127.0.0.1 --http.port 8546 \
  --http.api "eth,net,web3,personal,clique,debug" --http.corsdomain "*" \
  --nodiscover --allow-insecure-unlock --unlock <SIGNER> --password pwd.txt \
  --mine --miner.etherbase <SIGNER>
```

## 5. Deploy Smart Contract

```bash
# Deploy SimpleStorage (fondasi)
forge create src/SimpleStorage.sol:SimpleStorage \
  --rpc-url http://127.0.0.1:8545 --private-key $PK --broadcast

# Deploy TimeCapsule (aplikasi utama)
forge create src/TimeCapsule.sol:TimeCapsule \
  --rpc-url http://127.0.0.1:8545 --private-key $PK --broadcast
```

Alamat kontrak dan transaction hash hasil deploy dicatat pada `bukti_deploy.txt`.

## 6. Alamat Kontrak Aplikasi

| Kontrak | Alamat |
|---|---|
| SimpleStorage | `0x5FbDB2315678afecb367f032d93F642f64180aa3` |
| **TimeCapsule** | `0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0` |

## 7. Interaksi via CLI (cast)

```bash
# READ — cek jumlah kapsul
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "capsuleCount()(uint256)" \
  --rpc-url http://127.0.0.1:8545

# WRITE #1 — segel kapsul (menyimpan pesan + unlock time)
UNLOCK_TIME=$(( $(date +%s) + 60 ))
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 \
  "sealMessage(string,uint256)" "Resolusi 2027: belajar Solidity setiap hari" $UNLOCK_TIME \
  --rpc-url http://127.0.0.1:8545 --private-key $PK

# READ — sebelum waktu tercapai (harus REVERT: "Capsule is still locked")
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "readMessage(uint256)(string)" 0 \
  --rpc-url http://127.0.0.1:8545

# Majukan waktu blok Anvil
cast rpc evm_increaseTime 61 --rpc-url http://127.0.0.1:8545
cast rpc evm_mine --rpc-url http://127.0.0.1:8545

# WRITE #2 — buka kapsul (readMessage sebagai transaksi, memancarkan event CapsuleOpened)
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "readMessage(uint256)(string)" 0 \
  --rpc-url http://127.0.0.1:8545 --private-key $PK

# READ ulang — pesan berhasil dibaca (read-only, tanpa gas)
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "readMessage(uint256)(string)" 0 \
  --rpc-url http://127.0.0.1:8545
```

## 8. Menjalankan Aplikasi CLI (Node.js + ethers.js)

```bash
cd my-dapp
npm init -y
npm install ethers
mkdir app   # file app/app.js sudah tersedia di repo ini

# Menyegel kapsul baru (unlock 60 detik dari sekarang)
node app/app.js seal "Pesan rahasia untuk diri sendiri" 60

# Membaca kapsul (akan gagal jika belum 60 detik, sukses setelahnya)
node app/app.js read 1
```

Konfigurasi pada `app/app.js`:
- `RPC_URL` = `http://127.0.0.1:8545`
- `CONTRACT_ADDRESS` = `0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0`
- `PRIVATE_KEY` = private key akun #0 Anvil (sama dengan `$PK`)

## 9. Ringkasan Fungsi Smart Contract `TimeCapsule.sol`

| Fungsi | Tipe | Deskripsi |
|---|---|---|
| `sealMessage(string, uint256)` | write | Menyimpan pesan baru & waktu buka; memancarkan event `CapsuleSealed` |
| `readMessage(uint256)` | write* | Membaca pesan; revert jika waktu belum tiba; memancarkan event `CapsuleOpened` saat pertama kali dibuka |
| `getCapsuleStatus(uint256)` | read (view) | Melihat status kapsul tanpa mengubah state |

\* `readMessage()` bersifat state-changing (bukan `view`) karena menulis status `opened` dan memancarkan event saat pesan pertama kali dibuka — memenuhi kriteria minimal 1 fungsi write, 1 fungsi read, dan 1 event.

## 10. Bukti Pengerjaan

Seluruh alamat kontrak, transaction hash, dan gas terpakai hasil praktikum dicatat lengkap pada file [`bukti_deploy.txt`](./bukti_deploy.txt). Foto terminal (bukan screenshot) sebagai bukti anti-plagiat dilampirkan pada laporan TR (`laporan_TR_MUHAMMAD-RAFIF_672023001_ISNA-DIAN-PRATIWI_672023124.docx`).

## 11. Referensi

- Imran Bashir, *Mastering Blockchain, Second Edition* (Packt Publishing, 2018) — Chapter 10–12.
- Foundry Book — <https://book.getfoundry.sh>
- Go-Ethereum (Geth) Documentation — <https://geth.ethereum.org/docs>
- Ethereum Developer Documentation — <https://ethereum.org/developers>
- Solidity Documentation — <https://docs.soliditylang.org>
