<%-- 
    Document   : stud_login
    Created on : 01-Sep-2025, 11:49:41 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String message = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String rollNo = request.getParameter("rollNo");
        String password = request.getParameter("password");

        if (rollNo != null && password != null && !rollNo.isEmpty() && !password.isEmpty()) {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/attendance_db", "root", "laksh");

                // Validate login credentials
                PreparedStatement ps = con.prepareStatement(
                        "SELECT * FROM student_faces WHERE student_id=? AND password=?"
                );
                ps.setString(1, rollNo);
                ps.setString(2, password);

                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    session.setAttribute("studentUser", rollNo);
                    response.sendRedirect("stud_dashboard.jsp");
                    return;
                } else {
                    message = "Invalid Roll No or Password!";
                }

                rs.close();
                ps.close();
                con.close();
            } catch (Exception e) {
                message = "Error: " + e.getMessage();
            }
        } else {
            message = "Please enter Roll No and Password!";
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Login - Thiagarajar College</title>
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

    input[type="text"], input[type="password"] {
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
    <h1>Thiagarajar College - Student Login</h1>
</header>

<div class="login-box">
    <h2>Student Login</h2>
    <form method="post">
        <input type="text" name="rollNo" placeholder="Roll No" required />
        <input type="password" name="password" placeholder="Password" required />
        <input type="submit" value="Login" />
    </form>
    <div class="error-message"><%= message %></div>
    <div class="footer-note">Default password is <b>stud***</b>. Change after first login.</div>
</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>
