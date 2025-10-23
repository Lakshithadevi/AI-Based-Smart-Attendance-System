<%-- 
    Document   : attendance
    Created on : 01-Sep-2025, 12:24:25 pm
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

    String studentName = studentRoll;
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
        if(rs.next()){
            studentName = rs.getString("student_name");
        }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Dashboard - Thiagarajar College</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
<style>
    * { margin:0; padding:0; box-sizing:border-box; }
    body { font-family:'Poppins', sans-serif; background:#f0f4f8; min-height:100vh; }
    
    header { 
        background:#1565c0; color:#fff; padding:20px 40px; display:flex; align-items:center; justify-content:space-between; gap:15px;
        box-shadow:0 2px 8px rgba(0,0,0,.2); position:fixed; top:0; left:0; width:100%; z-index:10; 
    }
    header img { height:60px; }
    header h1 { font-family:'Roboto Slab', serif; font-size:28px; }
    header .welcome { font-size:20px; font-weight:600; }

    .intro {
        max-width:800px;
        margin:120px auto 40px;
        text-align:center;
        color:#1565c0;
    }
    .intro h2 { font-family:'Roboto Slab', serif; font-size:28px; margin-bottom:10px; }
    .intro p { font-size:16px; color:#444; }

    .container { max-width:1200px; margin:0 auto 80px; display:grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap:25px; padding:0 20px; }

    .card {
        background:#fff; border-radius:12px; padding:30px 20px;
        box-shadow:0 6px 20px rgba(0,0,0,0.1); text-align:center;
        transition: transform 0.3s, box-shadow 0.3s;
    }
    .card:hover { transform: translateY(-5px); box-shadow:0 12px 25px rgba(0,0,0,0.2); }
    .card i { font-size:50px; color:#1565c0; margin-bottom:15px; }
    .card h3 { font-size:20px; color:#1565c0; margin-bottom:15px; font-family:'Roboto Slab', serif; }
    .card a { display:inline-block; padding:10px 20px; background:#1565c0; color:#fff; border-radius:8px; text-decoration:none; font-weight:bold; transition:0.3s; }
    .card a:hover { background:#0d47a1; }

    .logout-card a { background:#c62828; }
    .logout-card a:hover { background:#a71d1d; }

    footer { background:#1565c0; color:#fff; text-align:center; padding:15px; font-size:14px; position:fixed; bottom:0; left:0; width:100%; box-shadow:0 -2px 8px rgba(0,0,0,.2); }
</style>
</head>
<body>

<header>
    <div style="display:flex; align-items:center; gap:15px;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Thiagarajar College - Student Dashboard</h1>
    </div>
</header><br>

<!-- Intro Section to fill space -->
<div class="intro">
    <h2>Hello, <%= studentName %>!</h2>
    <p>Use the options below to check attendance, view your profile, change password, or logout securely.</p>
</div><br>

<div class="container">

    <div class="card">
        <i class="fa-solid fa-calendar-check"></i>
        <h3>Attendance</h3>
        <p>Check your attendance status for all dates.</p>
        <br>
        <a href="student_attendance.jsp">View Attendance</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-user"></i>
        <h3>My Profile</h3>
        <p>View and update your personal details securely.</p><br>
        <a href="stud_personal.jsp?viewProfile=true">View Profile</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-key"></i>
        <h3>Change Password</h3>
        <p>Secure your account by changing your password.</p><br>
        <a href="change_password.jsp">Change Password</a>
    </div>

    <div class="card logout-card">
        <i class="fa-solid fa-right-from-bracket"></i>
        <h3>Logout</h3>
        <p>Sign out securely from your account.</p><br>
        <a href="adlogout.jsp" style="background:#c62828;">Logout</a>
    </div>

</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
