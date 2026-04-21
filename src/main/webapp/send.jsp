<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.ArrayList" %>
<%
    request.setCharacterEncoding("UTF-8");
    
    // 检查是否登录
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String message = request.getParameter("message");
    
    // 防止空消息（必做功能3）
    if (message == null || message.trim().isEmpty()) {
        session.setAttribute("hint", "消息不能为空！");
        response.sendRedirect("chat.jsp");
        return;
    }
    
    message = message.trim();
    
    // ===== 选做功能1：关键字过滤 =====
    String[] badWords = {"傻瓜", "蠢货", "笨蛋"};  // 可自行添加
    for (String bad : badWords) {
        String stars = bad.replaceAll(".", "*");
        message = message.replace(bad, stars);
    }
    
    // 获取当前时间
    java.text.SimpleDateFormat sdf = 
        new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    String time = sdf.format(new java.util.Date());
    
    // 获取聊天记录
    ArrayList<String> messages = 
        (ArrayList<String>) application.getAttribute("messages");
    if (messages == null) {
        messages = new ArrayList<String>();
    }
    
    // ===== 选做功能3：私聊格式检测 =====
    String msgEntry;
    if (message.startsWith("@")) {
        // 是私聊格式
        msgEntry = "PRIVATE:" + username + "：" + message + "（" + time + "）";
    } else {
        // 普通消息
        msgEntry = username + "：" + message + "（" + time + "）";
    }
    
    messages.add(msgEntry);
    
    // 限制最多10条消息（必做功能4）
    while (messages.size() > 10) {
        messages.remove(0);
    }
    
    application.setAttribute("messages", messages);
    
    // 回到聊天页面
    response.sendRedirect("chat.jsp");
%>