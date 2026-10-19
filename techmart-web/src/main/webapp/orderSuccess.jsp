<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="header.jsp" %>

<div class="min-h-screen bg-slate-100 py-16 px-4 flex items-center justify-center">
  <div class="bg-white rounded-3xl shadow-xl w-full max-w-sm p-10 text-center">

    <%
      String orderId = (String) request.getAttribute("orderId");
      if (orderId == null) orderId = request.getParameter("order_id");
      boolean hasOrder = orderId != null && !orderId.isEmpty();
    %>

    <div class="flex justify-center mb-6">
      <div class="w-20 h-20 bg-green-100 rounded-full flex items-center justify-center">
        <i class="fas fa-check text-3xl text-green-500"></i>
      </div>
    </div>

    <h1 class="text-2xl font-extrabold text-slate-900 mb-3">
      Payment Successful!
    </h1>

    <p class="text-slate-500 text-sm leading-relaxed mb-7">
      Thank you for your purchase. We've received your order and are
      getting it ready for shipment. An email receipt has been sent
      to your inbox.
    </p>

    <% if (hasOrder) { %>
    <div class="flex items-center justify-between bg-slate-50 border border-slate-200 rounded-2xl px-5 py-3.5 mb-3">
      <span class="text-sm font-semibold text-slate-500">Order ID</span>
      <span class="text-sm font-bold text-indigo-600 font-mono">#<%= orderId %></span>
    </div>
    <% } %>

    <div class="flex items-center justify-between bg-slate-50 border border-slate-200 rounded-2xl px-5 py-3.5 mb-7">
      <span class="text-sm font-semibold text-slate-500">Transaction Status</span>
      <span class="text-xs font-bold bg-green-100 text-green-700 px-3 py-1 rounded-full tracking-wide uppercase">
                Verified
            </span>
    </div>

    <div class="flex items-center justify-between bg-slate-50 border border-slate-200 rounded-2xl px-5 py-3.5 mb-7">
      <span class="text-sm font-semibold text-slate-500">Order Status</span>
      <span class="text-xs font-bold bg-amber-100 text-amber-700 px-3 py-1 rounded-full tracking-wide uppercase flex items-center gap-1.5">
                <span class="w-1.5 h-1.5 rounded-full bg-amber-500 animate-pulse"></span>
                Processing
            </span>
    </div>

    <a href="${pageContext.request.contextPath}/all-products"
       class="block w-full bg-slate-900 hover:bg-slate-700 text-white py-3.5 rounded-2xl font-bold text-sm transition mb-3">
      Continue Shopping
    </a>

    <a href="${pageContext.request.contextPath}/index"
       class="block w-full border border-slate-200 text-slate-600 hover:bg-slate-50 py-3.5 rounded-2xl font-semibold text-sm transition">
      Return to Home
    </a>

  </div>
</div>

</body>
</html>