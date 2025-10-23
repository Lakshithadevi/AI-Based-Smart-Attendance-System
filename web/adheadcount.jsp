<%-- 
    Document   : adheadcount
    Created on : 28-Aug-2025, 9:05:21 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String selectedDate = request.getParameter("searchDate");
    int rowCount = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Headcount - Thiagarajar College</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet" />
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #f9f9f9;
            padding: 100px 20px 60px 20px;
        }

        header {
            background-color: #1565c0;
            color: white;
            padding: 20px 40px;
            display: flex;
            align-items: center;
            gap: 15px;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            z-index: 100;
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
        }

        header img { height: 60px; }
        header h1 { font-family: 'Roboto Slab', serif; font-size: 26px; }

        h2 {
            text-align: center;
            margin-bottom: 20px;
            color: #1565c0;
            font-family: 'Roboto Slab', serif;
        }

        form {
            text-align: center;
            margin-bottom: 20px;
        }

        input[type="date"] {
            padding: 6px;
            border: 1px solid #ccc;
            border-radius: 6px;
        }

        input[type="submit"] {
            padding: 6px 14px;
            border: none;
            background-color: #1565c0;
            color: white;
            border-radius: 6px;
            cursor: pointer;
            margin-left: 10px;
        }

        table {
            border-collapse: collapse;
            width: 60%;
            margin: auto;
        }

        th, td {
            border: 1px solid #ccc;
            padding: 10px;
            text-align: center;
        }

        th {
            background: #1565c0;
            color: white;
        }

        .note {
            text-align: center;
            margin-top: 15px;
            font-size: 13px;
            color: #555;
        }

        footer {
            background-color: #1565c0;
            color: white;
            text-align: center;
            padding: 15px;
            font-size: 14px;
            position: fixed;
            bottom: 0;
            width: 100%;
            box-shadow: 0 -2px 8px rgba(0,0,0,0.2);
        }
        .des {
    display: block;
    text-align: center;
    margin-top: 30px;
}
.des a {
    text-decoration: none;   /* removes underline */
    color: #1565c0;
    font-weight: 600;
    font-family: 'Poppins', sans-serif;
}
    </style>
</head>
<body>
<header>
    <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'" />
    <h1>Thiagarajar College - Attendance Headcount</h1>
</header> <br>

<h2>Daily Headcount</h2>

<!-- Search Form -->
<form method="get" action="adheadcount.jsp">
    <label for="searchDate">Select Date:</label>
    <input type="date" name="searchDate" id="searchDate" value="<%= (selectedDate != null) ? selectedDate : "" %>">
    <input type="submit" value="Search">
</form>

<table>
    <tr>
        <th>Date</th>
        <th>Total Present</th>
    </tr>
<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/attendance_db", "root", "laksh");

        String query;
        PreparedStatement ps;
        if (selectedDate != null && !selectedDate.trim().isEmpty()) {
            query = "SELECT attendance_date, total_present FROM headcount WHERE attendance_date = ?";
            ps = con.prepareStatement(query);
            ps.setString(1, selectedDate);
        } else {
            query = "SELECT attendance_date, total_present FROM headcount ORDER BY attendance_date DESC";
            ps = con.prepareStatement(query);
        }

        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            rowCount++;
%>
    <tr>
        <td><%= rs.getDate("attendance_date") %></td>
        <td><%= rs.getInt("total_present") %></td>
    </tr>
<%
        }

        if (rowCount == 0) {
%>
    <tr><td colspan="2">No headcount records found.</td></tr>
<%
        }
        rs.close();
        ps.close();
        con.close();
    } catch (Exception e) {
%>
    <tr><td colspan="2">Error: <%= e.getMessage() %></td></tr>
<%
    }
%>
</table>

<div class="note">
    Total Records: <%= rowCount %>
</div>

<div class="des">
<a href="admin_dashboard.jsp">Back to Admin-Dashboard</a>
<div>
    
<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>
</body>
</html>
