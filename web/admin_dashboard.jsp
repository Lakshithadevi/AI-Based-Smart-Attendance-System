<%-- 
    Document   : dashboard
    Created on : 20-Jul-2025, 7:54:33 pm
    Author     : laksh
--%>

<%@ page session="true" %>
<%
    String admin = (String) session.getAttribute("adminUser");
    if (admin == null || !admin.equals("admin")) {
        response.sendRedirect("admin_login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Admin Dashboard - Thiagarajar College</title>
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

    .container { max-width:1200px; margin:120px auto 80px; display:grid; grid-template-columns: repeat(3, 1fr); gap:25px; padding:0 20px; }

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

    /* Responsive: reduce to 2 or 1 column on smaller screens */
    @media(max-width:1024px){ .container { grid-template-columns: repeat(2, 1fr); } }
    @media(max-width:700px){ .container { grid-template-columns: 1fr; } }
</style>
</head>
<body>

<header>
    <div style="display:flex; align-items:center; gap:15px;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Thiagarajar College - Admin Dashboard</h1>
    </div>
    <div class="welcome">Welcome, <%= admin %>!</div>
</header><br>

<div class="container">

    <div class="card">
        <i class="fa-solid fa-user-graduate"></i>
        <h3>View Students</h3>
        <p>Check all student records and attendance details.</p><br>
        <a href="adstudents.jsp">View Students</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-calendar-check"></i>
        <h3>View Attendance</h3>
        <p>Monitor and manage student attendance records.</p><br>
        <a href="adattendance.jsp">View Attendance</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-chart-simple"></i>
        <h3>Headcount</h3>
        <p>Generate headcount and attendance reports.</p><br>
        <a href="adheadcount.jsp">Headcount</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-chalkboard-user"></i>
        <h3>Add Faculty</h3>
        <p>Register new faculty members to the system.</p><br>
        <a href="add_faculty.jsp">Add Faculty</a>
    </div>

    <div class="card">
        <i class="fa-solid fa-user-tie"></i>
        <h3>View Faculty</h3>
        <p>Manage and view all faculty members.</p><br>
        <a href="adfaculty.jsp">View Faculty</a>
    </div>

    <div class="card logout-card">
        <i class="fa-solid fa-right-from-bracket"></i>
        <h3>Logout</h3>
        <p>Sign out securely from your account.</p><br>
        <a href="adlogout.jsp" onclick="return confirm('Are you sure you want to logout?');">Logout</a>
    </div>

</div>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
