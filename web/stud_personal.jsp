<%-- 
    Document   : stud_personal
    Created on : 02-Sep-2025, 12:04:28 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String studentRoll = (String) session.getAttribute("studentUser");
    if(studentRoll == null){
        response.sendRedirect("stud_login.jsp");
        return;
    }

    String studentName = "";
    String department = "";
    String email = "";
    String phone = "";
    String message = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

        // If form is submitted, update email & phone
        if(request.getParameter("update") != null){
            String newEmail = request.getParameter("email");
            String newPhone = request.getParameter("phone");
            PreparedStatement psUpdate = con.prepareStatement(
                "UPDATE student_faces SET email=?, phone=? WHERE student_id=?"
            );
            psUpdate.setString(1, newEmail);
            psUpdate.setString(2, newPhone);
            psUpdate.setString(3, studentRoll);
            int updated = psUpdate.executeUpdate();
            if(updated > 0) message = "Profile updated successfully!";
            psUpdate.close();
        }

        // Fetch student details
        PreparedStatement ps = con.prepareStatement(
            "SELECT student_name, department, email, phone FROM student_faces WHERE student_id=?"
        );
        ps.setString(1, studentRoll);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            studentName = rs.getString("student_name");
            department = rs.getString("department");
            email = rs.getString("email");
            phone = rs.getString("phone");
        }
        rs.close();
        ps.close();
        con.close();
    } catch(Exception e){
        message = "Error: " + e.getMessage();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Profile - Thiagarajar College</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
<style>
    * { margin:0; padding:0; box-sizing:border-box; }
    body { font-family:'Poppins', sans-serif; background:#f0f4f8; min-height:100vh; }
    header { background:#1565c0; color:#fff; padding:20px 40px; display:flex; align-items:center; justify-content:space-between; gap:15px; position:fixed; top:0; left:0; width:100%; z-index:10; box-shadow:0 2px 8px rgba(0,0,0,.2);}
    header img { height:60px; }
    header h1 { font-family:'Roboto Slab', serif; font-size:28px; }
    header .welcome { font-size:20px; font-weight:600; }
    .container { max-width:700px; margin:150px auto 80px; background:#fff; padding:30px; border-radius:12px; box-shadow:0 6px 20px rgba(0,0,0,0.1); }
    h2 { text-align:center; margin-bottom:30px; font-family:'Roboto Slab', serif; color:#1565c0; }
    table { width:100%; border-collapse:collapse; }
    td { padding:12px; vertical-align:middle; }
    input[type=text], input[type=email], input[type=tel] {
        width:100%; padding:8px; border-radius:5px; border:1px solid #ccc;
    }
    input[readonly] { background:#e0e0e0; }
    .btn { background:#1565c0; color:#fff; padding:10px 20px; border:none; border-radius:8px; font-weight:bold; cursor:pointer; margin-top:15px; transition:0.3s; }
    .btn:hover { background:#0d47a1; }
    .message { text-align:center; color:green; margin-bottom:15px; font-weight:600; }
    footer { background:#1565c0; color:#fff; text-align:center; padding:15px; font-size:14px; position:fixed; bottom:0; left:0; width:100%; box-shadow:0 -2px 8px rgba(0,0,0,.2); }
</style>
</head>
<body>

<header>
    <div style="display:flex; align-items:center; gap:15px;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Thiagarajar College - My Profile</h1>
    </div>
    <div class="welcome">Welcome, <%= studentName %>!</div>
</header>

<div class="container">
    <h2>My Profile</h2>

    <% if(!message.isEmpty()){ %>
        <div class="message"><%= message %></div>
    <% } %>

    <form method="post">
        <table>
            <tr>
                <td>Roll No:</td>
                <td><input type="text" name="student_id" value="<%= studentRoll %>" readonly></td>
            </tr>
            <tr>
                <td>Name:</td>
                <td><input type="text" name="student_name" value="<%= studentName %>" readonly></td>
            </tr>
            <tr>
                <td>Department:</td>
                <td><input type="text" name="department" value="<%= department %>" readonly></td>
            </tr>
            <tr>
                <td>Email:</td>
                <td><input type="email" name="email" value="<%= email %>" required></td>
            </tr>
            <tr>
                <td>Phone:</td>
                <td><input type="tel" name="phone" value="<%= phone %>" required></td>
            </tr>
        </table>
        <center><input type="submit" name="update" value="Update Profile" class="btn"></center>
    </form>
           
</div>
            <br>
 <div class="des" style="text-align:center; margin-bottom:15px;">
    <a href="stud_dashboard.jsp" style="text-decoration:none; color:#1565c0; font-weight:600; font-family:'Poppins',sans-serif;">Back to Student-Dashboard</a>
</div>
<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
