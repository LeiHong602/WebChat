<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.ArrayList" %>
<%
    String username = (String) session.getAttribute("username");
    
    // 只有admin可以清屏
    if ("admin".equals(username)) {
        application.setAttribute("messages", new ArrayList<String>());
    }
    
    response.sendRedirect("chat.jsp");
%>