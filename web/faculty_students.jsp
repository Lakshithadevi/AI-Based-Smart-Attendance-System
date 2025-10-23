<%-- 
    Document   : faculty_students
    Created on : 03-Sep-2025, 10:56:40 am
    Author     : laksh
--%>

<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    // Faculty session check
    String facultyUser = (String) session.getAttribute("facultyUser");
    String facultyDept = (String) session.getAttribute("facultyDept");
    if(facultyUser == null || facultyDept == null){
        response.sendRedirect("faculty_login.jsp");
        return;
    }

    String facultyName = facultyUser;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");
        PreparedStatement ps = con.prepareStatement("SELECT faculty_name FROM faculty WHERE username=?");
        ps.setString(1, facultyUser);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){ facultyName = rs.getString("faculty_name"); }
        rs.close(); ps.close(); con.close();
    } catch(Exception e){}
    
    // Search filters
    String searchName = request.getParameter("searchName");
    String searchRoll = request.getParameter("searchRoll");
    String searchYear = request.getParameter("searchYear");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Records - Faculty Dashboard</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&family=Roboto+Slab:wght@600&display=swap" rel="stylesheet">
<style>
*{margin:0;padding:0;box-sizing:border-box;}
body{font-family:'Poppins',sans-serif;background:#f5f7fa;min-height:100vh;display:flex;flex-direction:column;}
header {
    background:#1565c0;
    color:#fff;
    padding:10px 40px;
    display:flex;
    align-items:center;
    justify-content:space-between;
    position:fixed;
    top:0;
    width:100%;
    z-index:10;
    box-shadow:0 2px 8px rgba(0,0,0,.2);
}
.header-left {
    display:flex;
    align-items:center;
    gap:15px;
}
header img {
    height:60px;
    border-radius:8px;
}
header h1 {
    font-family:'Roboto Slab',serif;
    font-size:24px;
    margin:0;
}
header .welcome {
    font-weight:600;
    font-size:16px;
}
main{flex:1;margin-top:120px;width:90%;max-width:1100px;margin-left:auto;margin-right:auto;}
h2{text-align:center;color:#1565c0;font-family:'Roboto Slab',serif;margin-bottom:20px;}
.search-box{text-align:center;margin-bottom:25px;}
input[type="text"],select,input[type="submit"]{padding:8px 12px;margin:5px;border-radius:5px;border:1px solid #aaa;font-weight:600;}
input[type="submit"]{background:#1565c0;color:white;cursor:pointer;}
input[type="submit"]:hover{background:#0d47a1;}
table{width:100%;border-collapse:collapse;background:#fff;border-radius:8px;overflow:hidden;box-shadow:0 5px 15px rgba(0,0,0,0.1);}
th,td{padding:12px;text-align:center;border-bottom:1px solid #ddd;}
th{background:#1565c0;color:#fff;font-family:'Roboto Slab',serif;}
tr:hover{background:#f1f1f1;}
.des {text-align:center;margin:20px 0;}
.des a {text-decoration:none;color:#1565c0;font-weight:600;font-family:'Poppins',sans-serif;}
footer{background:#1565c0;color:#fff;text-align:center;padding:15px;font-size:14px;margin-top:30px;}
</style>
</head>
<body>

<header>
    <div class="header-left">
        <img src="images/tc_logo.png" alt="Logo" onerror="this.src='https://via.placeholder.com/60'"/>
        <h1>Student Records - <%= facultyDept %> Department</h1>
    </div>
    <div class="welcome">Welcome, <b><%= facultyName %></b></div>
</header>

<main>
    <h2>View Students of Your Department</h2>

    <!-- Search Form -->
    <div class="search-box">
        <form method="get">
            <input type="text" name="searchRoll" placeholder="Roll Number" value="<%= (searchRoll!=null)?searchRoll:"" %>"/>
            <input type="text" name="searchName" placeholder="Student Name" value="<%= (searchName!=null)?searchName:"" %>"/>
            <select name="searchYear">
                <option value="">-- Year --</option>
                <option value="1" <%= "1".equals(searchYear)?"selected":"" %>>1</option>
                <option value="2" <%= "2".equals(searchYear)?"selected":"" %>>2</option>
                <option value="3" <%= "3".equals(searchYear)?"selected":"" %>>3</option>
            </select>
            <input type="submit" value="Search"/>
        </form>
    </div>

    <!-- Student Table -->
    <table>
        <tr>
            <th>Roll Number</th>
            <th>Name</th>
            <th>Department</th>
            <th>Year</th>
            <th>Email</th>
            <th>Phone</th>
        </tr>
        <%
            try{
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/attendance_db","root","laksh");

                String query = "SELECT student_id, student_name, department, year, email, phone FROM student_faces WHERE department=?";
                if(searchYear!=null && !searchYear.isEmpty()) query += " AND year=?";
                if(searchName!=null && !searchName.isEmpty()) query += " AND student_name LIKE ?";
                if(searchRoll!=null && !searchRoll.isEmpty()) query += " AND student_id=?";

                PreparedStatement ps = con.prepareStatement(query);
                int idx=1;
                ps.setString(idx++, facultyDept);
                if(searchYear!=null && !searchYear.isEmpty()) ps.setInt(idx++, Integer.parseInt(searchYear));
                if(searchName!=null && !searchName.isEmpty()) ps.setString(idx++, "%" + searchName + "%");
                if(searchRoll!=null && !searchRoll.isEmpty()) ps.setString(idx++, searchRoll);

                ResultSet rs = ps.executeQuery();
                boolean hasData = false;
                while(rs.next()){
                    hasData = true;
        %>
        <tr>
            <td><%= rs.getString("student_id") %></td>
            <td><%= rs.getString("student_name") %></td>
            <td><%= rs.getString("department") %></td>
            <td><%= rs.getInt("year") %></td>
            <td><%= rs.getString("email") %></td>
            <td><%= rs.getString("phone") %></td>
        </tr>
        <%
                }
                if(!hasData){
        %>
        <tr><td colspan="6" style="color:red;text-align:center;">No students found for the selected filters.</td></tr>
        <%      }
                rs.close(); ps.close(); con.close();
            }catch(Exception e){
        %>
        <tr><td colspan="6" style="color:red;text-align:center;">Error: <%= e.getMessage() %></td></tr>
        <% } %>
    </table><br>

    <div class="des">
        <a href="faculty_dashboard.jsp">Back to Faculty-Dashboard</a>
    </div>
</main>

<footer>
    &copy; 2025 Department of Computer Science, Thiagarajar College. All rights reserved.
</footer>

</body>
</html>
