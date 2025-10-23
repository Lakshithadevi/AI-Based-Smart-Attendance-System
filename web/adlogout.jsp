<%-- 
    Document   : adlogout
    Created on : 20-Jul-2025, 7:57:33 pm
    Author     : laksh
--%>

<%@ page session="true" %>
<%
    session.invalidate();
    response.sendRedirect("home.jsp");
%>
