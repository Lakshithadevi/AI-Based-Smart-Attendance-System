<%-- 
    Document   : faculty_attendance
    Created on : 28-Aug-2025, 12:48:00 pm
    Author     : laksh
--%>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    // Logged-in faculty info
    String facultyUser = (String) session.getAttribute("facultyUser");
    String facultyDept = (String) session.getAttribute("facultyDept");
    if(facultyUser == null || facultyDept == null){
        response.sendRedirect("faculty_login.jsp");
        return;
    }

    // Fetch full faculty name
    String facultyName = facultyUser;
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
        if(rs.next()){ facultyName = rs.getString("faculty_name"); }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){}

    // Search parameters
    String searchDate = request.getParameter("searchDate");
    String searchYear = request.getParameter("searchYear");
    String searchName = request.getParameter("searchName");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Faculty Dashboard - Thiagarajar College</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
<style>
    *{margin:0; padding:0; box-sizing:border-box;}
    body {
    font-family: 'Poppins', sans-serif;
    background: white;
    display: flex;
    flex-direction: column;
    min-height: 100vh; /* ensures body fills viewport */
    margin: 0;
}
    header{background:#1565c0;color:#fff;padding:20px 40px;display:flex;align-items:center;justify-content:space-between;position:fixed;top:0;width:100%;box-shadow:0 2px 8px rgba(0,0,0,.2);z-index:10;}
    header img{height:60px;}
    header h1{font-family:'Roboto Slab', serif;font-size:28px;}
    header .welcome{font-size:18px;font-weight:600;}

   main {
    margin-top: 140px; /* space for fixed header */
    width: 90%;
    max-width: 1000px;
    margin-left: auto;
    margin-right: auto;
    flex: 1; /* main grows to fill available space */
}
    h2{color:#1565c0;text-align:center;margin-bottom:20px;font-family:'Roboto Slab', serif;}

    .search-box{text-align:center;margin-bottom:25px;}
    input[type="submit"], input[type="text"], input[type="date"], select{padding:8px 12px;margin-right:5px;border-radius:5px;border:1px solid #aaa;font-weight:600;cursor:pointer;}
    input[type="submit"]:hover{background:#0d47a1;color:white;border:none;}

    .cards-container{display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:25px;margin-bottom:30px;}
    .card{background:#fff;border-radius:12px;padding:30px 20px;box-shadow:0 6px 20px rgba(0,0,0,0.1);text-align:center;transition:transform 0.3s,box-shadow 0.3s;}
    .card:hover{transform:translateY(-5px);box-shadow:0 12px 25px rgba(0,0,0,0.2);}
    .card i{font-size:50px;color:#1565c0;margin-bottom:15px;}
    .card h3{font-size:20px;color:#1565c0;margin-bottom:10px;font-family:'Roboto Slab', serif;}
    .card p{font-size:16px;color:#555;margin-bottom:10px;font-weight:600;}

    table{border-collapse:collapse;width:100%;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 5px 15px rgba(0,0,0,0.1);}
    th,td{padding:12px;text-align:center;border-bottom:1px solid #ddd;}
    th{background:#1565c0;color:white;font-family:'Roboto Slab', serif;}
    tr:hover{background:#f1f1f1;}
    .absent{background:#ffe6e6;}

    footer {
    background: #1565c0;
    color: white;
    text-align: center;
    padding: 15px;
    font-size: 14px;
    width: 100%;
    box-shadow: 0 -2px 8px rgba(0,0,0,.2);
    margin-top: auto; /* push footer down if main is short */
}
</style>
</head>
<body>

<header>
    <div style="display:flex; align-items:center; gap:15px;">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Faculty Dashboard - <%=facultyDept%> Dept</h1>
    </div>
    <div class="welcome">Welcome, <b><%= facultyName %></b></div>
</header>

<main>
<h2>Attendance Overview</h2>

<div class="search-box">
    <form method="get">
        <input type="text" name="searchName" placeholder="Student Name" value="<%= (searchName!=null)?searchName:"" %>"/>
        <select name="searchYear">
            <option value="">-- Year --</option>
            <option value="1" <%= "1".equals(searchYear)?"selected":"" %>>1</option>
            <option value="2" <%= "2".equals(searchYear)?"selected":"" %>>2</option>
            <option value="3" <%= "3".equals(searchYear)?"selected":"" %>>3</option>
        </select>
        <input type="date" name="searchDate" value="<%= (searchDate!=null)?searchDate:"" %>"/>
        <input type="submit" value="Search"/>
    </form>
</div>

<%
    int totalStudents=0, totalPresent=0, totalAbsent=0;
    java.util.List<String[]> studentRows = new java.util.ArrayList<>();
    try{
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

        // Get students of department/year/name
        String stuQuery = "SELECT student_id, student_name, year FROM student_faces WHERE department=?";
        if(searchYear != null && !searchYear.trim().isEmpty()) stuQuery += " AND year=?";
        if(searchName != null && !searchName.trim().isEmpty()) stuQuery += " AND student_name LIKE ?";
        PreparedStatement psStu = con.prepareStatement(stuQuery);
        int idx=1;
        psStu.setString(idx++, facultyDept);
        if(searchYear != null && !searchYear.trim().isEmpty()) psStu.setInt(idx++, Integer.parseInt(searchYear));
        if(searchName != null && !searchName.trim().isEmpty()) psStu.setString(idx++, "%" + searchName + "%");
        ResultSet rsStu = psStu.executeQuery();

        java.sql.Date searchSqlDate = (searchDate!=null && !searchDate.isEmpty()) ? java.sql.Date.valueOf(searchDate) : null;

        while(rsStu.next()){
            String sid = rsStu.getString("student_id");
            String sname = rsStu.getString("student_name");
            int syear = rsStu.getInt("year");
            String status="Absent";
            java.sql.Date attDate = searchSqlDate;

            if(searchSqlDate != null){
                PreparedStatement psAtt = con.prepareStatement(
                    "SELECT status FROM attendance WHERE student_id=? AND attendance_date=?"
                );
                psAtt.setString(1, sid);
                psAtt.setDate(2, searchSqlDate);
                ResultSet rsAtt = psAtt.executeQuery();
                if(rsAtt.next()){
                    status = rsAtt.getString("status");
                }
                rsAtt.close(); psAtt.close();
            }

            totalStudents++;
            if("Present".equalsIgnoreCase(status)) totalPresent++;
            else totalAbsent++;

            studentRows.add(new String[]{sid,sname,String.valueOf(syear), (attDate!=null)?attDate.toString():"",status});
        }
        rsStu.close(); psStu.close(); con.close();
    }catch(Exception e){
%>
<p style="color:red;text-align:center;">Error: <%= e.getMessage() %></p>
<%
    }
%>

<!-- Stats Cards -->
<div class="cards-container">
    <div class="card">
        <i class="fa-solid fa-users"></i>
        <h3>Total Students</h3>
        <p><%= totalStudents %></p>
    </div>
    <div class="card">
        <i class="fa-solid fa-user-check"></i>
        <h3>Present Today</h3>
        <p><%= totalPresent %></p>
    </div>
    <div class="card">
        <i class="fa-solid fa-user-xmark"></i>
        <h3>Absent Today</h3>
        <p><%= totalAbsent %></p>
    </div>
</div>

<!-- Attendance Table -->
<table>
<tr>
    <th>Student ID</th>
    <th>Name</th>
    <th>Year</th>
    <th>Date</th>
    <th>Status</th>
</tr>
<%
    for(String[] row : studentRows){
%>
<tr class="<%= "Absent".equalsIgnoreCase(row[4])?"absent":"" %>">
    <td><%= row[0] %></td>
    <td><%= row[1] %></td>
    <td><%= row[2] %></td>
    <td><%= row[3] %></td>
    <td><%= row[4] %></td>
</tr>
<%
    }
%>
</table>

</main>
<br><br>

<div class="des" style="text-align:center; margin-bottom:15px;">
    <a href="faculty_dashboard.jsp" style="text-decoration:none; color:#1565c0; font-weight:600; font-family:'Poppins',sans-serif;">Back to Faculty-Dashboard</a>
</div>
<footer>
&copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
