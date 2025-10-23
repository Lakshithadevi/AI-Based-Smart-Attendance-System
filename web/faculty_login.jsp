<%-- 
    Document   : faculty_login
    Created on : 28-Aug-2025, 9:26:49 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String message = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String dept = request.getParameter("dept");

        if(username != null && password != null && dept != null && !dept.isEmpty()){
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/attendance_db", "root", "laksh");

                PreparedStatement ps = con.prepareStatement(
                    "SELECT * FROM faculty WHERE username=? AND password=? AND department=?"
                );
                ps.setString(1, username);
                ps.setString(2, password);
                ps.setString(3, dept);

                ResultSet rs = ps.executeQuery();
                if(rs.next()){
                    session.setAttribute("facultyUser", username);
                    session.setAttribute("facultyDept", dept);
                    response.sendRedirect("faculty_dashboard.jsp");
                    return;
                } else {
                    message = "Invalid username, password, or department!";
                }

                rs.close(); ps.close(); con.close();
            } catch(Exception e){
                message = "Error: " + e.getMessage();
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
<title>Faculty Login - Thiagarajar College</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
        font-family: 'Poppins', sans-serif;
        background: url('images/bg.jpg') no-repeat center center fixed;
        background-size: cover;
        display: flex;
        flex-direction: column;
        min-height: 100vh;
        justify-content: center;
        align-items: center;
    }
    body::before {
        content: "";
        position: fixed;
        top: 0; left: 0;
        width: 100%; height: 100%;
        background-color: rgba(255, 255, 255, 0.88);
        z-index: -1;
    }
    header {
        background-color: #1565c0;
        color: white;
        padding: 20px 40px;
        display: flex;
        align-items: center;
        justify-content: flex-start;
        gap: 15px;
        box-shadow: 0 2px 8px rgba(0,0,0,0.2);
        width: 100%;
        position: fixed;
        top: 0; left: 0;
        z-index: 10;
    }
    header img { height: 60px; margin-right: 20px; }
    header h1 { font-family: 'Roboto Slab', serif; font-size: 30px; font-weight: 600; color: #ffffff; }

    .login-box {
        background: #fff;
        padding: 30px 25px;
        border-radius: 10px;
        box-shadow: 0 6px 18px rgba(0, 0, 0, 0.15);
        width: 320px;
        text-align: center;
        margin-top: 120px;
    }
    .login-box h2 { margin-bottom: 15px; color: #1565c0; font-family: 'Roboto Slab', serif; }

    input[type="text"], input[type="password"], select {
        width: 100%;
        padding: 12px;
        margin: 10px 0;
        border: 1px solid #ccc;
        border-radius: 6px;
        font-size: 14px;
    }
    input[type="submit"] {
        width: 100%;
        padding: 12px;
        background-color: #1565c0;
        color: white;
        border: none;
        border-radius: 6px;
        font-weight: 600;
        cursor: pointer;
        transition: background-color 0.3s ease;
    }
    input[type="submit"]:hover { background-color: #0d47a1; }

    .error-message { color: red; margin-top: 10px; font-size: 13px; }
    .footer-note { margin-top: 20px; font-size: 12px; color: #666; }

    footer {
        background-color: #1565c0;
        color: white;
        text-align: center;
        padding: 15px;
        font-size: 14px;
        margin-top: auto;
        display: flex;
        justify-content: center;
        align-items: center;
        width: 100%;
        position: fixed;
        bottom: 0; left: 0;
        box-shadow: 0 -2px 8px rgba(0,0,0,0.2);
    }
</style>
</head>
<body>
<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'">
    <h1>Thiagarajar College - Faculty Login</h1>
</header>

<div class="login-box">
    <h2>Faculty Login</h2>
    <form method="post">
        <input type="text" name="username" placeholder="Username" required />
        <input type="password" name="password" placeholder="Password" required />
        <select name="dept" required>
            <option value="">Select Department</option>
            <option value="CS">CS</option>
            <option value="IT">IT</option>
            <option value="BCA">BCA</option>
        </select>
        <input type="submit" value="Login" />
    </form>
    <div class="error-message"><%= message %></div>
    <div class="footer-note">Access restricted to authorized faculty members.</div>
</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>

