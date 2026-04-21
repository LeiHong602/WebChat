<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.ArrayList" %>
<%
    // 检查是否登录
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    // 获取聊天记录
    ArrayList<String> messages = 
        (ArrayList<String>) application.getAttribute("messages");
    if (messages == null) {
        messages = new ArrayList<String>();
    }
    
    // 获取在线用户列表
    ArrayList<String> onlineUsers = 
        (ArrayList<String>) application.getAttribute("onlineUsers");
    if (onlineUsers == null) {
        onlineUsers = new ArrayList<String>();
    }
    
    // 获取提示信息（如发送空消息的提示）
    String hint = (String) session.getAttribute("hint");
    if (hint != null) session.removeAttribute("hint");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Web聊天室</title>
    <meta charset="UTF-8">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: Arial, sans-serif;
            background: #f0f2f5;
            height: 100vh;
            display: flex;
            flex-direction: column;
        }
        
        /* 顶部标题栏 */
        .header {
            background: #667eea;
            color: white;
            padding: 15px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .header h2 { font-size: 20px; }
        .header .user-info { font-size: 14px; }
        .logout-btn {
            background: rgba(255,255,255,0.2);
            color: white;
            border: 1px solid white;
            padding: 6px 15px;
            border-radius: 5px;
            cursor: pointer;
            text-decoration: none;
            font-size: 14px;
        }
        .logout-btn:hover { background: rgba(255,255,255,0.3); }
        
        /* 主体区域 */
        .main {
            display: flex;
            flex: 1;
            overflow: hidden;
            padding: 10px;
            gap: 10px;
        }
        
        /* 聊天区域 */
        .chat-area {
            flex: 1;
            display: flex;
            flex-direction: column;
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        
        /* 聊天记录显示区 */
        .messages {
            flex: 1;
            padding: 15px;
            overflow-y: auto;
            border-bottom: 1px solid #eee;
        }
        
        /* 消息样式 */
        .msg-normal {
            padding: 8px 12px;
            margin: 5px 0;
            background: #f8f9fa;
            border-left: 3px solid #667eea;
            border-radius: 3px;
            font-size: 14px;
        }
        .msg-join {
            padding: 6px 12px;
            margin: 5px 0;
            color: #28a745;
            font-size: 13px;
            text-align: center;
            font-style: italic;
        }
        .msg-leave {
            padding: 6px 12px;
            margin: 5px 0;
            color: #dc3545;
            font-size: 13px;
            text-align: center;
            font-style: italic;
        }
        /* 私聊格式消息 */
        .msg-private {
            padding: 8px 12px;
            margin: 5px 0;
            background: #fff3cd;
            border-left: 3px solid #ffc107;
            border-radius: 3px;
            font-size: 14px;
        }
        
        /* 输入区域 */
        .input-area {
            padding: 15px;
            display: flex;
            gap: 10px;
            align-items: center;
        }
        .input-area input[type="text"] {
            flex: 1;
            padding: 10px 15px;
            border: 1px solid #ddd;
            border-radius: 25px;
            font-size: 14px;
            outline: none;
        }
        .input-area input[type="text"]:focus {
            border-color: #667eea;
        }
        .send-btn {
            padding: 10px 25px;
            background: #667eea;
            color: white;
            border: none;
            border-radius: 25px;
            cursor: pointer;
            font-size: 14px;
        }
        .send-btn:hover { background: #5a67d8; }
        
        /* 清屏按钮（仅admin可见） */
        .clear-btn {
            padding: 10px 20px;
            background: #dc3545;
            color: white;
            border: none;
            border-radius: 25px;
            cursor: pointer;
            font-size: 14px;
        }
        .clear-btn:hover { background: #c82333; }
        
        /* 右侧在线用户列表 */
        .user-list {
            width: 180px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 15px;
        }
        .user-list h3 {
            font-size: 14px;
            color: #333;
            margin-bottom: 10px;
            padding-bottom: 8px;
            border-bottom: 1px solid #eee;
        }
        .user-item {
            padding: 8px 10px;
            margin: 5px 0;
            background: #f0f4ff;
            border-radius: 5px;
            font-size: 13px;
            color: #333;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        .user-item::before { content: "🟢"; font-size: 10px; }
        .online-count {
            color: #667eea;
            font-size: 12px;
        }
        
        /* 提示信息 */
        .hint { color: red; font-size: 13px; padding: 0 15px 5px; }
        
        /* 自动刷新提示 */
        .refresh-tip {
            text-align: center;
            font-size: 12px;
            color: #999;
            padding: 5px;
        }
    </style>
    
    <!-- 每5秒自动刷新页面，实现实时效果 -->
    <meta http-equiv="refresh" content="5">
</head>
<body>

<!-- 顶部标题栏 -->
<div class="header">
    <h2>🗨️ Web聊天室</h2>
    <div class="user-info">
        当前用户：<strong><%= username %></strong>
    </div>
    <a href="logout.jsp" class="logout-btn">退出聊天室</a>
</div>

<!-- 主体 -->
<div class="main">

    <!-- 左侧聊天区域 -->
    <div class="chat-area">
        
        <!-- 聊天记录 -->
        <div class="messages" id="msgBox">
            <%
                if (messages.isEmpty()) {
                    out.println("<p style='text-align:center;color:#999;margin-top:20px;'>暂无消息，快来发言吧！</p>");
                }
                for (String msg : messages) {
                    if (msg.startsWith("SYSTEM_JOIN:")) {
                        // 上线提示（绿色）
                        String content = msg.substring("SYSTEM_JOIN:".length());
                        out.println("<div class='msg-join'>✅ " + content + "</div>");
                    } else if (msg.startsWith("SYSTEM_LEAVE:")) {
                        // 退出提示（红色）
                        String content = msg.substring("SYSTEM_LEAVE:".length());
                        out.println("<div class='msg-leave'>❌ " + content + "</div>");
                    } else if (msg.startsWith("PRIVATE:")) {
                        // 私聊格式消息（黄色）
                        String content = msg.substring("PRIVATE:".length());
                        out.println("<div class='msg-private'>💬 [私聊格式] " + content + "</div>");
                    } else {
                        // 普通消息
                        out.println("<div class='msg-normal'>" + msg + "</div>");
                    }
                }
            %>
        </div>
        
        <!-- 提示信息 -->
        <% if (hint != null) { %>
            <div class="hint">⚠️ <%= hint %></div>
        <% } %>
        
        <!-- 发送消息表单 -->
        <div class="input-area">
            <form action="send.jsp" method="post" 
                  style="display:flex;flex:1;gap:10px;align-items:center">
                <input type="text" name="message" 
                       placeholder="输入消息，按发送... 支持@用户名 私聊格式" 
                       autocomplete="off" id="msgInput"/>
                <input type="submit" value="发 送" class="send-btn"/>
                
                <!-- 仅admin显示清屏按钮（选做功能2） -->
                <% if ("admin".equals(username)) { %>
                    <button type="button" class="clear-btn" 
                            onclick="location.href='clear.jsp'">清 屏</button>
                <% } %>
            </form>
        </div>
        
        <div class="refresh-tip">页面每5秒自动刷新一次</div>
    </div>
    
    <!-- 右侧在线用户列表 -->
    <div class="user-list">
        <h3>在线用户 
            <span class="online-count">(<%= onlineUsers.size() %>人)</span>
        </h3>
        <%
            for (String user : onlineUsers) {
                String tag = user.equals(username) ? "（我）" : "";
                out.println("<div class='user-item'>" + user + tag + "</div>");
            }
        %>
    </div>

</div>

<script>
    // 页面加载时自动滚动到聊天记录底部
    var msgBox = document.getElementById("msgBox");
    msgBox.scrollTop = msgBox.scrollHeight;
    
    // 按下回车键发送消息
    document.getElementById("msgInput").addEventListener("keypress", function(e){
        if (e.key === "Enter") {
            this.form.submit();
        }
    });
</script>

</body>
</html>