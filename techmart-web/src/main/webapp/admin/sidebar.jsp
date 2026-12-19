<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="staffRole" value="${not empty sessionScope.staffUser.role.roleName ? fn:toUpperCase(fn:trim(sessionScope.staffUser.role.roleName)) : not empty sessionScope.role ? fn:toUpperCase(fn:trim(sessionScope.role)) : ''}"/>

<aside class="fixed inset-y-0 left-0 bg-[#0f1629] w-64 flex flex-col z-50 shadow-xl">

    <div class="flex items-center gap-3 h-16 px-6 border-b border-white/10">
        <div class="w-8 h-8 bg-indigo-500 rounded-lg flex items-center justify-center flex-shrink-0">
            <svg class="w-5 h-5 text-white" fill="currentColor" viewBox="0 0 20 20">
                <path d="M4 3a2 2 0 100 4h12a2 2 0 100-4H4z"/>
                <path fill-rule="evenodd" d="M3 8h14v7a2 2 0 01-2 2H5a2 2 0 01-2-2V8zm5 3a1 1 0 011-1h2a1 1 0 110 2h-2a1 1 0 01-1-1z" clip-rule="evenodd"/>
            </svg>
        </div>
        <span class="font-bold text-lg text-white tracking-tight">TechMart</span>
    </div>

    <nav class="flex-grow overflow-y-auto px-3 py-5 space-y-1">

        <p class="px-3 text-xs font-bold text-slate-500 uppercase tracking-widest mb-3">Overview</p>

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('dashboard') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"/>
            </svg>
            Dashboard
        </a>

        <div class="pt-4 pb-1">
            <p class="px-3 text-xs font-bold text-slate-500 uppercase tracking-widest mb-3">My Store</p>
        </div>

        <c:if test="${staffRole == 'ADMIN' or staffRole == 'SELLER'}">
        <a href="${pageContext.request.contextPath}/admin/products"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
          ${pageContext.request.servletPath.contains('products') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
            </svg>
            <c:choose>
                <c:when test="${staffRole == 'SELLER'}">Products</c:when>
                <c:otherwise>My Products</c:otherwise>
            </c:choose>
        </a>
        </c:if>

        <c:if test="${staffRole == 'ADMIN' or staffRole == 'WAREHOUSE_ADMIN'}">
        <a href="${pageContext.request.contextPath}/admin/warehouses"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('warehouses') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"/>
            </svg>
            Warehouses
        </a>
        </c:if>

        <c:if test="${staffRole == 'ADMIN' or staffRole == 'WAREHOUSE_ADMIN'}">
        <a href="${pageContext.request.contextPath}/admin/audit-logs"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('audit-logs') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"/>
            </svg>
            Audit Logs
        </a>
        </c:if>

        <c:if test="${staffRole == 'ADMIN' or staffRole == 'SELLER' or staffRole == 'WAREHOUSE_ADMIN'}">
        <a href="${pageContext.request.contextPath}/admin/stock"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('stocks') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 8h14M5 8a2 2 0 110-4h14a2 2 0 110 4M5 8v10a2 2 0 002 2h10a2 2 0 002-2V8m-9 4h4"/>
            </svg>
            Stock & Inventory
        </a>
        </c:if>

        <c:if test="${staffRole == 'ADMIN' or staffRole == 'SELLER'}">
        <div class="pt-4 pb-1">
            <p class="px-3 text-xs font-bold text-slate-500 uppercase tracking-widest mb-3">Sales</p>
        </div>

        <a href="${pageContext.request.contextPath}/admin/orders"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('orders') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01"/>
            </svg>
            Orders
            <c:if test="${pendingOrders > 0}">
                <span class="ml-auto text-xs font-bold bg-rose-500 text-white px-2 py-0.5 rounded-full">${pendingOrders}</span>
            </c:if>
        </a>

        </c:if>

        <c:if test="${staffRole == 'ADMIN'}">
        <a href="${pageContext.request.contextPath}/admin/staff"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('staff') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"/>
            </svg>
            Staff Management
        </a>

        <div class="pt-4 pb-1">
            <p class="px-3 text-xs font-bold text-slate-500 uppercase tracking-widest mb-3">System</p>
        </div>

        <a href="${pageContext.request.contextPath}/admin/nfr-metrics"
           class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition
                  ${pageContext.request.servletPath.contains('nfr-metrics') ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/30' : 'text-slate-400 hover:bg-white/8 hover:text-white'}">
            <svg class="w-5 h-5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 3v2m6-2v2M9 19v2m6-2v2M5 9H3m2 6H3m18-6h-2m2 6h-2M7 19h10a2 2 0 002-2V7a2 2 0 00-2-2H7a2 2 0 00-2 2v10a2 2 0 002 2zM9 9h6v6H9V9z"/>
            </svg>
            System Health (NFR)
        </a>
        </c:if>

    </nav>

    <div class="border-t border-white/10 p-4 space-y-3">
        <div class="flex items-center gap-3 px-1">
            <div class="w-9 h-9 rounded-full bg-indigo-500/20 border border-indigo-500/30 flex items-center justify-center flex-shrink-0">
                <span class="text-indigo-300 font-bold text-sm">
                    <c:choose>
                        <c:when test="${not empty sessionScope.username}">${fn:toUpperCase(fn:substring(sessionScope.username, 0, 1))}</c:when>
                        <c:otherwise>U</c:otherwise>
                    </c:choose>
                </span>
            </div>
            <div class="min-w-0">
                <p class="text-sm font-semibold text-white truncate">
                    ${not empty sessionScope.username ? fn:escapeXml(sessionScope.username) : 'User'}
                </p>
                <p class="text-xs text-slate-500">
                    <c:choose>
                        <c:when test="${staffRole == 'WAREHOUSE_ADMIN'}">Warehouse Admin</c:when>
                        <c:when test="${staffRole == 'SELLER'}">Seller</c:when>
                        <c:when test="${staffRole == 'ADMIN'}">Admin</c:when>
                        <c:when test="${staffRole == 'BUYER'}">Buyer</c:when>
                        <c:otherwise>Staff</c:otherwise>
                    </c:choose>
                </p>
            </div>
        </div>

        <a href="${pageContext.request.contextPath}/AdminLogoutServlet"
           class="flex items-center justify-center gap-2 w-full px-4 py-2 bg-white/5 hover:bg-red-500/15 text-slate-400 hover:text-red-400 border border-white/10 hover:border-red-500/30 rounded-xl text-sm font-semibold transition">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/>
            </svg>
            Logout
        </a>
    </div></aside>