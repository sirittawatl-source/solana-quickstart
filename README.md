# LEO Vault — Vercel deploy

แพ็กเกจนี้เป็น static site ไฟล์เดียว หน้าเกมอยู่ที่ `index.html` และเล่นโหมดฝึกซ้อมได้ทันที

## Deploy ผ่าน Vercel

1. อัปโหลดโฟลเดอร์นี้เข้า GitHub หรือใช้ Vercel Drop กับไฟล์ ZIP นี้
2. ถ้าตั้งค่าผ่านหน้า Project Settings ให้เลือก Framework Preset = **Other**
3. เว้น Build Command ว่าง และตั้ง Output Directory เป็น `.` (หรือใช้ค่าเริ่มต้นของ Vercel สำหรับ static files)
4. Deploy แล้วเปิด URL ของโปรเจกต์

## ก่อนส่งงานโหมด on-chain

ใน `index.html` กำหนดค่า `CONTRACT` เป็น address ของ `LeoVault` ที่ deploy บน KUB Mainnet (chain ID 96) แล้ว redeploy หน้าเว็บ จากนั้นทดสอบเชื่อมกระเป๋าและทำธุรกรรมจริงหนึ่งรายการเพื่อเก็บ tx hash สำหรับแบบส่งงาน

โหมดเงินจริงจะยังไม่ทำงานจนกว่าจะใส่ contract address ที่ deploy แล้ว ตัวเกมฝึกซ้อมเล่นได้โดยไม่ต้องใช้กระเป๋า
