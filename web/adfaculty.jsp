<%-- 
    Document   : admin_faculty
    Created on : 28-Aug-2025, 9:48:32 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    // Admin session check
    String adminUser = (String) session.getAttribute("adminUser");
    if (adminUser == null || !adminUser.equals("admin")) {
        response.sendRedirect("admin_login.jsp");
        return;
    }

    String keyword = request.getParameter("search");
    String action = request.getParameter("action");
    String editId = request.getParameter("id");
    String delId = request.getParameter("deleteId");
    String updateName = request.getParameter("updatename");
    String updateUser = request.getParameter("updateusername");
    String updateDept = request.getParameter("updatedept");
    String message = "";
    String messageClass = "success"; // default green

    int rowCount = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

        // Delete faculty
        if(delId != null && !delId.isEmpty()){
            try {
                PreparedStatement psdel = con.prepareStatement("DELETE FROM faculty WHERE username=?");
                psdel.setString(1, delId);
                int deleted = psdel.executeUpdate();
                psdel.close();
                if(deleted > 0) {
                    message = "Faculty deleted successfully!";
                } else {
                    message = "No faculty found with given username.";
                    messageClass = "error";
                }
            } catch(Exception ex){
                message = "Error deleting faculty: " + ex.getMessage();
                messageClass = "error";
            }
        }

        // Update faculty
        if("update".equals(action) && updateName != null && updateUser != null && updateDept != null){
            PreparedStatement psup = con.prepareStatement(
                "UPDATE faculty SET name=?, department=? WHERE username=?"
            );
            psup.setString(1, updateName);
            psup.setString(2, updateDept);
            psup.setString(3, updateUser);
            int updated = psup.executeUpdate();
            psup.close();
            if(updated > 0) {
                message = "Faculty updated successfully!";
            } else {
                message = "Faculty not found.";
                messageClass = "error";
            }
        }

        con.close();
    } catch(Exception e){ 
        message = "Error: " + e.getMessage(); 
        messageClass = "error";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Manage Faculty - Thiagarajar College</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet"/>
<style>
    * { margin:0; padding:0; box-sizing:border-box; }
    body { font-family:'Poppins', sans-serif; background:#f9f9f9; min-height:100vh; display:flex; flex-direction:column; }
    header { background:#1565c0; color:white; padding:20px 40px; display:flex; align-items:center; justify-content: space-between; position: fixed; top:0; left:0; width:100%; z-index:100; box-shadow:0 2px 8px rgba(0,0,0,0.2);}
    header img { height:60px; }
    header h1 { font-family:'Roboto Slab', serif; font-size:26px; flex:1; }
    main { margin-top:140px; width:90%; max-width:1000px; margin-left:auto; margin-right:auto; }
    h2 { text-align:center; color:#1565c0; font-family:'Roboto Slab', serif; margin-bottom:15px;}
    .search-box { text-align:center; margin-bottom:20px; }
    .search-box input[type="text"] { padding:10px; width:200px; border:1px solid #aaa; border-radius:5px; font-size:14px; margin-right:5px; }
    .search-box input[type="submit"] { padding:10px 20px; background-color:#1565c0; color:white; border:none; font-weight:bold; border-radius:5px; cursor:pointer; }
    .search-box input[type="submit"]:hover { background-color:#0d47a1; }
    table { border-collapse:collapse; width:100%; background:white; border-radius:8px; overflow:hidden; box-shadow:0 5px 15px rgba(0,0,0,0.1);}
    th, td { padding:12px; text-align:center; border-bottom:1px solid #ddd; }
    th { background:#1565c0; color:white; font-family:'Roboto Slab', serif; }
    tr:hover { background:#f1f1f1; }
    .action-btn { padding:5px 10px; border:none; border-radius:5px; cursor:pointer; font-weight:600; margin:2px; text-decoration:none; display:inline-block;}
    .edit-btn { background:#ffc107; color:white; }
    .edit-btn:hover { background:#e0a800; }
    .delete-btn { background:#dc3545; color:white; }
    .delete-btn:hover { background:#c82333; }
    .save-btn { background:#28a745; color:white; }
    .save-btn:hover { background:#218838; }
    .note { text-align:center; margin-top:15px; font-size:14px; color:#555; }
    .message.success { text-align:center; margin-bottom:15px; font-size:14px; color:green; }
    .message.error { text-align:center; margin-bottom:15px; font-size:14px; color:red; }
    a.back-link { display:block; text-align:center; margin-top:30px; text-decoration:none; color:#1565c0; font-weight:600; }
    footer { background-color: #1565c0; color:white; text-align:center; padding:15px; font-size:14px; margin-top:auto;}
</style>
</head>
<body>
<header>
    <div style="display:flex; align-items:center; gap:15px;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Thiagarajar College - Faculty Management</h1>
    </div>
</header>

<main>
    <div class="message <%=messageClass%>"><%= message %></div>

    <div class="search-box">
        <form method="get">
            <input type="text" name="search" value="<%= (keyword != null)?keyword:"" %>" placeholder="Search by username or name"/>
            <input type="submit" value="Search"/>
        </form>
    </div>

    <table>
        <tr>
            <th>Username</th>
            <th>Name</th>
            <th>Department</th>
            <th>Password</th>
            <th>Actions</th>
        </tr>
<%
    rowCount = 0;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

        String query = "SELECT username, name, department, password FROM faculty";
        if(keyword != null && !keyword.trim().isEmpty()){
            query += " WHERE username LIKE ? OR name LIKE ?";
        }
        PreparedStatement ps = con.prepareStatement(query);
        if(keyword != null && !keyword.trim().isEmpty()){
            ps.setString(1, "%" + keyword + "%");
            ps.setString(2, "%" + keyword + "%");
        }
        ResultSet rs = ps.executeQuery();
        while(rs.next()){ rowCount++;
            String uname = rs.getString("username");
            String name = rs.getString("name");
            String dept = rs.getString("department");
            String pass = rs.getString("password");
%>
<tr>
<%
    if("edit".equals(action) && editId != null && editId.equals(uname)){
%>
    <form method="post">
        <td><input type="text" name="updateusername" value="<%=uname%>" readonly/></td>
        <td><input type="text" name="updatename" value="<%=name%>" required/></td>
        <td>
            <select name="updatedept" required>
                <option value="CS" <%= "CS".equals(dept)?"selected":"" %>>CS</option>
                <option value="IT" <%= "IT".equals(dept)?"selected":"" %>>IT</option>
                <option value="BCA" <%= "BCA".equals(dept)?"selected":"" %>>BCA</option>
            </select>
        </td>
        <td><%=pass%></td>
        <td>
            <input type="hidden" name="action" value="update"/>
            <input type="submit" class="action-btn save-btn" value="Save"/>
            <a href="adfaculty.jsp" class="action-btn delete-btn">Cancel</a>
        </td>
    </form>
<%
    } else {
%>
    <td><%=uname%></td>
    <td><%=name%></td>
    <td><%=dept%></td>
    <td><%=pass%></td>
    <td>
        <a href="adfaculty.jsp?action=edit&id=<%=uname%>" class="action-btn edit-btn">Edit</a>
        <a href="adfaculty.jsp?deleteId=<%=uname%>" class="action-btn delete-btn" onclick="return confirm('Delete this faculty?');">Delete</a>
    </td>
<%
    }
%>
</tr>
<%
        }
        if(rowCount==0){
%>
<tr><td colspan="5">No faculty records found.</td></tr>
<%
        }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){
%>
<tr><td colspan="5">Error: <%= e.getMessage() %></td></tr>
<%
    }
%>
    </table>
    <div class="note">Total Records: <%= rowCount %></div>
</main>
<a href="admin_dashboard.jsp" class="back-link">Back to Admin-Dashboard</a><br>
<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>
