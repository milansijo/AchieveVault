package com.jmsolutionss.servlets;

import com.jmsolutionss.dao.*;
import com.jmsolutionss.models.StudentGroup;
import com.jmsolutionss.models.User;

import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

@WebServlet("/export/group")
public class ExportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private transient IGroupDAO groupDAO;

    public void init() {
        groupDAO = new GroupDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Auth guard
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        String role = currentUser.getRole();

        // Only academic_admin and teacher allowed
        if (!"academic_admin".equals(role) && !"teacher".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
            return;
        }

        String groupId = request.getParameter("groupId");
        String type = request.getParameter("type"); // "points" or "rejected"

        if (groupId == null || groupId.isEmpty() || type == null || type.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing groupId or type parameter.");
            return;
        }

        // Institution + group scope check
        StudentGroup group = groupDAO.getGroupById(groupId);
        if (group == null || !group.getInstitution().equals(currentUser.getInstitution())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "You cannot export data from a group outside your institution.");
            return;
        }

        // For teachers, allow if assigned to the group OR department matches (comparing ID and resolved name)
        if ("teacher".equals(role)) {
            boolean isAssigned = groupDAO.getGroupsByTeacherId(currentUser.getId()).stream()
                    .anyMatch(g -> groupId.equals(g.getId()));
            if (!isAssigned) {
                String tDept = currentUser.getDepartment();
                String tDeptName = currentUser.getDepartmentName();
                String gDept = group.getDepartment();
                String gDeptName = group.getDepartmentName();
                boolean deptKnown = (tDept != null && !tDept.isEmpty()) || (tDeptName != null && !tDeptName.isEmpty());
                boolean gDeptKnown = (gDept != null && !gDept.isEmpty()) || (gDeptName != null && !gDeptName.isEmpty());
                boolean matches = !deptKnown || !gDeptKnown
                        || (gDept != null && tDept != null && gDept.equalsIgnoreCase(tDept))
                        || (gDeptName != null && tDeptName != null && gDeptName.equalsIgnoreCase(tDeptName))
                        || (gDeptName != null && tDept != null && gDeptName.equalsIgnoreCase(tDept))
                        || (gDept != null && tDeptName != null && gDept.equalsIgnoreCase(tDeptName));
                if (!matches) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "You cannot export data from a group outside your department.");
                    return;
                }
            }
        }

        String dateStr = new SimpleDateFormat("yyyy-MM-dd").format(new Date());
        String safeGroupName = group.getGroupName().replaceAll("[^a-zA-Z0-9_\\-]", "_");

        if ("points".equals(type)) {
            generatePointsSummary(response, groupId, safeGroupName, dateStr);
        } else if ("rejected".equals(type)) {
            generateRejectedReport(response, groupId, safeGroupName, dateStr);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid export type. Use 'points' or 'rejected'.");
        }
    }

    private void generatePointsSummary(HttpServletResponse response, String groupId, String groupName, String dateStr)
            throws IOException {

        String fileName = groupName + "_Points_Summary_" + dateStr + ".xlsx";
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");

        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Points Summary");

            // Header style
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerFont.setFontHeightInPoints((short) 12);
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.LIGHT_CORNFLOWER_BLUE.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setBorderBottom(BorderStyle.THIN);
            headerStyle.setBorderTop(BorderStyle.THIN);
            headerStyle.setBorderLeft(BorderStyle.THIN);
            headerStyle.setBorderRight(BorderStyle.THIN);

            // Data style
            CellStyle dataStyle = workbook.createCellStyle();
            dataStyle.setBorderBottom(BorderStyle.THIN);
            dataStyle.setBorderTop(BorderStyle.THIN);
            dataStyle.setBorderLeft(BorderStyle.THIN);
            dataStyle.setBorderRight(BorderStyle.THIN);

            // Number style for points column
            CellStyle numberStyle = workbook.createCellStyle();
            numberStyle.cloneStyleFrom(dataStyle);
            numberStyle.setAlignment(HorizontalAlignment.CENTER);

            // Header row
            Row headerRow = sheet.createRow(0);
            String[] headers = {"#", "Full Name", "Admission Number", "Register Number", "Total Activity Points"};
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            // Data rows from DB
            List<com.jmsolutionss.models.PointsSummaryDTO> dataList = groupDAO.getPointsSummaryForGroup(groupId);
            int rowNum = 1;
            for (com.jmsolutionss.models.PointsSummaryDTO dto : dataList) {
                Row row = sheet.createRow(rowNum);

                Cell numCell = row.createCell(0);
                numCell.setCellValue(rowNum);
                numCell.setCellStyle(numberStyle);

                Cell nameCell = row.createCell(1);
                nameCell.setCellValue(dto.getName() != null ? dto.getName() : "");
                nameCell.setCellStyle(dataStyle);

                Cell admCell = row.createCell(2);
                admCell.setCellValue(dto.getAdmissionNumber() != null ? dto.getAdmissionNumber() : "");
                admCell.setCellStyle(dataStyle);

                Cell regCell = row.createCell(3);
                regCell.setCellValue(dto.getRegisterNumber() != null ? dto.getRegisterNumber() : "");
                regCell.setCellStyle(dataStyle);

                Cell ptsCell = row.createCell(4);
                ptsCell.setCellValue(dto.getTotalPoints());
                ptsCell.setCellStyle(numberStyle);

                rowNum++;
            }

            // Auto-size columns
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            // Write to response
            try (OutputStream out = response.getOutputStream()) {
                workbook.write(out);
            }
        }
    }

    private void generateRejectedReport(HttpServletResponse response, String groupId, String groupName, String dateStr)
            throws IOException {

        String fileName = groupName + "_Rejected_Achievements_" + dateStr + ".xlsx";
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");

        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Rejected Achievements");

            // Header style
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerFont.setFontHeightInPoints((short) 12);
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.CORAL.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setBorderBottom(BorderStyle.THIN);
            headerStyle.setBorderTop(BorderStyle.THIN);
            headerStyle.setBorderLeft(BorderStyle.THIN);
            headerStyle.setBorderRight(BorderStyle.THIN);

            // Data style
            CellStyle dataStyle = workbook.createCellStyle();
            dataStyle.setBorderBottom(BorderStyle.THIN);
            dataStyle.setBorderTop(BorderStyle.THIN);
            dataStyle.setBorderLeft(BorderStyle.THIN);
            dataStyle.setBorderRight(BorderStyle.THIN);

            // Number style
            CellStyle numberStyle = workbook.createCellStyle();
            numberStyle.cloneStyleFrom(dataStyle);
            numberStyle.setAlignment(HorizontalAlignment.CENTER);

            // Header row
            Row headerRow = sheet.createRow(0);
            String[] headers = {"#", "Full Name", "Admission Number", "Register Number", "Achievement Title", "Category"};
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            // Data rows from DB — one row per rejected achievement
            List<com.jmsolutionss.models.RejectedAchievementDTO> dataList = groupDAO.getRejectedAchievementsForGroup(groupId);
            int rowNum = 1;
            for (com.jmsolutionss.models.RejectedAchievementDTO dto : dataList) {
                Row row = sheet.createRow(rowNum);

                Cell numCell = row.createCell(0);
                numCell.setCellValue(rowNum);
                numCell.setCellStyle(numberStyle);

                Cell nameCell = row.createCell(1);
                nameCell.setCellValue(dto.getName() != null ? dto.getName() : "");
                nameCell.setCellStyle(dataStyle);

                Cell admCell = row.createCell(2);
                admCell.setCellValue(dto.getAdmissionNumber() != null ? dto.getAdmissionNumber() : "");
                admCell.setCellStyle(dataStyle);

                Cell regCell = row.createCell(3);
                regCell.setCellValue(dto.getRegisterNumber() != null ? dto.getRegisterNumber() : "");
                regCell.setCellStyle(dataStyle);

                Cell titleCell = row.createCell(4);
                titleCell.setCellValue(dto.getAchievementTitle() != null ? dto.getAchievementTitle() : "");
                titleCell.setCellStyle(dataStyle);

                Cell catCell = row.createCell(5);
                catCell.setCellValue(dto.getCategoryName() != null ? dto.getCategoryName() : "");
                catCell.setCellStyle(dataStyle);

                rowNum++;
            }

            // Auto-size columns
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            // Write to response
            try (OutputStream out = response.getOutputStream()) {
                workbook.write(out);
            }
        }
    }
}
