<%-- 
    Document   : exportAttendanceExcel
    Created on : 22-Jul-2025, 12:31:47 am
    Author     : laksh
--%>

<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%@ page contentType="application/vnd.ms-excel" %>
<%@ page session="false" %>

<%
    String filterDate = request.getParameter("date");
    if (filterDate == null || filterDate.trim().isEmpty()) {
        filterDate = new SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
    }
    String filterDept = request.getParameter("dept");
    String filterYear = request.getParameter("year");

    response.setHeader("Content-Disposition", "attachment; filename=attendance_" + filterDate + ".xls");
%>

<html>
<head>
    <meta charset="UTF-8" />
</head>
<body>
<table border="1">
    <tr style="background-color:#1565c0; color:#fff;">
        <th>#</th>
        <th>Student ID</th>
        <th>Name</th>
        <th>Department</th>
        <th>Year</th>
        <th>Status</th>
        <th>Date</th>
    </tr>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

        StringBuilder sql = new StringBuilder(
            "SELECT s.student_id, s.student_name, s.department, s.year, " +
            "COALESCE(a.status, 'Absent') AS status, " +
            "COALESCE(a.attendance_date, ?) AS attendance_date " +
            "FROM student_faces s " +
            "LEFT JOIN attendance a ON s.student_id = a.student_id AND a.attendance_date = ? "
        );

        boolean hasDept = filterDept != null && !filterDept.trim().isEmpty();
        boolean hasYear = filterYear != null && !filterYear.trim().isEmpty();

        if (hasDept || hasYear) {
            sql.append("WHERE 1=1 ");
            if (hasDept) {
                sql.append("AND s.department = ? ");
            }
            if (hasYear) {
                sql.append("AND s.year = ? ");
            }
        }

        sql.append("ORDER BY s.student_name");

        PreparedStatement ps = con.prepareStatement(sql.toString());

        int paramIndex = 1;
        java.sql.Date sqlDate = java.sql.Date.valueOf(filterDate);
        ps.setDate(paramIndex++, sqlDate);  // for COALESCE attendance_date fallback
        ps.setDate(paramIndex++, sqlDate);  // for attendance_date join condition
        if (hasDept) {
            ps.setString(paramIndex++, filterDept);
        }
        if (hasYear) {
            ps.setInt(paramIndex++, Integer.parseInt(filterYear));
        }

        ResultSet rs = ps.executeQuery();

        int rowNo = 1;
        boolean hasData = false;
        while (rs.next()) {
            hasData = true;
%>
    <tr>
        <td><%= rowNo++ %></td>
        <td><%= rs.getString("student_id") %></td>
        <td><%= rs.getString("student_name") %></td>
        <td><%= rs.getString("department") %></td>
        <td><%= rs.getInt("year") %></td>
        <td><%= rs.getString("status") %></td>
        <td><%= rs.getDate("attendance_date") %></td>
    </tr>
<%
        }
        if (!hasData) {
%>
    <tr>
        <td colspan="7" style="color:red;text-align:center;">No attendance records found for the selected filters.</td>
    </tr>
<%
        }
        rs.close(); ps.close(); con.close();
    } catch (Exception e) {
%>
    <tr>
        <td colspan="7" style="color:red;text-align:center;">Error: <%= e.getMessage() %></td>
    </tr>
<%
    }
%>
</table>
</body>
</html>
