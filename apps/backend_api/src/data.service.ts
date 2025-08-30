
import { Injectable } from '@nestjs/common';

@Injectable()
export class DataService {
  users = [
    { id: 'user-001', name: 'คุณเอ', disabilityType: 'การเคลื่อนไหว', location: 'BKK',
      skills: ['กรอกข้อมูล','ตรวจสอบรูปภาพ','แท็กข้อมูล','แปลข้อความ'],
      healthToday: 'medium', maxContinuousMinutes: 60, walletBalance: 250, qualityScore: 4.5 },
    { id: 'user-002', name: 'คุณบี', disabilityType: 'การได้ยิน', location: 'CNX',
      skills: ['แปลข้อความ','กรอกข้อมูล'], healthToday: 'high', maxContinuousMinutes: 75, walletBalance: 120, qualityScore: 4.2 },
  ];

  jobs = [
    { id: 'job-101', type: 'micro', title: 'ตรวจสอบรูปภาพสินค้า 50 ภาพ', skillReq: ['ตรวจสอบรูปภาพ'], durationMin: 45, pay: 80 },
    { id: 'job-102', type: 'micro', title: 'กรอกข้อมูลแบบฟอร์ม 30 รายการ', skillReq: ['กรอกข้อมูล'], durationMin: 60, pay: 100 },
    { id: 'job-103', type: 'micro', title: 'แท็กข้อมูลข้อความ 40 ชิ้น', skillReq: ['แท็กข้อมูล'], durationMin: 50, pay: 95 },
    { id: 'job-104', type: 'project', title: 'แปลบทความสั้น 2 หน้า (ไทย→อังกฤษ)', skillReq: ['แปลข้อความ'], durationMin: 90, pay: 240 },
  ];

  submissions = []; // {jobId,userId,ts,quality,passed}
}
