<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Reports — TechMart Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"/>
</head>
<body class="bg-slate-50 text-slate-800 antialiased" style="font-family: Inter, sans-serif">
<c:choose>
    <c:when test="${not empty requestScope.reportRole}">
        <c:set var="reportRole" value="${fn:toUpperCase(fn:trim(requestScope.reportRole))}"/>
    </c:when>
    <c:when test="${not empty sessionScope.staffUser.role.roleName}">
        <c:set var="reportRole" value="${fn:toUpperCase(fn:trim(sessionScope.staffUser.role.roleName))}"/>
    </c:when>
    <c:otherwise>
        <c:set var="reportRole" value="${not empty sessionScope.role ? fn:toUpperCase(fn:trim(sessionScope.role)) : ''}"/>
    </c:otherwise>
</c:choose>
<jsp:include page="sidebar.jsp"/>
<main class="ml-64 min-h-screen">
    <header class="sticky top-0 z-30 bg-slate-900/95 backdrop-blur border-b border-slate-800 px-8 py-4 flex items-center justify-between">
        <div>
            <p class="text-xs text-indigo-300/80 font-medium">Admin Portal</p>
            <h1 class="text-xl font-bold text-white tracking-tight">Reports</h1>
        </div>
        <c:if test="${not empty reportRole}">
            <span class="inline-flex items-center gap-2 rounded-full bg-indigo-500/15 border border-indigo-400/30 px-3 py-1 text-xs font-semibold text-indigo-200">
                <span class="h-1.5 w-1.5 rounded-full bg-emerald-400"></span>
                <c:choose>
                    <c:when test="${reportRole eq 'WAREHOUSE_ADMIN'}">Warehouse Admin</c:when>
                    <c:when test="${reportRole eq 'SELLER'}">Seller</c:when>
                    <c:when test="${reportRole eq 'ADMIN'}">Admin</c:when>
                    <c:otherwise><c:out value="${reportRole}"/></c:otherwise>
                </c:choose>
            </span>
        </c:if>
    </header>
    <section class="p-8">
        <nav class="flex items-center gap-2 text-xs text-slate-400 mb-6" aria-label="Breadcrumb">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="hover:text-indigo-600 transition">Dashboard</a>
            <span aria-hidden="true">›</span>
            <span class="text-slate-600 font-medium">Reports</span>
        </nav>
        <div class="relative overflow-hidden rounded-2xl bg-gradient-to-br from-slate-900 via-slate-900 to-indigo-950 px-8 py-7 mb-6 shadow-sm">
            <div class="absolute -right-16 -top-16 h-56 w-56 rounded-full bg-indigo-500/20 blur-3xl"></div>
            <div class="relative flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
                <div>
                    <h2 class="text-2xl font-bold text-white tracking-tight">Download reports</h2>
                    <p class="text-slate-300 text-sm mt-1">Generate formatted PDF exports, scoped to your role.</p>
                </div>
                <div class="flex flex-wrap gap-2">
                    <span class="inline-flex items-center gap-1.5 rounded-full bg-white/10 border border-white/10 px-3 py-1 text-xs font-medium text-slate-200">
                        <svg class="h-3.5 w-3.5 text-indigo-300" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M19.5 14.25v-2.625a3.375 3.375 0 00-3.375-3.375h-1.5A1.125 1.125 0 0113.5 7.125v-1.5a3.375 3.375 0 00-3.375-3.375H8.25m2.25 0H5.625c-.621 0-1.125.504-1.125 1.125v17.25c0 .621.504 1.125 1.125 1.125h12.75c.621 0 1.125-.504 1.125-1.125V11.25a9 9 0 00-9-9z"/></svg>
                        PDF format
                    </span>
                    <span class="inline-flex items-center gap-1.5 rounded-full bg-white/10 border border-white/10 px-3 py-1 text-xs font-medium text-slate-200">
                        <svg class="h-3.5 w-3.5 text-indigo-300" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
                        Generated on demand
                    </span>
                </div>
            </div>
        </div>
        <c:if test="${reportRole ne 'ADMIN' and reportRole ne 'SELLER' and reportRole ne 'WAREHOUSE_ADMIN'}">
            <div class="rounded-2xl border border-dashed border-slate-300 bg-white p-10 text-center">
                <p class="text-sm font-semibold text-slate-700">No reports available</p>
                <p class="text-xs text-slate-500 mt-1">Your account role does not have access to any reports.</p>
            </div>
        </c:if>
        <div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
            <c:if test="${reportRole eq 'ADMIN' or reportRole eq 'SELLER'}">
                <article class="group bg-white rounded-2xl border border-slate-200 shadow-sm p-6 flex flex-col transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:shadow-lg hover:shadow-indigo-100">
                    <div class="flex items-start justify-between">
                        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600 transition group-hover:bg-indigo-600 group-hover:text-white">
                            <svg class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.8"><path stroke-linecap="round" stroke-linejoin="round" d="M15.75 10.5V6a3.75 3.75 0 10-7.5 0v4.5m11.356-1.993l1.263 12c.07.665-.45 1.243-1.119 1.243H4.25a1.125 1.125 0 01-1.12-1.243l1.264-12A1.125 1.125 0 015.513 7.5h12.974c.576 0 1.059.435 1.119 1.007zM8.625 10.5a.375.375 0 11-.75 0 .375.375 0 01.75 0zm7.5 0a.375.375 0 11-.75 0 .375.375 0 01.75 0z"/></svg>
                        </div>
                        <div class="flex gap-1.5">
                            <span class="rounded-md bg-slate-100 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-slate-600">Admin</span>
                            <span class="rounded-md bg-indigo-50 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-indigo-700">Seller</span>
                        </div>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mt-4">Orders</h3>
                    <p class="text-sm text-slate-500 mt-1.5 mb-4 flex-1">Order history and fulfillment status.</p>
                    <div class="mb-5 flex flex-wrap gap-1.5">
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">ID</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Date</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Quantity</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Status</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=orders" class="inline-flex items-center justify-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-400 focus:ring-offset-2 px-4 py-2.5 text-sm font-semibold text-white transition">
                        <svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M3 16.5v2.25A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75V16.5M16.5 12L12 16.5m0 0L7.5 12m4.5 4.5V3"/></svg>
                        Download PDF
                    </a>
                </article>
            </c:if>
            <c:if test="${reportRole eq 'ADMIN' or reportRole eq 'SELLER'}">
                <article class="group bg-white rounded-2xl border border-slate-200 shadow-sm p-6 flex flex-col transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:shadow-lg hover:shadow-indigo-100">
                    <div class="flex items-start justify-between">
                        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600 transition group-hover:bg-indigo-600 group-hover:text-white">
                            <svg class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.8"><path stroke-linecap="round" stroke-linejoin="round" d="M21 7.5l-9-5.25L3 7.5m18 0l-9 5.25m9-5.25v9l-9 5.25M3 7.5l9 5.25M3 7.5v9l9 5.25m0-9v9"/></svg>
                        </div>
                        <div class="flex gap-1.5">
                            <span class="rounded-md bg-slate-100 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-slate-600">Admin</span>
                            <span class="rounded-md bg-indigo-50 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-indigo-700">Seller</span>
                        </div>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mt-4">Products</h3>
                    <p class="text-sm text-slate-500 mt-1.5 mb-4 flex-1">Product catalogue and availability.</p>
                    <div class="mb-5 flex flex-wrap gap-1.5">
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Brand</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Price</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Stock</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Active</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=products" class="inline-flex items-center justify-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-400 focus:ring-offset-2 px-4 py-2.5 text-sm font-semibold text-white transition">
                        <svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M3 16.5v2.25A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75V16.5M16.5 12L12 16.5m0 0L7.5 12m4.5 4.5V3"/></svg>
                        Download PDF
                    </a>
                </article>
            </c:if>
            <c:if test="${reportRole eq 'ADMIN' or reportRole eq 'WAREHOUSE_ADMIN'}">
                <article class="group bg-white rounded-2xl border border-slate-200 shadow-sm p-6 flex flex-col transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:shadow-lg hover:shadow-indigo-100">
                    <div class="flex items-start justify-between">
                        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600 transition group-hover:bg-indigo-600 group-hover:text-white">
                            <svg class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.8"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 21h19.5M3.75 21V8.25L12 3l8.25 5.25V21M9 21v-6h6v6"/></svg>
                        </div>
                        <div class="flex gap-1.5">
                            <span class="rounded-md bg-slate-100 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-slate-600">Admin</span>
                            <span class="rounded-md bg-sky-50 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-sky-700">Warehouse Admin</span>
                        </div>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mt-4">Warehouses</h3>
                    <p class="text-sm text-slate-500 mt-1.5 mb-4 flex-1">Warehouse locations and active status.</p>
                    <div class="mb-5 flex flex-wrap gap-1.5">
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Name</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Location</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Active count</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=warehouses" class="inline-flex items-center justify-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-400 focus:ring-offset-2 px-4 py-2.5 text-sm font-semibold text-white transition">
                        <svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M3 16.5v2.25A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75V16.5M16.5 12L12 16.5m0 0L7.5 12m4.5 4.5V3"/></svg>
                        Download PDF
                    </a>
                </article>
            </c:if>
            <c:if test="${reportRole eq 'ADMIN' or reportRole eq 'WAREHOUSE_ADMIN'}">
                <article class="group bg-white rounded-2xl border border-slate-200 shadow-sm p-6 flex flex-col transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:shadow-lg hover:shadow-indigo-100">
                    <div class="flex items-start justify-between">
                        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600 transition group-hover:bg-indigo-600 group-hover:text-white">
                            <svg class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.8"><path stroke-linecap="round" stroke-linejoin="round" d="M20.25 7.5l-.625 10.632a2.25 2.25 0 01-2.247 2.118H6.622a2.25 2.25 0 01-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125z"/></svg>
                        </div>
                        <div class="flex gap-1.5">
                            <span class="rounded-md bg-slate-100 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-slate-600">Admin</span>
                            <span class="rounded-md bg-sky-50 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-sky-700">Warehouse Admin</span>
                        </div>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mt-4">Stock</h3>
                    <p class="text-sm text-slate-500 mt-1.5 mb-4 flex-1">Warehouse inventory batches and quantities.</p>
                    <div class="mb-5 flex flex-wrap gap-1.5">
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Batch</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Quantity</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Cost &amp; price</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=stock" class="inline-flex items-center justify-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-400 focus:ring-offset-2 px-4 py-2.5 text-sm font-semibold text-white transition">
                        <svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M3 16.5v2.25A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75V16.5M16.5 12L12 16.5m0 0L7.5 12m4.5 4.5V3"/></svg>
                        Download PDF
                    </a>
                </article>
            </c:if>
            <c:if test="${reportRole eq 'ADMIN' or reportRole eq 'WAREHOUSE_ADMIN'}">
                <article class="group bg-white rounded-2xl border border-slate-200 shadow-sm p-6 flex flex-col transition duration-200 hover:-translate-y-0.5 hover:border-indigo-300 hover:shadow-lg hover:shadow-indigo-100">
                    <div class="flex items-start justify-between">
                        <div class="flex h-11 w-11 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600 transition group-hover:bg-indigo-600 group-hover:text-white">
                            <svg class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.8"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75L11.25 15 15 9.75m-3-7.036A11.959 11.959 0 013.598 6 11.99 11.99 0 003 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285z"/></svg>
                        </div>
                        <div class="flex gap-1.5">
                            <span class="rounded-md bg-slate-100 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-slate-600">Admin</span>
                            <span class="rounded-md bg-sky-50 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-sky-700">Warehouse Admin</span>
                        </div>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900 mt-4">Audit</h3>
                    <p class="text-sm text-slate-500 mt-1.5 mb-4 flex-1">Recorded stock movements and changes.</p>
                    <div class="mb-5 flex flex-wrap gap-1.5">
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Timestamp</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Type</span>
                        <span class="rounded-full bg-slate-50 border border-slate-200 px-2.5 py-0.5 text-[11px] text-slate-500">Remarks</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=audit" class="inline-flex items-center justify-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-400 focus:ring-offset-2 px-4 py-2.5 text-sm font-semibold text-white transition">
                        <svg class="h-4 w-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M3 16.5v2.25A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75V16.5M16.5 12L12 16.5m0 0L7.5 12m4.5 4.5V3"/></svg>
                        Download PDF
                    </a>
                </article>
            </c:if>
        </div>
    </section>
</main>
</body>
</html>
