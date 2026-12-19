<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Dashboard — TechMart Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: { sans: ['Inter', 'sans-serif'] },
                    colors: {
                        brand: {
                            50:  '#eef2ff',
                            100: '#e0e7ff',
                            500: '#6366f1',
                            600: '#4f46e5',
                            700: '#4338ca',
                            800: '#3730a3',
                            900: '#312e81',
                        }
                    }
                }
            }
        }
    </script>
    <style>
        body { font-family: 'Inter', sans-serif; }
    </style>
</head>
<body class="bg-slate-50 text-slate-800 antialiased">

<jsp:include page="sidebar.jsp"/>
<c:set var="role" value="${not empty requestScope.dashboardRole ? requestScope.dashboardRole : fn:toUpperCase(fn:trim(sessionScope.role))}"/>

<main class="ml-64 min-h-screen">

    <div class="sticky top-0 z-10 bg-white/90 backdrop-blur border-b border-slate-100 px-8 py-4 flex items-center justify-between">
        <div>
            <h1 class="text-xl font-bold text-slate-900 tracking-tight">
                <c:choose>
                    <c:when test="${role == 'SELLER'}">Seller Dashboard</c:when>
                    <c:when test="${role == 'WAREHOUSE_ADMIN'}">Warehouse Admin Dashboard</c:when>
                    <c:otherwise>Admin Dashboard</c:otherwise>
                </c:choose>
            </h1>
            <p class="text-slate-400 text-xs mt-0.5">Welcome back — here's what's happening at TechMart today.</p>
        </div>
        <div class="flex items-center gap-3">
            <div class="bg-slate-50 border border-slate-200 text-slate-500 text-xs px-4 py-2 rounded-xl font-medium flex items-center gap-2">
                <svg class="w-3.5 h-3.5 text-brand-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                </svg>
                <% out.print(new java.text.SimpleDateFormat("dd MMM yyyy").format(new java.util.Date())); %>
            </div>
            <div class="w-8 h-8 rounded-full bg-indigo-600 flex items-center justify-center text-white text-xs font-bold">
                <%
                    Object u = session.getAttribute("username");
                    if (u != null && !u.toString().isEmpty()) {
                        out.print(u.toString().substring(0, 1).toUpperCase());
                    } else { out.print("A"); }
                %>
            </div>
        </div>
    </div>

    <c:set var="stats" value="${dashboardStats}"/>
    <div class="p-8 space-y-8">
        <c:choose>
            <c:when test="${role == 'ADMIN'}">
                <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                        <div class="w-14 h-14 rounded-2xl bg-indigo-50 flex items-center justify-center shrink-0"><span class="text-indigo-600 text-xl font-bold">U</span></div>
                        <div class="min-w-0"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Users / Staff</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${stats.totalUsers} / ${stats.totalStaff}</p><p class="text-xs text-slate-500 mt-1.5">Accounts managed</p></div>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                        <div class="w-14 h-14 rounded-2xl bg-indigo-50 flex items-center justify-center shrink-0"><span class="text-indigo-600 text-xl font-bold">P</span></div>
                        <div class="min-w-0"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Total Products</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${stats.totalProducts}</p><p class="text-xs text-emerald-500 font-medium mt-1.5">Catalogue items</p></div>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                        <div class="w-14 h-14 rounded-2xl bg-emerald-50 flex items-center justify-center shrink-0"><span class="text-emerald-600 text-xl font-bold">O</span></div>
                        <div class="min-w-0"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Total Orders</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${stats.totalOrders}</p><p class="text-xs text-slate-500 mt-1.5">Pending ${stats.pendingOrders} · Processing ${stats.processingOrders}</p></div>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                        <div class="w-14 h-14 rounded-2xl bg-emerald-50 flex items-center justify-center shrink-0"><span class="text-emerald-600 text-xl font-bold">R</span></div>
                        <div class="min-w-0"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Revenue</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${stats.totalRevenue}</p><p class="text-xs text-slate-500 mt-1.5">Completed orders</p></div>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                        <div class="w-14 h-14 rounded-2xl bg-blue-50 flex items-center justify-center shrink-0"><span class="text-blue-600 text-xl font-bold">W</span></div>
                        <div class="min-w-0"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Active Warehouses</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${stats.activeWarehouses}</p><p class="text-xs text-slate-500 mt-1.5">Operating locations</p></div>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                        <div class="w-14 h-14 rounded-2xl bg-amber-50 flex items-center justify-center shrink-0"><span class="text-amber-500 text-xl font-bold">!</span></div>
                        <div class="min-w-0"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Low Stock</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${stats.lowStockItems}</p><p class="text-xs text-amber-500 mt-1.5">Needs attention</p></div>
                    </div>
                </div>
                <div class="grid grid-cols-1 lg:grid-cols-3 gap-5">
                    <div class="lg:col-span-2 bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                        <div class="flex items-start justify-between mb-6"><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Orders Trend</p><p class="text-base font-bold text-slate-900">Monthly Orders Overview</p></div><span class="text-xs bg-indigo-50 text-indigo-600 font-semibold px-3 py-1 rounded-full">Last 6 months</span></div>
                        <div class="relative h-56"><canvas id="ordersLineChart"></canvas></div>
                    </div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                        <div class="mb-6"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Inventory Health</p><p class="text-base font-bold text-slate-900">Stock Status</p></div>
                        <div class="relative h-44 flex items-center justify-center"><canvas id="stockPieChart"></canvas></div>
                        <div class="mt-4 flex items-center justify-between text-xs text-slate-600"><span>Low stock items</span><span class="font-semibold">${stats.lowStockItems}</span></div>
                    </div>
                </div>
                <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                    <div class="flex items-start justify-between mb-6"><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Order Breakdown</p><p class="text-base font-bold text-slate-900">Status Distribution</p></div></div>
                    <div class="relative h-44"><canvas id="orderStatusChart"></canvas></div>
                    <div class="mt-4 flex items-center gap-4 text-xs text-slate-600">
                        <span>Pending <strong class="text-slate-900">${stats.pendingOrders}</strong></span>
                        <span>Processing <strong class="text-slate-900">${stats.processingOrders}</strong></span>
                        <span>Completed <strong class="text-slate-900">${stats.completedOrders}</strong></span>
                    </div>
                </div>
                <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                    <div class="flex items-start justify-between mb-5">
                        <div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">System Health</p><p class="text-base font-bold text-slate-900">NFR Summary</p></div>
                        <a href="${pageContext.request.contextPath}/admin/nfr-metrics" class="text-xs font-semibold text-indigo-600 hover:text-indigo-700">View NFR metrics</a>
                    </div>
                    <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 text-sm">
                        <div><p class="text-xs text-slate-400 uppercase tracking-wider">Average response</p><p class="font-bold text-slate-800">${avgResponseTime} ms</p></div>
                        <div><p class="text-xs text-slate-400 uppercase tracking-wider">Memory used</p><p class="font-bold text-slate-800">${usedMemory} / ${totalMemory} MB (${memPercent}%)</p></div>
                        <div><p class="text-xs text-slate-400 uppercase tracking-wider">Architecture</p><p class="font-bold text-slate-800">${archStatus}</p></div>
                    </div>
                </div>
                <div class="rounded-2xl p-7 flex flex-col justify-between" style="background: linear-gradient(135deg, #312e81 0%, #4338ca 60%, #6366f1 100%);">
                    <div><p class="text-xs font-semibold text-indigo-300 uppercase tracking-widest mb-2">Quick Access</p><h2 class="text-xl font-bold text-white mb-1">Manage TechMart</h2></div>
                    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mt-6">
                        <a href="${pageContext.request.contextPath}/admin/products" class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5"><span class="text-white text-xs font-semibold">Products</span></a>
                        <a href="${pageContext.request.contextPath}/admin/warehouses" class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5"><span class="text-white text-xs font-semibold">Warehouses</span></a>
                        <a href="${pageContext.request.contextPath}/admin/orders" class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5"><span class="text-white text-xs font-semibold">Orders</span></a>
                        <a href="${pageContext.request.contextPath}/admin/audit-logs" class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5"><span class="text-white text-xs font-semibold">Audit Logs</span></a>
                    </div>
                </div>
            </c:when>
            <c:when test="${role == 'SELLER'}">
                <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-indigo-50 flex items-center justify-center shrink-0"><span class="text-indigo-600 text-xl font-bold">P</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Products</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.totalProducts ? 0 : stats.totalProducts}</p></div></div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-emerald-50 flex items-center justify-center shrink-0"><span class="text-emerald-600 text-xl font-bold">O</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Orders</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.totalOrders ? 0 : stats.totalOrders}</p></div></div>
                    <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-blue-50 flex items-center justify-center shrink-0"><span class="text-blue-600 text-xl font-bold">R</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Sales / Revenue</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.totalRevenue ? 0 : stats.totalRevenue}</p><p class="text-xs text-slate-500 mt-1.5">Paid, completed or delivered orders</p></div></div>
                </div>
                <p class="text-xs text-slate-500">Figures are store-wide; seller ownership is not represented in the current data model. Revenue includes paid, completed, and delivered orders.</p>
                <div class="rounded-2xl px-5 py-4 flex flex-wrap items-center justify-between gap-3" style="background: linear-gradient(135deg, #312e81 0%, #4338ca 60%, #6366f1 100%);">
                    <div><p class="text-xs font-semibold text-indigo-300 uppercase tracking-widest">Quick Access</p><p class="text-sm font-bold text-white">Store management</p></div>
                    <div class="flex flex-wrap gap-2">
                        <a href="${pageContext.request.contextPath}/admin/products" class="bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl px-4 py-2 text-center transition"><span class="text-white text-xs font-semibold">Products</span></a>
                        <a href="${pageContext.request.contextPath}/admin/orders" class="bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl px-4 py-2 text-center transition"><span class="text-white text-xs font-semibold">Orders</span></a>
                        <a href="${pageContext.request.contextPath}/admin/reports" class="bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl px-4 py-2 text-center transition"><span class="text-white text-xs font-semibold">Reports</span></a>
                    </div>
                </div>
                <div class="grid grid-cols-1 xl:grid-cols-2 gap-5">
                    <section class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                        <div class="mb-5"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Order Breakdown</p><h2 class="text-base font-bold text-slate-900">Orders by Status</h2></div>
                        <div class="relative h-64"><canvas id="sellerOrderStatusChart" class="hidden"></canvas><p id="sellerOrderStatusFallback" class="absolute inset-0 flex items-center justify-center text-sm text-slate-400">No order status data available.</p></div>
                    </section>
                    <section class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                        <div class="mb-5"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Paid, completed &amp; delivered orders</p><h2 class="text-base font-bold text-slate-900">Revenue Trend</h2></div>
                        <div class="relative h-64"><canvas id="sellerRevenueTrendChart" class="hidden"></canvas><p id="sellerRevenueTrendFallback" class="absolute inset-0 flex items-center justify-center text-sm text-slate-400">No revenue trend data available.</p></div>
                    </section>
                </div>
                <section class="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
                    <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between gap-4"><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Latest activity</p><h2 class="text-base font-bold text-slate-900">Recent Orders</h2></div><a href="${pageContext.request.contextPath}/admin/orders" class="text-xs font-semibold text-indigo-600 hover:text-indigo-700">View all orders</a></div>
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead><tr class="bg-slate-50 border-b border-slate-100 text-xs font-bold text-slate-400"><th class="px-6 py-3 text-left">Order ID</th><th class="px-6 py-3 text-left">Buyer</th><th class="px-6 py-3 text-left">Status</th><th class="px-6 py-3 text-right">Total</th></tr></thead>
                            <tbody class="divide-y divide-slate-100">
                            <c:forEach var="order" items="${recentOrders}">
                                <tr>
                                    <td class="px-6 py-3 font-semibold text-slate-700">#<c:out value="${order.id}"/></td>
                                    <td class="px-6 py-3 text-slate-600"><c:out value="${empty order.customerName ? '—' : order.customerName}"/></td>
                                    <td class="px-6 py-3">
                                        <c:set var="orderStatus" value="${fn:replace(fn:toLowerCase(fn:trim(order.status)), '_', ' ')}"/>
                                        <c:set var="orderStatusLabel" value="Unknown"/>
                                        <c:if test="${not empty orderStatus}">
                                            <c:set var="orderStatusLabel" value="${fn:toUpperCase(fn:substring(orderStatus, 0, 1))}${fn:substring(orderStatus, 1, fn:length(orderStatus))}"/>
                                        </c:if>
                                        <c:choose>
                                            <c:when test="${orderStatus == 'completed' or orderStatus == 'delivered' or orderStatus == 'paid'}"><span class="inline-flex rounded-full bg-emerald-50 text-emerald-700 px-2.5 py-1 text-xs font-semibold"><c:out value="${orderStatusLabel}"/></span></c:when>
                                            <c:when test="${orderStatus == 'pending' or orderStatus == 'processing'}"><span class="inline-flex rounded-full bg-amber-50 text-amber-700 px-2.5 py-1 text-xs font-semibold"><c:out value="${orderStatusLabel}"/></span></c:when>
                                            <c:otherwise><span class="inline-flex rounded-full bg-slate-100 text-slate-600 px-2.5 py-1 text-xs font-semibold"><c:out value="${empty orderStatus ? 'Unknown' : orderStatusLabel}"/></span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="px-6 py-3 text-right font-semibold text-slate-700"><c:out value="${empty order.totalAmount ? 0 : order.totalAmount}"/></td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty recentOrders}"><tr><td colspan="4" class="px-6 py-10 text-center text-slate-500">No orders recorded.</td></tr></c:if>
                            </tbody>
                        </table>
                    </div>
                </section>
            </c:when>
            <c:when test="${role == 'WAREHOUSE_ADMIN'}">
                <div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-5">
                    <div class="bg-white rounded-2xl border border-slate-100 border-l-4 border-l-blue-400 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-blue-50 flex items-center justify-center shrink-0"><span class="text-blue-600 text-xl font-bold">W</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Active Warehouses</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.activeWarehouses ? 0 : stats.activeWarehouses}</p></div></div>
                    <div class="bg-white rounded-2xl border border-slate-100 border-l-4 border-l-indigo-400 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-indigo-50 flex items-center justify-center shrink-0"><span class="text-indigo-600 text-xl font-bold">B</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Stock Batches</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.stockBatches ? 0 : stats.stockBatches}</p></div></div>
                    <div class="bg-white rounded-2xl border border-slate-100 border-l-4 border-l-emerald-400 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-emerald-50 flex items-center justify-center shrink-0"><span class="text-emerald-600 text-xl font-bold">S</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Total Stock</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.totalStock ? 0 : stats.totalStock}</p><p class="text-xs text-slate-500 mt-1.5">Units across batches</p></div></div>
                    <div class="bg-white rounded-2xl border border-slate-100 border-l-4 border-l-amber-400 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200"><div class="w-14 h-14 rounded-2xl bg-amber-50 flex items-center justify-center shrink-0"><span class="text-amber-500 text-xl font-bold">!</span></div><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Low Stock Alerts</p><p class="text-3xl font-extrabold text-slate-900 leading-none">${empty stats.lowStockItems ? 0 : stats.lowStockItems}</p><p class="text-xs text-amber-500 mt-1.5">Needs attention</p></div></div>
                </div>
                <div class="rounded-2xl px-5 py-4 flex flex-wrap items-center justify-between gap-3" style="background: linear-gradient(135deg, #312e81 0%, #4338ca 60%, #6366f1 100%);">
                    <p class="text-xs font-semibold text-indigo-200 uppercase tracking-widest">Quick Access</p>
                    <div class="flex flex-wrap gap-2">
                        <a href="${pageContext.request.contextPath}/admin/warehouses" class="bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl px-4 py-2 text-center transition"><span class="text-white text-xs font-semibold">Warehouses</span></a>
                        <a href="${pageContext.request.contextPath}/admin/stock" class="bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl px-4 py-2 text-center transition"><span class="text-white text-xs font-semibold">Stock &amp; Inventory</span></a>
                        <a href="${pageContext.request.contextPath}/admin/audit-logs" class="bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl px-4 py-2 text-center transition"><span class="text-white text-xs font-semibold">Audit Logs</span></a>
                    </div>
                </div>
                <div class="grid grid-cols-1 xl:grid-cols-12 gap-5">
                    <section class="xl:col-span-7 bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
                        <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between gap-4"><div><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Audit Logs</p><h2 class="text-base font-bold text-slate-900">Recent Stock Movements</h2></div><a href="${pageContext.request.contextPath}/admin/audit-logs" class="text-xs font-semibold text-indigo-600 hover:text-indigo-700">View all</a></div>
                        <div class="overflow-x-auto">
                            <table class="w-full text-sm">
                                <thead><tr class="bg-slate-50 border-b border-slate-100 text-xs font-bold text-slate-400"><th class="px-6 py-3 text-left">Time</th><th class="px-6 py-3 text-left">Warehouse</th><th class="px-6 py-3 text-left">Type</th><th class="px-6 py-3 text-left">Remarks</th></tr></thead>
                                <tbody class="divide-y divide-slate-100">
                                <c:forEach var="movement" items="${recentMovements}">
                                    <tr>
                                        <td class="px-6 py-3 whitespace-nowrap text-slate-500"><c:out value="${movement.timestamp}"/></td>
                                        <td class="px-6 py-3"><c:out value="${movement.warehouseName}"/></td>
                                        <td class="px-6 py-3">
                                            <span class="inline-flex rounded-full bg-indigo-50 text-indigo-700 px-2.5 py-1 text-xs font-semibold"><c:out value="${movement.type}"/></span>
                                        </td>
                                        <td class="px-6 py-3 text-slate-600"><c:out value="${movement.remarks}"/></td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty recentMovements}"><tr><td colspan="4" class="px-6 py-10 text-center text-slate-500">No stock movements recorded.</td></tr></c:if>
                                </tbody>
                            </table>
                        </div>
                    </section>
                    <div class="xl:col-span-5 space-y-5">
                        <section class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                            <div class="mb-5"><p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Stock Activity</p><h2 class="text-base font-bold text-slate-900">Movement Breakdown</h2></div>
                            <div class="relative h-64"><canvas id="stockMovementChart" class="hidden"></canvas><p id="stockMovementFallback" class="absolute inset-0 flex items-center justify-center text-sm text-slate-400">No stock movement data available.</p></div>
                        </section>
                        <section class="bg-amber-50 rounded-2xl border border-amber-100 px-5 py-4 flex items-center justify-between gap-4">
                            <div><p class="text-xs font-semibold text-amber-700 uppercase tracking-widest mb-1">Low Stock Summary</p><p class="text-xl font-extrabold text-slate-900">${empty stats.lowStockItems ? 0 : stats.lowStockItems} products</p><p class="text-xs text-slate-600 mt-1">Below 10 units and need attention.</p></div>
                            <a href="${pageContext.request.contextPath}/admin/stock" class="shrink-0 text-sm font-semibold text-amber-800 hover:text-amber-900">View stock</a>
                        </section>
                    </div>
                </div>
            </c:when>
        </c:choose>
    </div>
</main>

<c:if test="${role == 'SELLER'}">
<script type="application/json" id="seller-order-status-labels">${empty requestScope.sellerStatusLabelsJson ? '[]' : requestScope.sellerStatusLabelsJson}</script>
<script type="application/json" id="seller-order-status-counts">${empty requestScope.sellerStatusCountsJson ? '[]' : requestScope.sellerStatusCountsJson}</script>
<script type="application/json" id="seller-revenue-trend-labels">${empty requestScope.sellerRevenueLabelsJson ? '[]' : requestScope.sellerRevenueLabelsJson}</script>
<script type="application/json" id="seller-revenue-trend-values">${empty requestScope.sellerRevenueValuesJson ? '[]' : requestScope.sellerRevenueValuesJson}</script>
<script>
    const readChartData = id => {
        try {
            const element = document.getElementById(id);
            const data = JSON.parse(element ? element.textContent : '[]');
            return Array.isArray(data) ? data : [];
        } catch (error) {
            return [];
        }
    };
    const statusLabels = readChartData('seller-order-status-labels');
    const statusCounts = readChartData('seller-order-status-counts');
    const revenueLabels = readChartData('seller-revenue-trend-labels');
    const revenueValues = readChartData('seller-revenue-trend-values');

    const showSellerChart = (canvasId, fallbackId, hasData, config) => {
        if (typeof Chart === 'undefined' || !hasData) return;
        const canvas = document.getElementById(canvasId);
        const fallback = document.getElementById(fallbackId);
        if (!canvas || !fallback) return;
        canvas.classList.remove('hidden');
        fallback.classList.add('hidden');
        new Chart(canvas, config);
    };
    showSellerChart('sellerOrderStatusChart', 'sellerOrderStatusFallback',
        statusLabels.length > 0 && statusCounts.some(value => Number(value) > 0), {
            type: 'bar',
            data: {
                labels: statusLabels,
                datasets: [{label: 'Orders', data: statusCounts, backgroundColor: '#6366f1', borderRadius: 8, maxBarThickness: 48}]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {legend: {display: false}},
                scales: {y: {beginAtZero: true, ticks: {precision: 0}}}
            }
        });
    showSellerChart('sellerRevenueTrendChart', 'sellerRevenueTrendFallback',
        revenueLabels.length > 0 && revenueValues.some(value => Number(value) > 0), {
            type: 'line',
            data: {
                labels: revenueLabels,
                datasets: [{label: 'Revenue', data: revenueValues, borderColor: '#10b981', backgroundColor: 'rgba(16,185,129,0.12)', fill: true, tension: 0.35}]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {legend: {display: false}},
                scales: {y: {beginAtZero: true}}
            }
        });
</script>
</c:if>

<c:if test="${role == 'WAREHOUSE_ADMIN'}">
<script type="application/json" id="movement-counts">${empty requestScope.movementCountsJson ? '[0,0,0]' : requestScope.movementCountsJson}</script>
<script>
    let movementValues = [0, 0, 0];
    try {
        const data = JSON.parse(document.getElementById('movement-counts').textContent || '[0,0,0]');
        if (Array.isArray(data)) movementValues = data;
    } catch (error) {
        movementValues = [0, 0, 0];
    }
    if (typeof Chart !== 'undefined' && movementValues.some(value => Number(value) > 0)) {
        const canvas = document.getElementById('stockMovementChart');
        const fallback = document.getElementById('stockMovementFallback');
        canvas.classList.remove('hidden');
        fallback.classList.add('hidden');
        new Chart(canvas, {
            type: 'bar',
            data: {
                labels: ['Inbound', 'Outbound', 'Log'],
                datasets: [{
                    label: 'Movements',
                    data: movementValues,
                    backgroundColor: ['#10b981', '#f43f5e', '#6366f1'],
                    borderRadius: 8,
                    maxBarThickness: 64
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {legend: {display: false}},
                scales: {y: {beginAtZero: true, ticks: {precision: 0}}}
            }
        });
    }
</script>
</c:if>

<c:if test="${role == 'ADMIN'}">
<script>
    Chart.defaults.font.family = 'Inter, sans-serif';
    Chart.defaults.color = '#94a3b8';

    const lineCtx  = document.getElementById('ordersLineChart').getContext('2d');
    const lineGrad = lineCtx.createLinearGradient(0, 0, 0, 220);
    lineGrad.addColorStop(0, 'rgba(99,102,241,0.18)');
    lineGrad.addColorStop(1, 'rgba(99,102,241,0)');

    new Chart(lineCtx, {
        type: 'line',
        data: {
            labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
            datasets: [{
                label: 'Orders',
                data: [4, 7, 5, 11, 9, 17],
                borderColor: '#6366f1',
                backgroundColor: lineGrad,
                borderWidth: 2.5,
                pointBackgroundColor: '#ffffff',
                pointBorderColor: '#6366f1',
                pointBorderWidth: 2,
                pointRadius: 4,
                pointHoverRadius: 6,
                fill: true,
                tension: 0.42
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: '#1e293b',
                    titleColor: '#94a3b8',
                    bodyColor: '#f1f5f9',
                    padding: 10,
                    cornerRadius: 8,
                    callbacks: { label: ctx => ' ' + ctx.parsed.y + ' orders' }
                }
            },
            scales: {
                x: {
                    grid: { display: false },
                    border: { display: false },
                    ticks: { font: { size: 11, weight: '500' } }
                },
                y: {
                    grid: { color: '#f1f5f9', lineWidth: 1 },
                    border: { display: false, dash: [4, 4] },
                    ticks: { font: { size: 11 }, stepSize: 3 }
                }
            }
        }
    });

    const totalProducts = parseInt('${dashboardStats.totalProducts}') || 0;
    const lowStock      = parseInt('${dashboardStats.lowStockItems}') || 0;
    const inStock       = Math.max(0, totalProducts - lowStock);

    new Chart(document.getElementById('stockPieChart').getContext('2d'), {
        type: 'doughnut',
        data: {
            labels: ['In Stock', 'Low Stock'],
            datasets: [{
                data: [inStock, lowStock],
                backgroundColor: ['#6366f1', '#fbbf24'],
                borderColor: '#ffffff',
                borderWidth: 3,
                hoverOffset: 6
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '72%',
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: '#1e293b',
                    titleColor: '#94a3b8',
                    bodyColor: '#f1f5f9',
                    padding: 10,
                    cornerRadius: 8
                }
            }
        }
    });

    const pendingCount    = parseInt('${dashboardStats.pendingOrders}')    || 0;
    const processingCount = parseInt('${dashboardStats.processingOrders}') || 0;
    const completeCount   = parseInt('${dashboardStats.completedOrders}')  || 0;

    new Chart(document.getElementById('orderStatusChart').getContext('2d'), {
        type: 'bar',
        data: {
            labels: ['Pending', 'Processing', 'Completed'],
            datasets: [{
                label: 'Orders',
                data: [pendingCount, processingCount, completeCount],
                backgroundColor: [
                    'rgba(99,102,241,0.85)',
                    'rgba(251,191,36,0.90)',
                    'rgba(16,185,129,0.90)'
                ],
                borderRadius: 10,
                borderSkipped: false,
                maxBarThickness: 48
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: '#1e293b',
                    titleColor: '#94a3b8',
                    bodyColor: '#f1f5f9',
                    padding: 10,
                    cornerRadius: 8,
                    callbacks: { label: ctx => '  ' + ctx.parsed.y + ' orders' }
                }
            },
            scales: {
                x: {
                    grid: { display: false },
                    border: { display: false },
                    ticks: { font: { size: 11, weight: '600' }, color: '#64748b' }
                },
                y: {
                    grid: { color: '#f1f5f9' },
                    border: { display: false },
                    ticks: { font: { size: 10 }, stepSize: 1, precision: 0 },
                    beginAtZero: true
                }
            }
        }
    });
</script>
</c:if>

</body>
</html>