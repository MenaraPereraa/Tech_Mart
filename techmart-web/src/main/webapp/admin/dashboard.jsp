<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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

<main class="ml-64 min-h-screen">

    <div class="sticky top-0 z-10 bg-white/90 backdrop-blur border-b border-slate-100 px-8 py-4 flex items-center justify-between">
        <div>
            <h1 class="text-xl font-bold text-slate-900 tracking-tight">Dashboard Overview</h1>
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

    <div class="p-8 space-y-8">

        <div class="grid grid-cols-1 md:grid-cols-3 gap-5">

            <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                <div class="w-14 h-14 rounded-2xl bg-indigo-50 flex items-center justify-center shrink-0">
                    <svg class="w-7 h-7 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"/>
                    </svg>
                </div>
                <div class="min-w-0">
                    <p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Total Products</p>
                    <p class="text-3xl font-extrabold text-slate-900 leading-none">
                        <c:choose>
                            <c:when test="${not empty dashboardStats}">${dashboardStats.totalProducts}</c:when>
                            <c:otherwise>0</c:otherwise>
                        </c:choose>
                    </p>
                    <p class="text-xs text-emerald-500 font-medium mt-1.5 flex items-center gap-1">
                        <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 10l7-7m0 0l7 7m-7-7v18"/>
                        </svg>
                        Active in catalogue
                    </p>
                </div>
            </div>

            <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                <div class="w-14 h-14 rounded-2xl bg-emerald-50 flex items-center justify-center shrink-0">
                    <svg class="w-7 h-7 text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M3 3h2l.4 2M7 13h10l4-8H5.4M7 13L5.4 5M7 13l-2.293 2.293c-.63.63-.184 1.707.707 1.707H17m0 0a2 2 0 100 4 2 2 0 000-4zm-8 2a2 2 0 11-4 0 2 2 0 014 0z"/>
                    </svg>
                </div>
                <div class="min-w-0">
                    <p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Total Orders</p>
                    <p class="text-3xl font-extrabold text-slate-900 leading-none">
                        <c:choose>
                            <c:when test="${not empty dashboardStats}">${dashboardStats.totalOrders}</c:when>
                            <c:otherwise>0</c:otherwise>
                        </c:choose>
                    </p>
                    <p class="text-xs text-emerald-500 font-medium mt-1.5 flex items-center gap-1">
                        <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 10l7-7m0 0l7 7m-7-7v18"/>
                        </svg>
                        Orders processed
                    </p>
                </div>
            </div>

            <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 flex items-center gap-5 hover:shadow-md transition-shadow duration-200">
                <div class="w-14 h-14 rounded-2xl bg-amber-50 flex items-center justify-center shrink-0">
                    <svg class="w-7 h-7 text-amber-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/>
                    </svg>
                </div>
                <div class="min-w-0">
                    <p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Items Low on Stock</p>
                    <p class="text-3xl font-extrabold text-slate-900 leading-none">
                        <c:choose>
                            <c:when test="${not empty dashboardStats}">${dashboardStats.lowStockItems}</c:when>
                            <c:otherwise>0</c:otherwise>
                        </c:choose>
                    </p>
                    <p class="text-xs text-amber-500 font-medium mt-1.5 flex items-center gap-1">
                        <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01"/>
                        </svg>
                        Needs attention
                    </p>
                </div>
            </div>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-5">

            <div class="lg:col-span-2 bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                <div class="flex items-start justify-between mb-6">
                    <div>
                        <p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Orders Trend</p>
                        <p class="text-base font-bold text-slate-900">Monthly Orders Overview</p>
                    </div>
                    <span class="text-xs bg-indigo-50 text-indigo-600 font-semibold px-3 py-1 rounded-full">Last 6 months</span>
                </div>
                <div class="relative h-56">
                    <canvas id="ordersLineChart"></canvas>
                </div>
            </div>

            <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                <div class="mb-6">
                    <p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Inventory Health</p>
                    <p class="text-base font-bold text-slate-900">Stock Status</p>
                </div>
                <div class="relative h-44 flex items-center justify-center">
                    <canvas id="stockPieChart"></canvas>
                </div>
                <div class="mt-4 space-y-2">
                    <div class="flex items-center justify-between text-xs">
                        <span class="flex items-center gap-2">
                            <span class="w-2.5 h-2.5 rounded-full bg-indigo-500 inline-block"></span>
                            <span class="text-slate-600 font-medium">In Stock</span>
                        </span>
                        <span class="font-semibold text-slate-800">
                            <c:set var="inStock" value="${dashboardStats.totalProducts - dashboardStats.lowStockItems}"/>
                            ${inStock}
                        </span>
                    </div>
                    <div class="flex items-center justify-between text-xs">
                        <span class="flex items-center gap-2">
                            <span class="w-2.5 h-2.5 rounded-full bg-amber-400 inline-block"></span>
                            <span class="text-slate-600 font-medium">Low Stock</span>
                        </span>
                        <span class="font-semibold text-slate-800">
                            <c:choose>
                                <c:when test="${not empty dashboardStats}">${dashboardStats.lowStockItems}</c:when>
                                <c:otherwise>0</c:otherwise>
                            </c:choose>
                        </span>
                    </div>
                </div>
            </div>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-5">
            <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-6">
                <div class="flex items-start justify-between mb-6">
                    <div>
                        <p class="text-xs font-semibold text-slate-400 uppercase tracking-widest mb-1">Order Breakdown</p>
                        <p class="text-base font-bold text-slate-900">Status Distribution</p>
                    </div>
                </div>
                <div class="relative h-44">
                    <canvas id="orderStatusChart"></canvas>
                </div>
                <div class="mt-4 flex items-center justify-center gap-3 flex-wrap">
                    <span class="flex items-center gap-1.5 text-xs text-slate-600 font-medium">
                        <span class="w-3 h-3 rounded-sm inline-block" style="background:rgba(99,102,241,0.85)"></span>
                        Pending
                        <span class="ml-1 font-bold text-slate-900">
                            <c:choose>
                                <c:when test="${not empty dashboardStats}">${dashboardStats.pendingOrders}</c:when>
                                <c:otherwise>0</c:otherwise>
                            </c:choose>
                        </span>
                    </span>
                    <span class="flex items-center gap-1.5 text-xs text-slate-600 font-medium">
                        <span class="w-3 h-3 rounded-sm inline-block" style="background:rgba(251,191,36,0.90)"></span>
                        Processing
                        <span class="ml-1 font-bold text-slate-900">
                            <c:choose>
                                <c:when test="${not empty dashboardStats}">${dashboardStats.processingOrders}</c:when>
                                <c:otherwise>0</c:otherwise>
                            </c:choose>
                        </span>
                    </span>
                    <span class="flex items-center gap-1.5 text-xs text-slate-600 font-medium">
                        <span class="w-3 h-3 rounded-sm inline-block" style="background:rgba(16,185,129,0.90)"></span>
                        Completed
                        <span class="ml-1 font-bold text-slate-900">
                            <c:choose>
                                <c:when test="${not empty dashboardStats}">${dashboardStats.completedOrders}</c:when>
                                <c:otherwise>0</c:otherwise>
                            </c:choose>
                        </span>
                    </span>
                </div>
            </div>

            <div class="lg:col-span-2 rounded-2xl p-7 flex flex-col justify-between"
                 style="background: linear-gradient(135deg, #312e81 0%, #4338ca 60%, #6366f1 100%);">
                <div>
                    <p class="text-xs font-semibold text-indigo-300 uppercase tracking-widest mb-2">Quick Access</p>
                    <h2 class="text-xl font-bold text-white mb-1">Manage your store</h2>
                    <p class="text-indigo-200 text-sm">Jump into the most common tasks right from here.</p>
                </div>
                <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mt-6">
                    <a href="${pageContext.request.contextPath}/admin/products"
                       class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5">
                        <div class="w-9 h-9 mx-auto mb-2 rounded-lg bg-white/10 group-hover:bg-white/20 flex items-center justify-center transition">
                            <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M12 4v16m8-8H4"/>
                            </svg>
                        </div>
                        <span class="text-white text-xs font-semibold">Add Products</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/stocks"
                       class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5">
                        <div class="w-9 h-9 mx-auto mb-2 rounded-lg bg-white/10 group-hover:bg-white/20 flex items-center justify-center transition">
                            <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M4 7h16M4 12h16M4 17h10"/>
                            </svg>
                        </div>
                        <span class="text-white text-xs font-semibold">Update Stock</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/nfr-metrics"
                       class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5">
                        <div class="w-9 h-9 mx-auto mb-2 rounded-lg bg-white/10 group-hover:bg-white/20 flex items-center justify-center transition">
                            <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/>
                            </svg>
                        </div>
                        <span class="text-white text-xs font-semibold">System Health</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/admin/orders"
                       class="group bg-white/10 hover:bg-white/20 border border-white/10 rounded-xl p-4 text-center transition-all duration-200 hover:-translate-y-0.5">
                        <div class="w-9 h-9 mx-auto mb-2 rounded-lg bg-white/10 group-hover:bg-white/20 flex items-center justify-center transition">
                            <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.75" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/>
                            </svg>
                        </div>
                        <span class="text-white text-xs font-semibold">View Orders</span>
                    </a>
                </div>
            </div>
        </div>

    </div>
</main>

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

</body>
</html>