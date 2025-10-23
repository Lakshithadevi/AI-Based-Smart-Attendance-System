<%-- 
    Document   : adstudents
    Created on : 20-Jul-2025, 7:56:29 pm
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%

    String keyword = request.getParameter("search");
    String searchDept = request.getParameter("searchDept");
    String searchYear = request.getParameter("searchYear");
    String editId = request.getParameter("editId");
    String deleteId = request.getParameter("deleteId");
    String updateName = request.getParameter("updateName");
    String updateDept = request.getParameter("updateDept");
    String updateYear = request.getParameter("updateYear");
    String updatePassword = request.getParameter("updatePassword");
    String updateEmail = request.getParameter("updateEmail"); 
    String updatePhone = request.getParameter("updatePhone"); 

    int rowCount = 0;
    String message = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db", "root", "laksh");

        // Delete student and their attendance
        if(deleteId != null && !deleteId.trim().isEmpty()){
            PreparedStatement psAtt = con.prepareStatement("DELETE FROM attendance WHERE student_id=?");
            psAtt.setString(1, deleteId);
            psAtt.executeUpdate();
            psAtt.close();

            PreparedStatement psDelete = con.prepareStatement("DELETE FROM student_faces WHERE student_id=?");
            psDelete.setString(1, deleteId);
            int d = psDelete.executeUpdate();
            if(d > 0) message = "Student and their attendance records deleted successfully!";
            psDelete.close();
        }

        // Update student
        if(editId != null && updateName != null && updateDept != null && updateYear != null && updatePassword != null){
            PreparedStatement psUpdate = con.prepareStatement(
                "UPDATE student_faces SET student_name=?, department=?, year=?, password=?, email=?, phone=? WHERE student_id=?"
            );
            psUpdate.setString(1, updateName);
            psUpdate.setString(2, updateDept);
            psUpdate.setInt(3, Integer.parseInt(updateYear));
            psUpdate.setString(4, updatePassword);
            psUpdate.setString(5, updateEmail);
            psUpdate.setString(6, updatePhone);
            psUpdate.setString(7, editId);
            int u = psUpdate.executeUpdate();
            if(u > 0) message = "Student updated successfully!";
            psUpdate.close();
        }

        // Query students with search filters
        String query = "SELECT * FROM student_faces WHERE 1=1";

        if (keyword != null && !keyword.trim().isEmpty()) {
            query += " AND (student_id LIKE ? OR student_name LIKE ?)";
        }
        if (searchDept != null && !searchDept.trim().isEmpty()) {
            query += " AND department=?";
        }
        if (searchYear != null && !searchYear.trim().isEmpty()) {
            query += " AND year=?";
        }

        PreparedStatement ps = con.prepareStatement(query);

        int paramIndex = 1;
        if (keyword != null && !keyword.trim().isEmpty()) {
            ps.setString(paramIndex++, "%" + keyword + "%");
            ps.setString(paramIndex++, "%" + keyword + "%");
        }
        if (searchDept != null && !searchDept.trim().isEmpty()) {
            ps.setString(paramIndex++, searchDept);
        }
        if (searchYear != null && !searchYear.trim().isEmpty()) {
            ps.setInt(paramIndex++, Integer.parseInt(searchYear));
        }

        ResultSet rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>
    <title>Registered Students - Thiagarajar College</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet" />
    <style>
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family: 'Poppins', sans-serif; background-color:#f9f9f9; padding:100px 20px 60px 20px; }
        header { background-color:#1565c0; color:white; padding:20px 40px; display:flex; align-items:center; gap:15px; position:fixed; top:0; left:0; width:100%; z-index:100; box-shadow:0 2px 8px rgba(0,0,0,0.2); }
        header img { height:60px; }
        header h1 { font-family: 'Roboto Slab', serif; font-size:26px; }
        h2 { text-align:center; margin-bottom:10px; color:#1565c0; font-family:'Roboto Slab', serif; }
        .search-box { text-align:center; margin-bottom:20px; }
        .search-box input[type="text"], .search-box select { padding:10px; margin-right:5px; border:1px solid #aaa; border-radius:5px; font-size:14px; }
        .search-box input[type="submit"] { padding:10px 20px; background-color:#1565c0; color:white; border:none; font-weight:bold; border-radius:5px; margin-left:10px; cursor:pointer; }
        .search-box input[type="submit"]:hover { background-color:#0d47a1; }
        table { border-collapse:collapse; width:95%; margin:auto; }
        th, td { border:1px solid #ccc; padding:10px; text-align:center; }
        th { background:#1565c0; color:white; }
        .action-btn { padding:5px 10px; border-radius:5px; color:white; text-decoration:none; margin:0 3px; }
        .edit-btn { background:#1565c0; }
        .delete-btn { background:#c62828; }
        .update-btn { background:#2e7d32; padding:5px 8px; border:none; cursor:pointer; border-radius:4px; color:white; }
        .note { text-align:center; margin-top:10px; font-size:13px; color:#555; }
        footer { background-color:#1565c0; color:white; text-align:center; padding:15px; font-size:14px; position:fixed; bottom:0; width:100%; box-shadow:0 -2px 8px rgba(0,0,0,0.2); }
        input[type=text], select { padding:5px; width:120px; }
        .des { display: block; text-align: center; margin-top: 30px; }
        .des a { text-decoration: none; color: #1565c0; font-weight: 600; font-family: 'Poppins', sans-serif; }
    </style>
</head>
<body>
<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'" />
    <h1>Thiagarajar College - Student Management</h1>
</header> <br>
<h2>Registered Students</h2><br>

<div class="search-box">
    <form method="get">
        <input type="text" name="search" value="<%= (keyword != null) ? keyword : "" %>" placeholder="Search by ID or Name" />

        <select name="searchDept">
            <option value="">All Departments</option>
            <option value="CS" <%= "CS".equals(searchDept) ? "selected" : "" %>>CS</option>
            <option value="IT" <%= "IT".equals(searchDept) ? "selected" : "" %>>IT</option>
            <option value="BCA" <%= "BCA".equals(searchDept) ? "selected" : "" %>>BCA</option>
        </select>

        <select name="searchYear">
            <option value="">All Years</option>
            <option value="1" <%= "1".equals(searchYear) ? "selected" : "" %>>1</option>
            <option value="2" <%= "2".equals(searchYear) ? "selected" : "" %>>2</option>
            <option value="3" <%= "3".equals(searchYear) ? "selected" : "" %>>3</option>
        </select>

        <input type="submit" value="Search" />
    </form>
</div>

<div style="text-align:center; color:green;"><%= message %></div>

<table>
    <tr>
        <th>Student ID</th>
        <th>Name</th>
        <th>Department</th>
        <th>Year</th>
        <th>Password</th>
        <th>Email</th>
        <th>Phone</th>
        <th>Actions</th>
    </tr>
<%
        while (rs.next()) {
            rowCount++;
            String sid = rs.getString("student_id");
            String sname = rs.getString("student_name");
            String dept = rs.getString("department");
            int year = rs.getInt("year");
            String password = rs.getString("password");
            String email = rs.getString("email");
            String phone = rs.getString("phone");
%>
    <tr>
    <%
        if(editId != null && editId.equals(sid)) {
    %>
        <form method="get">
            <td><%= sid %></td>
            <td><input type="text" name="updateName" value="<%= sname %>"/></td>
            <td>
                <select name="updateDept">
                    <option value="CS" <%= "CS".equals(dept) ? "selected" : "" %>>CS</option>
                    <option value="IT" <%= "IT".equals(dept) ? "selected" : "" %>>IT</option>
                    <option value="BCA" <%= "BCA".equals(dept) ? "selected" : "" %>>BCA</option>
                </select>
            </td>
            <td>
                <select name="updateYear">
                    <option value="1" <%= (year==1)?"selected":"" %>>1</option>
                    <option value="2" <%= (year==2)?"selected":"" %>>2</option>
                    <option value="3" <%= (year==3)?"selected":"" %>>3</option>
                </select>
            </td>
            <td><input type="text" name="updatePassword" value="<%= password %>" /></td>
            <td><input type="text" name="updateEmail" value="<%= email %>" /></td>
            <td><input type="text" name="updatePhone" value="<%= phone %>" /></td>
            <td>
                <input type="hidden" name="editId" value="<%= sid %>"/>
                <input type="submit" value="Update" class="update-btn"/>
                <a href="adstudents.jsp" class="action-btn edit-btn">Cancel</a>
            </td>
        </form>
    <%
        } else {
    %>
        <td><%= sid %></td>
        <td><%= sname %></td>
        <td><%= dept %></td>
        <td><%= year %></td>
        <td><%= password %></td>
        <td><%= email %></td>
        <td><%= phone %></td>
        <td>
            <a href="adstudents.jsp?editId=<%= sid %>" class="action-btn edit-btn">Edit</a>
            <a href="adstudents.jsp?deleteId=<%= sid %>" onclick="return confirm('Are you sure you want to delete this student?');" class="action-btn delete-btn">Delete</a>
        </td>
    <%
        }
    %>
    </tr>
<%
        }
        if(rowCount==0){
%>
    <tr><td colspan="8" style="text-align:center;">No students found.</td></tr>
<%
        }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){
%>
    <tr><td colspan="8" style="text-align:center;color:red;">Error: <%= e.getMessage() %></td></tr>
<%
    }
%>
</table>

<div class="note">
    Total Students: <%= rowCount %>
</div>

<div class="des">
<a href="admin_dashboard.jsp">Back to Admin-Dashboard</a>
<div>
<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>
