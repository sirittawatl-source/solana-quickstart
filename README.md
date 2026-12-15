# Solana Quickstart (devnet)

สคริปต์ `quickstart.ts` รันบน Solana Playground (devnet) ตามขั้นตอนของ Solana Quickstart

## สิ่งที่สคริปต์ทำ
1. ตรวจสอบยอด SOL ของกระเป๋า
2. สร้างโทเค็น Token-2022 ชื่อ Example Fund (EXF) ซัพพลาย 1000
3. ส่ง 100 EXF ให้ผู้รับ
4. Freeze บัญชีผู้รับ (การโอนถูกบล็อก) แล้ว Thaw และโอนกลับ 10 EXF

## หลักฐานการรัน
- Wallet: F6djLfkEuhwxwRXcWrzJn1u5TtjwRYBPCri4Ptg581sQ
- Mint (EXF): 49iTskDdDDh3JZ42aoBZnXZPCt4h3sTj649XK6C7LnZC
- Explorer: https://explorer.solana.com/address/49iTskDdDDh3JZ42aoBZnXZPCt4h3sTj649XK6C7LnZC?cluster=devnet
