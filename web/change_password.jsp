<%-- 
    Document   : change_password
    Created on : 02-Sep-2025, 11:19:18 pm
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    // Check if student is logged in
    String studentRoll = (String) session.getAttribute("studentUser");
    if(studentRoll == null){
        response.sendRedirect("stud_login.jsp");
        return;
    }

    String studentName = studentRoll; // fallback
    String message = "";

    // Get student name from DB for header
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/attendance_db","root","laksh"
        );
        PreparedStatement ps = con.prepareStatement(
            "SELECT student_name FROM student_faces WHERE student_id=?"
        );
        ps.setString(1, studentRoll);
        ResultSet rs = ps.executeQuery();
        if(rs.next()) studentName = rs.getString("student_name");
        rs.close(); ps.close(); con.close();
    } catch(Exception e){}

    if("POST".equalsIgnoreCase(request.getMethod())){
        String currentPass = request.getParameter("currentpass");
        String newPass = request.getParameter("newpass");
        String confirmPass = request.getParameter("confirmpass");

        if(currentPass != null && newPass != null && confirmPass != null 
           && !currentPass.isEmpty() && !newPass.isEmpty() && !confirmPass.isEmpty()){

            if(!newPass.equals(confirmPass)){
                message = "New Password and Confirm Password do not match!";
            } else {
                try{
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/attendance_db", "root", "laksh");

                    PreparedStatement ps = con.prepareStatement(
                        "SELECT password FROM student_faces WHERE student_id=?"
                    );
                    ps.setString(1, studentRoll);
                    ResultSet rs = ps.executeQuery();
                    if(rs.next()){
                        String dbPass = rs.getString("password");
                        if(!dbPass.equals(currentPass)){
                            message = "Current password is incorrect!";
                        } else {
                            PreparedStatement psUpdate = con.prepareStatement(
                                "UPDATE student_faces SET password=? WHERE student_id=?"
                            );
                            psUpdate.setString(1, newPass);
                            psUpdate.setString(2, studentRoll);
                            int updated = psUpdate.executeUpdate();
                            if(updated > 0){
                                message = "Password changed successfully!";
                            } else {
                                message = "Failed to change password!";
                            }
                            psUpdate.close();
                        }
                    }
                    rs.close(); ps.close(); con.close();
                }catch(Exception e){
                    message = "Error: " + e.getMessage();
                }
            }
        } else {
            message = "Please fill all fields!";
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Change Password - Student Portal</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<style>
    * { margin:0; padding:0; box-sizing:border-box; }
    body {
        font-family:'Poppins', sans-serif;
        background: url('images/bg.jpg') no-repeat center center fixed;
        background-size: cover;
        display:flex;
        flex-direction:column;
        min-height:100vh;
        justify-content:center;
        align-items:center;
    }
    body::before {
        content:"";
        position:fixed;
        top:0; left:0;
        width:100%; height:100%;
        background-color: rgba(255,255,255,0.88);
        z-index:-1;
    }
    header {
        background-color:#1565c0;
        color:white;
        padding:20px 40px;
        display:flex;
        align-items:center;
        justify-content:flex-start;
        gap:15px;
        box-shadow:0 2px 8px rgba(0,0,0,0.2);
        width:100%;
        position:fixed;
        top:0; left:0;
        z-index:10;
    }
    header img { height:60px; margin-right:20px; }
    header h1 { font-family:'Roboto Slab', serif; font-size:30px; font-weight:600; color:#ffffff; }

    .change-box {
        background:#fff;
        padding:30px 25px;
        border-radius:10px;
        box-shadow:0 6px 18px rgba(0,0,0,0.15);
        width:320px;
        text-align:center;
        margin-top:120px;
    }
    .change-box h2 { margin-bottom:15px; color:#1565c0; font-family:'Roboto Slab', serif; }

    input[type="password"] {
        width:100%;
        padding:12px;
        margin:10px 0;
        border:1px solid #ccc;
        border-radius:6px;
        font-size:14px;
    }
    input[type="submit"] {
        width:100%;
        padding:12px;
        background-color:#1565c0;
        color:white;
        border:none;
        border-radius:6px;
        font-weight:600;
        cursor:pointer;
        transition: background-color 0.3s ease;
    }
    input[type="submit"]:hover { background-color:#0d47a1; }

    .error-message { color:red; margin-top:10px; font-size:13px; }
    .success-message { color:green; margin-top:10px; font-size:13px; }

    a.back-link {
        display:block;
        margin-top:15px;
        font-weight:600;
        color:#1565c0;
        text-decoration:none;
    }
    a.back-link:hover { text-decoration:underline; }

    footer {
        background-color:#1565c0;
        color:white;
        text-align:center;
        padding:15px;
        font-size:14px;
        margin-top:auto;
        display:flex;
        justify-content:center;
        align-items:center;
        width:100%;
        position:fixed;
        bottom:0; left:0;
        box-shadow:0 -2px 8px rgba(0,0,0,0.2);
    }
</style>
</head>
<body>
<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'">
    <h1>Thiagarajar College - Student Portal</h1>
</header>

<div class="change-box">
    <h2>Change Password</h2>
    <form method="post">
        <input type="password" name="currentpass" placeholder="Current Password" required />
        <input type="password" name="newpass" placeholder="New Password" required />
        <input type="password" name="confirmpass" placeholder="Confirm New Password" required />
        <input type="submit" value="Update Password" />
    </form>

    <div class="<%= message.contains("successfully") ? "success-message":"error-message" %>"><%= message %></div>
    <a href="stud_dashboard.jsp" class="back-link">Back to Dashboard</a>
</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>
