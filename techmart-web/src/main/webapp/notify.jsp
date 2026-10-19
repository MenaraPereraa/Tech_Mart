<%@ page import="javax.naming.InitialContext" %>
<%@ page import="lk.menara.techmart.ejb.bean.CartBean" %>
<%@ page import="lk.menara.techmart.ejb.services.StockAlertBean" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Test Notification</title>
</head>
<body>
<h2>Test Stock Notification</h2>
<form method="POST">
    Product ID: <input type="text" name="productId"><br>
    Email: <input type="text" name="email"><br>
    <input type="submit" value="Register Alert">
</form>

<%
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String productId = request.getParameter("productId");
        String email = request.getParameter("email");

        try {
            InitialContext ic = new InitialContext();
            lk.menara.techmart.ejb.services.StockAlertBean alertBean = (lk.menara.techmart.ejb.services.StockAlertBean) ic.lookup("java:module/StockAlertBean");
            alertBean.registerAlert(Long.parseLong(productId), email);
            out.println("<p style='color:green'>Alert registered successfully for " + email + "!</p>");
            out.println("<p>Checking system... Alert registered.</p>");
        } catch (Exception e) {
            out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
        }
    }
%>
</body>
</html>