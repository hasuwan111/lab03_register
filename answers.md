# Lab L3 · answers.md (TH)

ชื่อ-สกุล: ฮาซูวัน ขวัญ (Hasuwan Khwan)
รหัสนักศึกษา: 67108951
ลิงก์ repo: https://github.com/hasuwan111/lab03_register

## Q1 · Requirement → โค้ด
เลือก **AC3 (Student ID: ตัวเลขล้วน 7–10 หลัก)**
- โค้ดใน `lib/validators.dart`: ฟังก์ชัน `validateStudentId(String? value)` (บรรทัด 21–27)
  - บรรทัด 9: `final _digits = RegExp(r'^\d+$');`
  - บรรทัด 24: `if (!_digits.hasMatch(text)) return 'Digits only';`
  - บรรทัด 25: `if (text.length < 7 || text.length > 10) return 'Must be 7–10 digits';`
- Test ที่ตรวจสอบ:
  - Unit tests ใน `test/validators_test.dart`: `'AC3: student ID with a letter is Digits only'` (บรรทัด 22–25) และ `'AC3: 6 and 11 digits are rejected, 7 and 10 are OK'` (บรรทัด 27–32)
  - Widget test ใน `test/register_page_test.dart`: `'AC3: student ID errors'` (บรรทัด 49–57) รวมถึงแถวที่ 3 และ 4 ในตารางทดสอบด้านล่าง
- ถ้า requirement เปลี่ยนเป็น **"รหัส 8 หลักพอดี"**: แก้บรรทัด 25 ใน `lib/validators.dart` จาก `if (text.length < 7 || text.length > 10) return 'Must be 7–10 digits';` เป็น `if (text.length != 8) return 'Must be 8 digits';` (พร้อมปรับ test ใน `test/validators_test.dart` และ `test/register_page_test.dart` ให้ตรวจความยาว 8 หลัก)

## Q2 · Event flow
1. ผู้ใช้กดปุ่ม `Register` (`FilledButton` ใน `lib/main.dart` บรรทัด 93–96) ซึ่งเรียกเมธอด `_register()` (บรรทัด 50)
2. `_register()` เรียก `_formKey.currentState!.validate()` (บรรทัด 51) ทำให้ `Form` เรียกฟังก์ชัน `validator` ของ `TextFormField` ทั้ง 4 ช่อง (`validateName`, `validateStudentId`, `validateEmail`, `validateYear`)
3. หากมีช่องใดคืนค่า error string (ไม่เป็น `null`) `validate()` จะคืน `false`, ช่องนั้นแสดงข้อความ error สีแดงใต้ช่อง และ `_register()` จบการทำงานทันทีด้วย `return;`
4. หากทุกช่องคืน `null` (`validate()` คืน `true`) โค้ดจะดึงค่าที่ตัดช่องว่างหัว-ท้ายด้วย `_name.text.trim()` และ `_id.text.trim()` (บรรทัด 52–53)
5. เรียก `setState(() => _count++)` (บรรทัด 54) เพื่อเพิ่มค่า `_count` และสั่งให้ `build()` วาด `Text('Registered: $_count')` (บรรทัด 98) ใหม่
6. เรียก `ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registered: $name ($id)')))` (บรรทัด 55–57) เพื่อแสดง `SnackBar`
7. ล้างข้อความใน controller ทั้ง 4 ตัว (`_name`, `_id`, `_email`, `_year`) ด้วย `c.clear()` (บรรทัด 58–60)

เหตุผลที่ `_count++` ต้องอยู่ใน `setState` แต่ `showSnackBar` ไม่ต้อง: `_count` เป็นตัวแปร state ของ `_RegisterPageState` ที่ใช้แสดงผลใน `build()` ถ้าแก้ค่านอก `setState()` เฟรมเวิร์กจะไม่รู้ว่าต้อง rebuild widget ทำให้ตัวเลขบนหน้าจอไม่อัปเดต ส่วน `ScaffoldMessenger.of(context).showSnackBar(...)` เป็นการส่งคำสั่งไปยัง `ScaffoldMessengerState` ซึ่งจัดการ overlay และ animation ของ `SnackBar` ด้วย state ของตัวเอง ไม่ได้อาศัยการ rebuild ของ `_RegisterPageState`

## Q3 · ลำดับการตรวจและค่าขอบ
เหตุผลที่ `validateStudentId` (`lib/validators.dart` บรรทัด 21–27) ตรวจ **ว่าง → ตัวเลข → ความยาว** ตามลำดับ:
1. **ว่าง (`text.isEmpty` บรรทัด 23)**: ถ้าผู้ใช้ยังไม่กรอกข้อมูล ควรขึ้น `'Required'` ทันที ไม่ใช่ `'Digits only'` หรือ `'Must be 7–10 digits'`
2. **ตัวเลข (`!_digits.hasMatch(text)` บรรทัด 24)**: ยืนยันก่อนว่าทุกตัวเป็นตัวเลข (เช่น `'66a2345'` มี 7 ตัวอักษรแต่มีตัวอักษรปน จึงควรได้ `'Digits only'`)
3. **ความยาว (`text.length < 7 || text.length > 10` บรรทัด 25)**: เมื่อมั่นใจแล้วว่าไม่ว่างและเป็นตัวเลขล้วน จึงค่อยตรวจช่วง 7–10 หลักและคืน `'Must be 7–10 digits'` ได้ตรงความหมาย

ค่าขอบที่ทดสอบ:
- **Year (`1–8`)**: เลือก `0` (ขอบล่างที่อยู่นอกช่วง คาดหวัง `'Must be 1–8'`) และ `8` (ขอบบนที่อยู่ในช่วง คาดหวังผ่าน `null`) (และตรวจ `1` กับ `9` ด้วย) เพื่อยืนยันว่าเงื่อนไข `year < 1 || year > 8` ไม่มีข้อผิดพลาดแบบ off-by-one ทั้งด้านต่ำสุดและสูงสุด
- **Student ID (`7–10` หลัก)**: เลือก `'661234'` (6 หลัก — ขอบล่างนอกช่วง คาดหวัง `'Must be 7–10 digits'`) และ `'66123456789'` (11 หลัก — ขอบบนนอกช่วง คาดหวัง `'Must be 7–10 digits'`) คู่กับ `'6612345'` (7 หลัก) และ `'6612345678'` (10 หลัก) ใน `test/validators_test.dart` เพื่อยืนยันขอบเขตความยาวทั้งสองฝั่ง

## ตารางทดสอบ

| ประเภท | input หรือการกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| AC1 | ทุกช่องว่าง กด Register | “Required” 4 ช่อง ไม่มี SnackBar | ผ่าน: แสดง “Required” สีแดงใต้ทั้ง 4 ช่อง ไม่มี SnackBar และแสดง `Registered: 0` (ตรวจทั้งบน emulator และ `flutter test`) |
| AC2 | Name “  Nok  ” ช่องอื่นถูก | SnackBar “Registered: Nok (6612345)” | ผ่าน: trim ชื่อเป็น `Nok` และแสดง SnackBar `Registered: Nok (6612345)` (ตรวจทั้งบน emulator และ `flutter test`) |
| AC3 | Student ID “66a2345” | “Digits only” | ผ่าน: แสดง “Digits only” สีแดงใต้ช่อง Student ID (ตรวจทั้งบน emulator และ `flutter test`) |
| AC3 | Student ID “661234” (6 หลัก) | “Must be 7–10 digits” | ผ่าน: คืนค่า/แสดง “Must be 7–10 digits” และไม่มี SnackBar (ตรวจใน `validators_test.dart` และ `register_page_test.dart`) |
| AC4 | Email “nok@mail” | “Invalid email” | ผ่าน: แสดง “Invalid email” สีแดงใต้ช่อง Email (ตรวจทั้งบน emulator และ `flutter test`) |
| AC5 | Year 0 แล้ว 9 | “Must be 1–8” ทั้งสองค่า | ผ่าน: `0` คืนค่า “Must be 1–8” ใน `validators_test.dart`; `9` แสดง “Must be 1–8” สีแดงใต้ช่อง Year ทั้งบน emulator และ `flutter test` |
| AC5 | Year 1 แล้ว 8 | ผ่าน ไม่มี error | ผ่าน: `1` ผ่านใน `validators_test.dart`; `8` ผ่านไม่มี error และแสดง SnackBar ใน `validators_test.dart` และ `register_page_test.dart` |
| AC6 | กรอกถูกทุกช่อง กด Register | SnackBar ช่องว่างหมด “Registered: 1” | ผ่าน: แสดง SnackBar `Registered: Nok (6612345)` ช่องกรอกถูกล้างว่างทั้ง 4 ช่อง และตัวนับเปลี่ยนเป็น `Registered: 1` (ตรวจทั้งบน emulator และ `flutter test`) |

## การใช้ AI
ใช้ AI (Antigravity swarm agents) ช่วยจัดการโครงสร้างโปรเจกต์เริ่มต้น เขียนฟังก์ชันตรวจสอบข้อมูลใน `lib/validators.dart` และหน้าจอฟอร์มใน `lib/main.dart` รันชุดทดสอบอัตโนมัติ ทดสอบการทำงานจริงบน Android emulator และเรียบเรียงคำตอบ โดยผู้เรียนได้ตรวจสอบผลจาก `flutter test` ภาพหน้าจอ `67108951_L3_S1.png`, `67108951_L3_S2.png` และเนื้อหาคำตอบทั้งหมดด้วยตนเอง
