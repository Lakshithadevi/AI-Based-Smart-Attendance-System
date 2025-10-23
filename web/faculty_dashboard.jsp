<%-- 
    Document   : faculty_dashboard
    Created on : 02-Sep-2025, 11:45:18 pm
    Author     : laksh
--%>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    // Get logged-in faculty info
    String facultyUser = (String) session.getAttribute("facultyUser");
    String facultyDept = (String) session.getAttribute("facultyDept");
    if(facultyUser == null || facultyDept == null){
        response.sendRedirect("faculty_login.jsp");
        return;
    }

    String facultyName = facultyUser; // default to username
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/attendance_db","root","laksh"
        );
        PreparedStatement ps = con.prepareStatement(
            "SELECT faculty_name FROM faculty WHERE username=?"
        );
        ps.setString(1, facultyUser);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            facultyName = rs.getString("faculty_name");
        }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){ }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Faculty Dashboard - Thiagarajar College</title>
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

    /* Make only the Logout button red */
    .logout-btn { background:#d32f2f !important; }
    .logout-btn:hover { background:#b71c1c !important; }

    footer { background:#1565c0; color:#fff; text-align:center; padding:15px; font-size:14px; position:fixed; bottom:0; left:0; width:100%; box-shadow:0 -2px 8px rgba(0,0,0,.2); }
</style>
</head>
<body>

<header>
    <div style="display:flex; align-items:center; gap:15px;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Thiagarajar College - Faculty Dashboard</h1>
    </div>
</header><br>

<div class="intro">
    <h2>Hello, <%= facultyName %>!</h2>
    <p>Manage attendance, view student records, and account settings below.</p>
</div><br>

<div class="container">

    <div class="card">
        <i class="fa-solid fa-calendar-check"></i>
        <h3>Attendance</h3>
        <p>Mark and view attendance for your department.</p><br>
        <a href="faculty_attendance.jsp">Go to Attendance</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-users"></i>
        <h3>Student Records</h3>
        <p>View students of your dept & their details.</p><br>
        <a href="faculty_students.jsp">View Students</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-key"></i>
        <h3>Change Password</h3>
        <p>Update your account password securely.</p><br>
        <a href="changepass.jsp">Change Password</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-right-from-bracket"></i>
        <h3>Logout</h3>
        <p>Logout from your faculty account safely.</p><br>
        <a href="home.jsp" class="logout-btn">Logout</a>
    </div>

</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>

