<%-- 
    Document   : home
    Created on : 16-Jul-2025, 12:06:58 am
    Author     : laksh
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Thiagarajar College – AI Attendance</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html, body {
            height: 100%;
            font-family: 'Poppins', sans-serif;
            color: #1e1e1e;
            background: url('images/bg.jpg') no-repeat center center fixed;
            background-size: cover;
            display: flex;
            flex-direction: column;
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
            justify-content: space-between;
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
        }

        header img {
            height: 60px;
            margin-right: 20px;
        }

        header h1 {
            font-family: 'Roboto Slab', serif;
            font-size: 30px;
            font-weight: 600;
            color: #ffffff;
        }

        /* Back to Home link in header */
        .back-home {
            font-size: 20px;
        }

        .back-home a {
            color: #ffffff;
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .back-home a:hover {
            color: #90caf9; /* lighter blue on hover */
        }

        .hero {
            text-align: center;
            padding: 40px 20px 20px;
        }

        .hero h2 {
            font-size: 26px;
            color: #0d47a1;
            margin-bottom: 10px;
        }

        .hero p {
            color: #444;
            font-size: 15px;
        }

        .container {
            display: flex;
            justify-content: center;
            flex-wrap: wrap;
            gap: 30px;
            padding: 30px 20px;
        }

        .card {
            background: #ffffff;
            border: 1px solid #e0e0e0;
            border-radius: 10px;
            padding: 25px 20px;
            width: 260px;
            text-align: center;
            box-shadow: 0 6px 12px rgba(0,0,0,0.08);
            transition: transform 0.3s ease;
        }

        .card:hover {
            transform: translateY(-6px);
            box-shadow: 0 10px 16px rgba(0,0,0,0.12);
        }

        .card img {
            width: 70px;
            height: 70px;
            margin-bottom: 15px;
        }

        .card h3 {
            font-size: 18px;
            color: #1565c0;
            margin-bottom: 8px;
        }

        .card p {
            font-size: 14px;
            color: #555;
        }

        .card a {
            display: inline-block;
            margin-top: 15px;
            background-color: #1565c0;
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 6px;
            font-weight: 600;
            transition: all 0.3s ease;
            box-shadow: 0 0 0 rgba(21, 101, 192, 0);
        }

        .card a:hover {
            background-color: #0d47a1;
            box-shadow: 0 0 15px rgba(21, 101, 192, 0.6);
        }

        footer {
            background-color: #1565c0;
            color: white;
            text-align: center;
            padding: 15px;
            font-size: 14px;
            margin-top: auto;
        }

        @media (max-width: 768px) {
            header {
                flex-direction: column;
                align-items: center;
            }

            header h1 {
                text-align: center;
                font-size: 22px;
                margin: 10px 0;
            }

            .container {
                gap: 20px;
            }

            .card {
                width: 90%;
            }

            .back-home {
                margin-top: 10px;
            }
        }
    </style>
</head>
<body>

<!-- Header -->
<header>
    <div style="display:flex; align-items:center;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'">
        <h1>Thiagarajar College – Attendance Portal</h1>
    </div>
    <div class="back-home">
        <a href="index.html">Back to Home</a>
    </div>
</header>

<!-- Hero Section -->
<div class="hero">
    <h2><b>Welcome to the Smart Attendance System</b></h2>
    <p>Secure AI-based Attendance using Face & ID Verification</p>
</div>

<!-- Portal Cards -->
<div class="container">
    <div class="card">
        <img src="https://cdn-icons-png.flaticon.com/512/1055/1055687.png" alt="Admin">
        <h3>Admin Panel</h3>
        <p>Manage students data</p>
        <a href="admin_login.jsp">Login</a>
    </div>

    <div class="card">
        <img src="https://cdn-icons-png.flaticon.com/512/3135/3135715.png" alt="Faculty">
        <h3>Faculty Portal</h3>
        <p>Review attendance reports</p>
        <a href="faculty_login.jsp">Login</a>
    </div>

    <div class="card">
        <img src="https://cdn-icons-png.flaticon.com/512/1999/1999625.png" alt="Student">
        <h3>Student Portal</h3>
        <p>Check your attendance</p>
        <a href="stud_login.jsp">Login</a>
    </div>
</div>

<!-- Footer -->
<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
