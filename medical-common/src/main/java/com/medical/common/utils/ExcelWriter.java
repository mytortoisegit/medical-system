package com.medical.common.utils;

import com.medical.common.base.UserData;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;

import java.io.FileOutputStream;
import java.util.List;

public class ExcelWriter {

    /**
     * 将解密后的数据写出到 Excel
     */
    public void writeDecryptedExcel(List<UserData> dataList, String outputPath) throws Exception {

        // 关键：内存中只保留 500 行，其余写磁盘
        try (SXSSFWorkbook workbook = new SXSSFWorkbook(500)) {

            Sheet sheet = workbook.createSheet("解密结果");

            // ===== 表头 =====
            Row header = sheet.createRow(0);
            header.createCell(0).setCellValue("姓名");
            header.createCell(1).setCellValue("手机号");
            header.createCell(2).setCellValue("身份证号（解密后）");
            header.createCell(3).setCellValue("身份证号（加密）");

            // ===== 数据行 =====
            int rowNum = 1;
            for (UserData data : dataList) {
                Row row = sheet.createRow(rowNum++);

                row.createCell(0).setCellValue(data.getName());
                row.createCell(1).setCellValue(data.getPhoneNumber());
                row.createCell(2).setCellValue(data.getDecryptedIdCard());
                row.createCell(3).setCellValue(data.getEncryptedIdCard());

                // 进度提示
                if (rowNum % 5000 == 0) {
                    System.out.println("已写出：" + rowNum + " 条");
                }
            }

            // 自动列宽（仅对内存中行生效，够用了）
            for (int i = 0; i < 4; i++) {
                sheet.autoSizeColumn(i);
            }

            // ===== 输出文件 =====
            try (FileOutputStream fos = new FileOutputStream(outputPath)) {
                workbook.write(fos);
            }

            // 清理临时文件
            workbook.dispose();
        }

        System.out.println("✅ Excel 输出完成：" + outputPath);
    }
}