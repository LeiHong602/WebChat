<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.ArrayList" %>
<%
    // 解决中文乱码
    request.setCharacterEncoding("UTF-8");
    
    String username = request.getParameter("username");
    
    // 用户名为空检查
    if (username == null || username.trim().isEmpty()) {
        session.setAttribute("loginError", "用户名不能为空！");
        response.sendRedirect("index.jsp");
        return;
    }
    
    username = username.trim();
    
    // 获取在线用户列表（存在application中，所有人共享）
    ArrayList<String> onlineUsers = 
        (ArrayList<String>) application.getAttribute("onlineUsers");
    if (onlineUsers == null) {
        onlineUsers = new ArrayList<String>();
    }
    
    // 检查是否重复登录
    if (onlineUsers.contains(username)) {
        session.setAttribute("loginError", "用户名【" + username + "】已被使用，请换一个！");
        response.sendRedirect("index.jsp");
        return;
    }
    
    
    // 登录成功：加入在线列表
    onlineUsers.add(username);
    application.setAttribute("onlineUsers", onlineUsers);
    
    // 将用户名存入session
    session.setAttribute("username", username);
    
    // 在聊天记录中添加上线提示
    ArrayList<String> messages = 
        (ArrayList<String>) application.getAttribute("messages");
    if (messages == null) {
        messages = new ArrayList<String>();
    }
    
    // 获取当前时间
    java.text.SimpleDateFormat sdf = 
        new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    String time = sdf.format(new java.util.Date());
    
    // 添加上线消息（用特殊标记区分消息类型）
    messages.add("SYSTEM_JOIN:" + username + " 进入了聊天室（" + time + "）");
    
    // 限制消息条数为10条
    while (messages.size() > 10) {
        messages.remove(0);
    }
    application.setAttribute("messages", messages);
    
    // 跳转到聊天页面
    response.sendRedirect("chat.jsp");
%>