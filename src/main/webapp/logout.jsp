<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.ArrayList" %>
<%
    String username = (String) session.getAttribute("username");
    
    if (username != null) {
        // 从在线用户列表移除
        ArrayList<String> onlineUsers = 
            (ArrayList<String>) application.getAttribute("onlineUsers");
        if (onlineUsers != null) {
            onlineUsers.remove(username);
            application.setAttribute("onlineUsers", onlineUsers);
        }
        
        // 在聊天记录中添加退出提示（必做功能2）
        ArrayList<String> messages = 
            (ArrayList<String>) application.getAttribute("messages");
        if (messages == null) {
            messages = new ArrayList<String>();
        }
        
        java.text.SimpleDateFormat sdf = 
            new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        String time = sdf.format(new java.util.Date());
        
        messages.add("SYSTEM_LEAVE:" + username + "：退出聊天室（" + time + "）");
        
        // 保持10条上限
        while (messages.size() > 10) {
            messages.remove(0);
        }
        application.setAttribute("messages", messages);
        
        // 清除session
        session.invalidate();
    }
    
    // 跳回登录页
    response.sendRedirect("index.jsp");
%>