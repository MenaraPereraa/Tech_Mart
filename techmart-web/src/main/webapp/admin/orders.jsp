<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="staffRole" value="${fn:toUpperCase(fn:trim(sessionScope.role))}" scope="page"/>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Orders Management — TechMart Admin</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <script>
    tailwind.config = {
      theme: {extend: {fontFamily: {sans: ['Inter', 'ui-sans-serif', 'system-ui']}}}
    }
  </script>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"/>
</head>
<body class="bg-slate-50 text-slate-800 overflow-x-hidden">

<jsp:include page="sidebar.jsp"/>

<main class="ml-64 min-h-screen flex flex-col">

  <header class="sticky top-0 z-30 bg-white border-b border-slate-200 px-8 h-16 flex items-center gap-4 shadow-sm">
    <div class="flex-1">
      <p class="text-xs text-slate-400 font-medium">Admin Portal</p>
      <h2 class="text-slate-800 font-bold text-sm leading-tight">Orders Management</h2>
    </div>
    <div class="flex items-center gap-2 bg-slate-50 border border-slate-200 rounded-xl px-3 py-2 w-64 focus-within:ring-2 focus-within:ring-blue-500 focus-within:border-blue-400 transition">
      <i class="bi bi-search text-slate-400 text-sm"></i>
      <input data-list-search="admin-orders" type="search" placeholder="Search orders…"
             class="bg-transparent text-sm text-slate-700 outline-none w-full placeholder-slate-400"
             />
    </div>
    <select data-list-filter="admin-orders" data-filter-field="status"
            class="text-sm border border-slate-200 bg-slate-50 rounded-xl px-3 py-2 text-slate-700 outline-none focus:ring-2 focus:ring-blue-500 transition">
      <option value="">All Statuses</option>
      <option value="PENDING">Pending</option>
      <option value="PROCESSING">Processing</option>
      <option value="COMPLETED">Completed</option>
      <option value="PAID">Paid</option>
    </select>
    <c:if test="${staffRole eq 'ADMIN'}">
      <span class="inline-flex items-center px-3 py-2 rounded-xl bg-amber-100 text-amber-700 text-xs font-bold">Read-only</span>
    </c:if>
  </header>

  <div class="p-8 flex-1">

    <nav class="flex items-center gap-2 text-xs text-slate-400 mb-6">
      <a href="${pageContext.request.contextPath}/admin/dashboard" class="hover:text-slate-600 transition">Dashboard</a>
      <i class="bi bi-chevron-right text-slate-300 text-[10px]"></i>
      <span class="text-slate-600 font-medium">Orders</span>
    </nav>

    <div class="flex items-start justify-between mb-8">
      <div>
        <h1 class="text-2xl font-bold text-slate-900">Orders Management</h1>
        <p class="text-slate-500 text-sm mt-1">View and manage customer order history.</p>
      </div>
      <div class="flex items-center gap-3">
        <div class="bg-white border border-slate-200 rounded-xl px-4 py-2.5 text-center shadow-sm min-w-[80px]">
          <p class="text-xs font-bold text-slate-400 uppercase tracking-wide">Total</p>
          <p class="text-xl font-bold text-slate-900">${orders.size()}</p>
        </div>
        <div class="bg-white border border-slate-200 rounded-xl px-4 py-2.5 text-center shadow-sm min-w-[80px]">
          <c:set var="processingCount" value="0"/>
          <c:forEach var="o" items="${orders}">
            <c:if test="${o.status == 'Processing' or o.status == 'PROCESSING'}">
              <c:set var="processingCount" value="${processingCount + 1}"/>
            </c:if>
          </c:forEach>
          <p class="text-xs font-bold text-slate-400 uppercase tracking-wide">Processing</p>
          <p class="text-xl font-bold text-blue-500">${processingCount}</p>
        </div>
        <div class="bg-white border border-slate-200 rounded-xl px-4 py-2.5 text-center shadow-sm min-w-[80px]">
          <c:set var="pendingCount" value="0"/>
          <c:forEach var="o" items="${orders}">
            <c:if test="${o.status == 'Pending' or o.status == 'PENDING'}">
              <c:set var="pendingCount" value="${pendingCount + 1}"/>
            </c:if>
          </c:forEach>
          <p class="text-xs font-bold text-slate-400 uppercase tracking-wide">Pending</p>
          <p class="text-xl font-bold text-amber-500">${pendingCount}</p>
        </div>
      </div>
    </div>

    <c:if test="${not empty message}">
      <div class="mb-6 flex items-center gap-3 bg-emerald-50 border border-emerald-200 text-emerald-800 px-5 py-3.5 rounded-xl text-sm font-medium">
        <i class="bi bi-check-circle-fill text-emerald-500"></i>
          ${message}
      </div>
    </c:if>

    <div data-list-page="admin-orders" class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">

      <div class="px-6 py-4 border-b border-slate-100">
        <h2 class="font-bold text-slate-900">All Orders</h2>
        <p class="text-xs text-slate-400 mt-0.5" data-list-count="admin-orders">${orders.size()} orders</p>
      </div>

      <table class="w-full text-sm" id="ordersTable">
        <thead>
        <tr class="bg-slate-50 border-b border-slate-200 text-xs font-bold text-slate-400 uppercase tracking-wider">
          <th class="px-6 py-3.5 text-left">Order ID</th>
          <th class="px-6 py-3.5 text-left">Customer</th>
          <th class="px-6 py-3.5 text-left">Product</th>
          <th class="px-6 py-3.5 text-left">Delivery Address</th>
          <th class="px-6 py-3.5 text-left">Status</th>
        </tr>
        </thead>
        <tbody class="divide-y divide-slate-100" id="tableBody">
        <c:forEach var="o" items="${orders}">
          <tr data-list-item data-search="${o.id} ${fn:escapeXml(o.customerName)} ${fn:escapeXml(o.customerEmail)} ${fn:escapeXml(o.productName)} ${fn:escapeXml(o.deliveryAddress)} ${fn:escapeXml(o.status)}"
              data-status="${fn:escapeXml(fn:toUpperCase(o.status))}" class="hover:bg-slate-50/70 transition order-row">
            <td class="px-6 py-4">
              <span class="font-mono text-xs bg-slate-100 text-indigo-600 font-bold px-2 py-1 rounded-lg">#${o.id}</span>
            </td>
            <td class="px-6 py-4">
              <p class="font-semibold text-slate-900">${o.customerName}</p>
              <p class="text-xs text-slate-400 mt-0.5">${o.customerEmail}</p>
            </td>
            <td class="px-6 py-4 text-slate-700">
              <span class="font-medium">${o.productName}</span>
              <span class="text-slate-400 text-xs ml-1">(x${o.quantity})</span>
            </td>
            <td class="px-6 py-4 text-slate-500 text-xs max-w-[200px] truncate">${o.deliveryAddress}</td>
            <td class="px-6 py-4">
              <c:choose>
                <c:when test="${o.status == 'Pending' or o.status == 'PENDING'}">
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-bold bg-amber-100 text-amber-700">
                                        <span class="w-1.5 h-1.5 rounded-full bg-amber-500"></span>Pending
                                    </span>
                </c:when>
                <c:when test="${o.status == 'Processing' or o.status == 'PROCESSING' or o.status == 'Paid' or o.status == 'PAID'}">
                  <c:choose>
                    <c:when test="${staffRole eq 'ADMIN'}">
                      <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-bold bg-blue-100 text-blue-700">
                        <span class="w-1.5 h-1.5 rounded-full bg-blue-500"></span>${o.status}
                      </span>
                    </c:when>
                    <c:otherwise>
                  <button type="button"
                          onclick="openCompleteModal('${o.id}', '${o.productName}', '${o.customerName}')"
                          class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-bold bg-blue-100 text-blue-700 hover:bg-blue-200 transition cursor-pointer"
                          title="Click to mark as Completed">
                    <span class="w-1.5 h-1.5 rounded-full bg-blue-500"></span>${o.status}
                    <i class="bi bi-arrow-right-circle ml-1"></i>
                  </button>
                    </c:otherwise>
                  </c:choose>
                </c:when>
                <c:when test="${o.status == 'Completed' or o.status == 'COMPLETED'}">
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-bold bg-emerald-100 text-emerald-700">
                                        <span class="w-1.5 h-1.5 rounded-full bg-emerald-500"></span>Completed
                                    </span>
                </c:when>
                <c:otherwise>
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-bold bg-slate-100 text-slate-600">
                                        <span class="w-1.5 h-1.5 rounded-full bg-slate-400"></span>${o.status}
                                    </span>
                </c:otherwise>
              </c:choose>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty orders}">
          <tr data-list-empty>
            <td colspan="5" class="px-6 py-20 text-center">
              <div class="w-14 h-14 bg-slate-100 rounded-2xl flex items-center justify-center mx-auto mb-3">
                <i class="bi bi-bag-x text-2xl text-slate-300"></i>
              </div>
              <p class="font-semibold text-slate-600">No orders yet</p>
              <p class="text-slate-400 text-xs mt-1">Orders will appear here once customers place them.</p>
            </td>
          </tr>
        </c:if>
        </tbody>
      </table>

      <div data-list-no-results class="hidden py-12 text-center text-slate-400 text-sm">
        <i class="bi bi-search text-2xl mb-2 block"></i>
        No orders match your search.
      </div>
      <div data-list-pagination class="px-6 py-4 border-t border-slate-100 flex flex-col sm:flex-row items-center justify-between gap-4">
        <label class="text-sm text-slate-500">Rows per page:
          <select data-list-page-size class="ml-1 border border-slate-200 rounded-lg px-2 py-1.5 bg-white">
            <option value="10">10</option><option value="25">25</option><option value="50">50</option>
          </select>
        </label>
        <div class="flex items-center gap-3">
          <button type="button" data-page-action="prev" class="px-3 py-1.5 border border-slate-200 rounded-lg disabled:opacity-40">Previous</button>
          <span data-page-info class="text-sm text-slate-600 min-w-12 text-center"></span>
          <button type="button" data-page-action="next" class="px-3 py-1.5 border border-slate-200 rounded-lg disabled:opacity-40">Next</button>
        </div>
      </div>
    </div>
  </div>
</main>

<c:if test="${staffRole ne 'ADMIN'}">
<div id="complete-modal" class="fixed inset-0 bg-slate-900/50 z-50 flex items-center justify-center hidden">
  <div class="bg-white rounded-2xl p-6 w-96 shadow-xl">
    <div class="w-16 h-16 bg-emerald-50 rounded-full flex items-center justify-center mx-auto mb-4">
      <i class="bi bi-check2-circle text-emerald-500 text-2xl"></i>
    </div>
    <h3 class="text-lg font-bold text-center mb-2">Complete Order</h3>
    <p id="complete-modal-desc" class="text-slate-600 text-center mb-6 text-sm">Are you sure?</p>
    <form action="${pageContext.request.contextPath}/admin/orders" method="POST">
      <input type="hidden" name="action" value="complete"/>
      <input type="hidden" name="id" id="complete-order-id"/>
      <div class="flex gap-3">
        <button type="button" onclick="closeCompleteModal()"
                class="flex-1 py-2.5 rounded-xl bg-slate-100 font-semibold text-sm hover:bg-slate-200 transition">
          Cancel
        </button>
        <button type="submit"
                class="flex-1 py-2.5 rounded-xl text-white font-semibold text-sm bg-emerald-600 hover:bg-emerald-700 transition">
          Mark as Completed
        </button>
      </div>
    </form>
  </div>
</div>
 </c:if>

<script>
  function openCompleteModal(id, product, customer) {
    document.getElementById('complete-order-id').value = id;
    document.getElementById('complete-modal-desc').innerHTML =
            'Mark order <strong class="text-slate-800">#' + id + '</strong> for ' +
            '<strong class="text-slate-800">' + customer + '</strong> (' + product + ') as Completed?';
    document.getElementById('complete-modal').classList.remove('hidden');
  }

  function closeCompleteModal() {
    document.getElementById('complete-modal').classList.add('hidden');
  }

</script>
<script src="${pageContext.request.contextPath}/js/list-tools.js"></script>
</body>
</html>
