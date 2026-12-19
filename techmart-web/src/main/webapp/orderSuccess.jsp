<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ include file="header.jsp" %>

<style>
  @media print {
    body { background: #fff !important; }
    header, nav, .no-print { display: none !important; }
    .invoice-shell { padding: 0 !important; background: #fff !important; min-height: auto !important; }
    .invoice-card { box-shadow: none !important; border: 1px solid #cbd5e1 !important; max-width: 100% !important; }
  }
</style>

<div class="invoice-shell min-h-screen bg-slate-100 py-14 px-4 flex items-center justify-center">
  <div class="invoice-card bg-white rounded-3xl shadow-xl w-full ${paymentVerified ? 'max-w-2xl' : 'max-w-sm'} p-8 sm:p-10">

    <!-- Status Header -->
    <div class="text-center mb-7">
      <div class="flex justify-center mb-5">
        <div class="w-20 h-20 ${paymentVerified ? 'bg-green-100' : 'bg-amber-100'} rounded-full flex items-center justify-center">
          <i class="fas ${paymentVerified ? 'fa-check text-green-500' : 'fa-clock text-amber-500'} text-3xl"></i>
        </div>
      </div>

      <h1 class="text-2xl font-extrabold text-slate-900 mb-2">
        <c:choose>
          <c:when test="${paymentVerified}">Payment Verified</c:when>
          <c:otherwise>Payment Verification Pending</c:otherwise>
        </c:choose>
      </h1>

      <p class="text-slate-500 text-sm leading-relaxed">
        <c:choose>
          <c:when test="${paymentVerified}">Thank you. Your payment has been verified and your order is complete.</c:when>
          <c:otherwise>Your order was received. We will update its status after PayHere confirms the payment.</c:otherwise>
        </c:choose>
      </p>
    </div>

    <!-- Summary Rows -->
    <div class="space-y-3 mb-7">
      <div class="flex items-center justify-between bg-slate-50 border border-slate-200 rounded-2xl px-5 py-3.5">
        <span class="text-sm font-semibold text-slate-500">Order ID</span>
        <span class="text-sm font-bold text-indigo-600 font-mono">#<c:out value="${orderId}"/></span>
      </div>

      <div class="flex items-center justify-between bg-slate-50 border border-slate-200 rounded-2xl px-5 py-3.5">
        <span class="text-sm font-semibold text-slate-500">Transaction Status</span>
        <span class="text-xs font-bold ${paymentVerified ? 'bg-green-100 text-green-700' : 'bg-amber-100 text-amber-700'} px-3 py-1 rounded-full">
          <c:choose>
            <c:when test="${paymentVerified}">Verified</c:when>
            <c:otherwise>Pending verification</c:otherwise>
          </c:choose>
        </span>
      </div>

      <div class="flex items-center justify-between bg-slate-50 border border-slate-200 rounded-2xl px-5 py-3.5">
        <span class="text-sm font-semibold text-slate-500">Order Status</span>
        <span class="text-xs font-bold ${paymentVerified ? 'bg-green-100 text-green-700' : 'bg-amber-100 text-amber-700'} px-3 py-1 rounded-full">
          <c:choose>
            <c:when test="${orderStatus eq 'COMPLETED'}">Completed</c:when>
            <c:when test="${orderStatus eq 'PROCESSING'}">Processing</c:when>
            <c:when test="${orderStatus eq 'CANCELLED'}">Cancelled</c:when>
            <c:otherwise>Pending</c:otherwise>
          </c:choose>
        </span>
      </div>
    </div>

    <!-- Invoice Section (Shown only when payment is verified / COMPLETED) -->
    <c:if test="${paymentVerified}">
      <div class="border border-slate-200 rounded-2xl p-6 mb-7 bg-slate-50/60">
        <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2 pb-4 mb-4 border-b border-slate-200">
          <div>
            <p class="text-xs uppercase tracking-wider font-bold text-indigo-600">Official Invoice</p>
            <h2 class="text-lg font-extrabold text-slate-900">TechMart Marketplace</h2>
          </div>
          <div class="text-sm text-slate-600 sm:text-right font-mono">
            <div>Ref: <strong><c:out value="${orderReference}"/></strong></div>
            <c:if test="${not empty transactionId}">
              <div class="text-xs text-slate-500">Tx: <c:out value="${transactionId}"/></div>
            </c:if>
          </div>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-3 text-sm mb-4">
          <div class="bg-white rounded-xl p-3.5 border border-slate-200/80">
            <div class="text-xs text-slate-400 font-semibold uppercase mb-1">Billed To</div>
            <div class="font-bold text-slate-800">
              <c:out value="${sessionScope.user.fullName}" default="Valued Customer"/>
            </div>
            <c:if test="${not empty sessionScope.user.email}">
              <div class="text-xs text-slate-500"><c:out value="${sessionScope.user.email}"/></div>
            </c:if>
          </div>
          <div class="bg-white rounded-xl p-3.5 border border-slate-200/80">
            <div class="text-xs text-slate-400 font-semibold uppercase mb-1">Payment Details</div>
            <div class="font-bold text-slate-800">PayHere</div>
            <div class="text-xs text-green-700 font-semibold">Status: COMPLETED</div>
          </div>
        </div>

        <c:if test="${not empty invoiceItems}">
          <div class="overflow-x-auto bg-white rounded-xl border border-slate-200/80 mb-4">
            <table class="w-full text-sm text-left">
              <thead class="bg-slate-100 text-slate-600 text-xs uppercase">
              <tr>
                <th class="py-2.5 px-4">Item</th>
                <th class="py-2.5 px-4 text-center">Qty</th>
                <th class="py-2.5 px-4 text-right">Amount</th>
              </tr>
              </thead>
              <tbody class="divide-y divide-slate-100">
              <c:forEach var="item" items="${invoiceItems}">
                <tr>
                  <td class="py-2.5 px-4 font-medium text-slate-800"><c:out value="${item.name}"/></td>
                  <td class="py-2.5 px-4 text-center text-slate-600"><c:out value="${item.quantity}"/></td>
                  <td class="py-2.5 px-4 text-right font-semibold text-slate-900">LKR <c:out value="${item.total}"/></td>
                </tr>
              </c:forEach>
              </tbody>
            </table>
          </div>
        </c:if>

        <div class="flex items-center justify-between pt-3 border-t border-slate-200">
          <span class="text-sm font-bold text-slate-700">Total Paid</span>
          <span class="text-base font-extrabold text-slate-900">
            <c:choose>
              <c:when test="${not empty invoiceTotal}">LKR <c:out value="${invoiceTotal}"/></c:when>
              <c:otherwise>Verified via PayHere</c:otherwise>
            </c:choose>
          </span>
        </div>
      </div>

      <button type="button"
              onclick="window.print()"
              class="no-print w-full bg-indigo-600 hover:bg-indigo-700 text-white py-3.5 rounded-2xl font-bold text-sm transition mb-3">
        <i class="fas fa-file-invoice mr-2"></i>Print / Download Invoice PDF
      </button>
    </c:if>

    <!-- Actions -->
    <div class="no-print">
      <a href="${pageContext.request.contextPath}/all-products"
         class="block text-center w-full bg-slate-900 hover:bg-slate-700 text-white py-3.5 rounded-2xl font-bold text-sm transition mb-3">
        Continue Shopping
      </a>

      <a href="${pageContext.request.contextPath}/index"
         class="block text-center w-full border border-slate-200 text-slate-600 hover:bg-slate-50 py-3.5 rounded-2xl font-semibold text-sm transition">
        Return to Home
      </a>
    </div>

    <!-- Read-only auto-refresh while pending -->
    <c:if test="${not paymentVerified}">
      <script>
        setTimeout(function () {
          window.location.reload();
        }, 4000);
      </script>
    </c:if>
  </div>
</div>

</body>
</html>