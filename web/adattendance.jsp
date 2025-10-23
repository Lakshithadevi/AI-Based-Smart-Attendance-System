<%-- 
    Document   : adattendance
    Created on : 20-Jul-2025, 7:56:58 pm
    Author     : laksh
--%>
<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%@ page session="true" %>

<%
    // Admin session check (optional)
    String adminUser = (String) session.getAttribute("adminUser");
    if (adminUser == null || !adminUser.equals("admin")) {
        response.sendRedirect("admin_login.jsp");
        return;
    }

    // Get filters with defaults
    String filterDate = request.getParameter("date");
    if (filterDate == null || filterDate.trim().isEmpty()) {
        filterDate = new SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
    }
    String filterDept = request.getParameter("dept");
    String filterYear = request.getParameter("year");

    // Edit & update parameters
    String editId = request.getParameter("editId");
    String newStatus = request.getParameter("statusUpdate");
    String message = "";

    // Update attendance if statusUpdate submitted
    if(editId != null && newStatus != null){
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

            PreparedStatement psCheck = con.prepareStatement(
                "SELECT * FROM attendance WHERE student_id=? AND attendance_date=?"
            );
            psCheck.setString(1, editId);
            psCheck.setDate(2, java.sql.Date.valueOf(filterDate));
            ResultSet rsCheck = psCheck.executeQuery();

            if(rsCheck.next()){
                // Update existing
                PreparedStatement psUpdate = con.prepareStatement(
                    "UPDATE attendance SET status=? WHERE student_id=? AND attendance_date=?"
                );
                psUpdate.setString(1, newStatus);
                psUpdate.setString(2, editId);
                psUpdate.setDate(3, java.sql.Date.valueOf(filterDate));
                psUpdate.executeUpdate();
                psUpdate.close();
                message = "Attendance updated successfully!";
            } else {
                // Insert new
                PreparedStatement psInsert = con.prepareStatement(
                    "INSERT INTO attendance(student_id, attendance_date, status) VALUES(?,?,?)"
                );
                psInsert.setString(1, editId);
                psInsert.setDate(2, java.sql.Date.valueOf(filterDate));
                psInsert.setString(3, newStatus);
                psInsert.executeUpdate();
                psInsert.close();
                message = "Attendance added successfully!";
            }

            rsCheck.close(); psCheck.close(); con.close();
        } catch(Exception e){
            message = "Error updating attendance: "+e.getMessage();
        }
    }
    
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <title>Attendance - Thiagarajar College</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet" />
    <style>
        body { font-family:'Poppins',sans-serif;background:#f9f9f9;padding:100px 20px 60px; }
        header { background:#1565c0;color:#fff;padding:20px 40px;display:flex;align-items:center;gap:15px;position:fixed;top:0;left:0;width:100%;box-shadow:0 2px 8px rgba(0,0,0,.2);z-index:100; }
        header img { height:60px; }
        header h1 { font-family:'Roboto Slab',serif;font-size:26px;margin:0; }
        h2 { color:#1565c0;font-family:'Roboto Slab',serif;text-align:center;margin:30px 0 10px; }
        form { text-align:center;margin-bottom:20px; }
        select { padding:8px 12px; font-size:14px; border:1px solid #aaa; border-radius:5px; }
        input[type=submit], .export-btn { padding:8px 18px; background:#1565c0; color:#fff; font-weight:bold; border:none; border-radius:5px; cursor:pointer; margin-left:10px; text-decoration:none; }
        input[type=submit]:hover, .export-btn:hover { background:#0d47a1; }
        table { border-collapse:collapse;width:95%;margin:20px auto;background:#fff;box-shadow:0 2px 10px rgba(0,0,0,.1); }
        th, td { padding:12px;border:1px solid #ddd;text-align:center; }
        th { background:#1565c0;color:#fff; }
        tr:nth-child(even) { background:#f2f2f2; }
        .absent { background:#ffebee; }
        .absent td:last-child { color:#c62828;font-weight:600; }
        .message { text-align:center; margin-bottom:15px; font-size:14px; color:green; }
        footer { background:#1565c0;color:#fff;text-align:center;padding:15px;font-size:14px;position:fixed;bottom:0;left:0;width:100%;box-shadow:0 -2px 8px rgba(0,0,0,.2); }
        .des {
    display: block;
    text-align: center;
    margin-top: 30px;
}
.des a {
    text-decoration: none;   /* removes underline */
    color: #1565c0;
    font-weight: 600;
    font-family: 'Poppins', sans-serif;
}
    </style>
</head>
<body>

<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'" />
    <h1>Thiagarajar College - Attendance Portal</h1>
</header>

    <h2>Attendance Records for <%= filterDate %></h2><br>

<div class="message"><%= message %></div>

<form method="get">
    <label>Date:
        <input type="date" name="date" value="<%= filterDate %>">
    </label>
    <label>Department:
        <select name="dept">
            <option value="">All</option>
            <option value="CS" <%= "CS".equals(filterDept) ? "selected" : "" %>>CS</option>
            <option value="IT" <%= "IT".equals(filterDept) ? "selected" : "" %>>IT</option>
            <option value="BCA" <%= "BCA".equals(filterDept) ? "selected" : "" %>>BCA</option>
        </select>
    </label>
    <label>Year:
        <select name="year">
            <option value="">All</option>
            <option value="1" <%= "1".equals(filterYear) ? "selected" : "" %>>1st Year</option>
            <option value="2" <%= "2".equals(filterYear) ? "selected" : "" %>>2nd Year</option>
            <option value="3" <%= "3".equals(filterYear) ? "selected" : "" %>>3rd Year</option>
        </select>
    </label>
    <input type="submit" value="Filter">
    <a href="exportAttendanceExcel.jsp?date=<%= filterDate %>&dept=<%= filterDept != null ? filterDept : "" %>&year=<%= filterYear != null ? filterYear : "" %>" class="export-btn">Download Excel</a>
</form> 

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

        StringBuilder sql = new StringBuilder(
            "SELECT s.student_id, s.student_name, s.department, s.year, " +
            "COALESCE(a.status, 'Absent') AS status " +
            "FROM student_faces s " +
            "LEFT JOIN attendance a ON s.student_id = a.student_id AND a.attendance_date = ? "
        );

        boolean hasDept = filterDept != null && !filterDept.trim().isEmpty();
        boolean hasYear = filterYear != null && !filterYear.trim().isEmpty();

        if(hasDept || hasYear){
            sql.append("WHERE 1=1 ");
            if(hasDept) sql.append("AND s.department = ? ");
            if(hasYear) sql.append("AND s.year = ? ");
        }
        sql.append("ORDER BY s.student_name");

        PreparedStatement ps = con.prepareStatement(sql.toString());
        int paramIndex = 1;
        ps.setDate(paramIndex++, java.sql.Date.valueOf(filterDate));
        if(hasDept) ps.setString(paramIndex++, filterDept);
        if(hasYear) ps.setInt(paramIndex++, Integer.parseInt(filterYear));

        ResultSet rs = ps.executeQuery();
%>

<table>
<tr>
    <th>#</th>
    <th>Student ID</th>
    <th>Name</th>
    <th>Department</th>
    <th>Year</th>
    <th>Status</th>
    <th>Actions</th>
</tr>
<%
    int rowNo = 1;
    boolean hasData = false;
    while(rs.next()){
        hasData = true;
        String sid = rs.getString("student_id");
        String sname = rs.getString("student_name");
        String status = rs.getString("status");
        boolean absent = "Absent".equalsIgnoreCase(status);
%>
<tr class="<%= absent ? "absent" : "" %>">
    <td><%= rowNo++ %></td>
    <td><%= sid %></td>
    <td><%= sname %></td>
    <td><%= rs.getString("department") %></td>
    <td><%= rs.getInt("year") %></td>
    <td>
    <%
        if(editId != null && editId.equals(sid)){
    %>
        <form method="get" style="margin:0;">
            <input type="hidden" name="date" value="<%= filterDate %>"/>
            <input type="hidden" name="dept" value="<%= filterDept != null ? filterDept : "" %>"/>
            <input type="hidden" name="year" value="<%= filterYear != null ? filterYear : "" %>"/>
            <input type="hidden" name="editId" value="<%= sid %>"/>
            <select name="statusUpdate">
                <option value="Present" <%= "Present".equals(status) ? "selected" : "" %>>Present</option>
                <option value="Absent" <%= "Absent".equals(status) ? "selected" : "" %>>Absent</option>
            </select>
            <input type="submit" value="Save"/>
            <button type="button" onclick="window.location.href='adattendance.jsp?date=<%= filterDate %>&dept=<%= filterDept %>&year=<%= filterYear %>'" style="margin-left:10px;padding:6px 12px;border:none;border-radius:5px;background:#c62828;color:#fff;cursor:pointer;">Cancel</button>
        </form>
    <%
        } else {
            out.print(status);
        }
    %>
    </td>
    <td>
    <%
        if(editId == null || !editId.equals(sid)){
    %>
        <a href="adattendance.jsp?date=<%= filterDate %>&dept=<%= filterDept %>&year=<%= filterYear %>&editId=<%= sid %>">Edit</a>
    <%
        }
    %>
    </td>
</tr>
<%
    }
    if(!hasData){
%>
<tr><td colspan="7" style="color:red;text-align:center;">No attendance records found for the selected filters.</td></tr>
<%
    }
    rs.close(); ps.close(); con.close();
%>
</table>

<%
    } catch(Exception e){
%>
<p style="color:red;text-align:center;">Error: <%= e.getMessage() %></p>
<%
    }
%>

<div class="des">
<a href="admin_dashboard.jsp">Back to Admin-Dashboard</a>
<div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
