<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="staffRole" value="${fn:toUpperCase(fn:trim(sessionScope.role))}" scope="page"/>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Warehouses — TechMart Seller</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"/>
    <style>
        body { font-family: 'Inter', sans-serif; }
        .hover\:bg-white\/8:hover { background-color: rgba(255,255,255,0.08); }
    </style>
</head>
<body class="bg-slate-100 text-slate-800">

<jsp:include page="sidebar.jsp"/>

<main class="ml-64 min-h-screen">

    <header class="bg-[#0f1629] h-16 flex items-center px-8 gap-4 sticky top-0 z-40 shadow-md">
        <div>
            <p class="text-xs text-slate-500 font-medium">Seller Portal</p>
            <h2 class="text-white font-semibold text-sm leading-tight">Warehouses</h2>
        </div>
        <div class="ml-auto flex items-center gap-3">
            <div class="flex items-center gap-2 bg-white/8 border border-white/10 rounded-xl px-3 py-2 text-sm text-slate-400 w-56">
                <svg class="w-4 h-4 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                </svg>
                <input type="search" data-list-search="warehouses" placeholder="Search warehouses…"
                       class="bg-transparent text-xs text-white outline-none w-full placeholder-slate-400"/>
            </div>
            <c:choose>
                <c:when test="${staffRole eq 'ADMIN'}">
                    <span class="inline-flex items-center px-3 py-2 rounded-xl bg-amber-100 text-amber-700 text-xs font-bold">Read-only</span>
                </c:when>
                <c:otherwise>
                    <button onclick="openModal('addModal')"
                            class="flex items-center gap-2 bg-indigo-600 hover:bg-indigo-500 text-white px-4 py-2 rounded-xl font-semibold text-sm transition shadow-lg shadow-indigo-600/30">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/>
                        </svg>
                        Add Warehouse
                    </button>
                </c:otherwise>
            </c:choose>
        </div>
    </header>

    <div class="p-8">

        <nav class="flex items-center gap-2 text-xs text-slate-400 mb-6">
            <a href="${pageContext.request.contextPath}/seller/dashboard" class="hover:text-slate-600 transition">Dashboard</a>
            <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"/></svg>
            <span class="text-slate-600 font-medium">Warehouses</span>
        </nav>

        <div class="mb-8">
            <h1 class="text-2xl font-bold text-slate-900">Warehouse Management</h1>
            <p class="text-slate-500 text-sm mt-1">Manage your storage locations and track inventory across sites.</p>
        </div>

        <div class="grid grid-cols-3 gap-5 mb-8">
            <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm flex items-center gap-4">
                <div class="w-12 h-12 bg-indigo-50 rounded-xl flex items-center justify-center flex-shrink-0">
                    <svg class="w-6 h-6 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5"/>
                    </svg>
                </div>
                <div>
                    <p class="text-xs font-bold text-slate-400 uppercase tracking-widest">Total</p>
                    <p class="text-3xl font-bold text-slate-900">${warehouses.size()}</p>
                </div>
            </div>

            <c:set var="activeCount" value="0"/>
            <c:forEach var="w" items="${warehouses}">
                <c:if test="${w.active}"><c:set var="activeCount" value="${activeCount + 1}"/></c:if>
            </c:forEach>

            <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm flex items-center gap-4">
                <div class="w-12 h-12 bg-emerald-50 rounded-xl flex items-center justify-center flex-shrink-0">
                    <svg class="w-6 h-6 text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                    </svg>
                </div>
                <div>
                    <p class="text-xs font-bold text-slate-400 uppercase tracking-widest">Active</p>
                    <p class="text-3xl font-bold text-emerald-600">${activeCount}</p>
                </div>
            </div>

            <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm flex items-center gap-4">
                <div class="w-12 h-12 bg-rose-50 rounded-xl flex items-center justify-center flex-shrink-0">
                    <svg class="w-6 h-6 text-rose-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18.364 18.364A9 9 0 005.636 5.636m12.728 12.728A9 9 0 015.636 5.636m12.728 12.728L5.636 5.636"/>
                    </svg>
                </div>
                <div>
                    <p class="text-xs font-bold text-slate-400 uppercase tracking-widest">Inactive</p>
                    <p class="text-3xl font-bold text-rose-500">${warehouses.size() - activeCount}</p>
                </div>
            </div>
        </div>

        <c:if test="${not empty message}">
            <div class="mb-6 flex items-center gap-3 bg-emerald-50 border border-emerald-200 text-emerald-800 px-5 py-3.5 rounded-xl text-sm font-medium">
                <svg class="w-5 h-5 text-emerald-500 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/>
                </svg>
                    ${message}
            </div>
        </c:if>

        <div data-list-page="warehouses" class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
            <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
                <div>
                    <h2 class="font-bold text-slate-900">Your Warehouses</h2>
                    <p class="text-xs text-slate-400 mt-0.5" data-list-count="warehouses">${warehouses.size()} location<c:if test="${warehouses.size() != 1}">s</c:if> registered</p>
                </div>
                <div class="flex items-center gap-1 bg-slate-100 p-1 rounded-xl">
                    <button type="button" data-list-filter="warehouses" data-filter-field="status" data-filter-value="all" aria-pressed="true" class="px-3 py-1.5 text-xs font-semibold bg-white text-slate-700 rounded-lg shadow-sm">All</button>
                    <button type="button" data-list-filter="warehouses" data-filter-field="status" data-filter-value="active" aria-pressed="false" class="px-3 py-1.5 text-xs font-semibold text-slate-500 hover:text-slate-700 transition rounded-lg">Active</button>
                    <button type="button" data-list-filter="warehouses" data-filter-field="status" data-filter-value="inactive" aria-pressed="false" class="px-3 py-1.5 text-xs font-semibold text-slate-500 hover:text-slate-700 transition rounded-lg">Inactive</button>
                </div>
            </div>

            <c:choose>
                <c:when test="${empty warehouses}">
                    <div data-list-empty class="text-center py-24">
                        <div class="w-16 h-16 bg-slate-100 rounded-2xl flex items-center justify-center mx-auto mb-4">
                            <svg class="w-8 h-8 text-slate-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5"/>
                            </svg>
                        </div>
                        <p class="text-slate-700 font-semibold">No warehouses yet</p>
                        <p class="text-slate-400 text-sm mt-1 mb-5">
                            ${staffRole eq 'ADMIN' ? 'Warehouse locations will appear here once they are configured.' : 'Add your first warehouse to start managing inventory.'}
                        </p>
                        <c:if test="${staffRole ne 'ADMIN'}">
                        <button onclick="openModal('addModal')"
                                class="inline-flex items-center gap-2 bg-indigo-600 hover:bg-indigo-700 text-white px-5 py-2.5 rounded-xl font-semibold text-sm transition shadow-lg shadow-indigo-600/20">
                            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/>
                            </svg>
                            Add Warehouse
                        </button>
                        </c:if>
                    </div>
                </c:when>
                <c:otherwise>
                    <div data-list-empty class="hidden py-8 text-center text-slate-500">No warehouses available.</div>
                    <table class="w-full text-sm">
                        <thead>
                        <tr class="bg-slate-50 border-b border-slate-200">
                            <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">ID</th>
                            <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Warehouse</th>
                            <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Location</th>
                            <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Status</th>
                            <th class="px-6 py-3.5 text-right text-xs font-bold text-slate-400 uppercase tracking-wider">${staffRole eq 'ADMIN' ? 'Access' : 'Actions'}</th>
                        </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100">
                        <c:forEach var="w" items="${warehouses}">
                            <tr data-list-item data-search="${w.id} ${fn:escapeXml(w.name)} ${fn:escapeXml(w.location)}"
                                data-status="${w.active ? 'active' : 'inactive'}" class="hover:bg-slate-50/70 transition">
                                <td class="px-6 py-4">
                                    <span class="font-mono text-xs bg-slate-100 text-slate-500 px-2 py-1 rounded-lg">#${w.id}</span>
                                </td>
                                <td class="px-6 py-4">
                                    <div class="flex items-center gap-3">
                                        <div class="w-8 h-8 bg-indigo-50 rounded-lg flex items-center justify-center flex-shrink-0">
                                            <svg class="w-4 h-4 text-indigo-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5"/>
                                            </svg>
                                        </div>
                                        <span class="font-semibold text-slate-900">${w.name}</span>
                                    </div>
                                </td>
                                <td class="px-6 py-4">
                                    <div class="flex items-center gap-1.5 text-slate-500">
                                        <svg class="w-3.5 h-3.5 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/>
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"/>
                                        </svg>
                                            ${w.location}
                                    </div>
                                </td>
                                <td class="px-6 py-4">
                                    <c:choose>
                                        <c:when test="${w.active}">
                                            <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-700">
                                                <span class="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-pulse"></span>
                                                Active
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-slate-100 text-slate-500">
                                                <span class="w-1.5 h-1.5 rounded-full bg-slate-400"></span>
                                                Inactive
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="px-6 py-4">
                                    <c:choose>
                                        <c:when test="${staffRole eq 'ADMIN'}">
                                            <div class="text-right">
                                                <span class="inline-flex items-center px-2.5 py-1 rounded-lg bg-amber-100 text-amber-700 text-xs font-bold">Read-only</span>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                    <div class="flex items-center justify-end gap-2 transition">
                                        <button onclick="openEditModal(${w.id}, '${w.name}', '${w.location}')"
                                                class="flex items-center gap-1.5 text-xs font-semibold text-indigo-600 hover:text-indigo-800 hover:bg-indigo-50 px-3 py-1.5 rounded-lg transition">
                                            <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                            </svg>
                                            Edit
                                        </button>
                                            <%-- FIX: action=toggle, posts to /admin/warehouses, sends new boolean status --%>
                                        <form action="${pageContext.request.contextPath}/admin/warehouses" method="POST" class="inline">
                                            <input type="hidden" name="action" value="toggle"/>
                                            <input type="hidden" name="id" value="${w.id}"/>
                                            <input type="hidden" name="status" value="${!w.active}"/>
                                            <button type="submit"
                                                    class="flex items-center gap-1.5 text-xs font-semibold px-3 py-1.5 rounded-lg transition
                                                           ${w.active ? 'text-amber-600 hover:text-amber-800 hover:bg-amber-50' : 'text-emerald-600 hover:text-emerald-800 hover:bg-emerald-50'}">
                                                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                          d="${w.active ? 'M18.364 18.364A9 9 0 005.636 5.636m12.728 12.728A9 9 0 015.636 5.636m12.728 12.728L5.636 5.636' : 'M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z'}"/>
                                                </svg>
                                                    ${w.active ? 'Deactivate' : 'Activate'}
                                            </button>
                                        </form>
                                    </div>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                    <div data-list-no-results class="hidden py-8 text-center text-slate-500">No warehouses match your search or filter.</div>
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
                </c:otherwise>
            </c:choose>
        </div>

    </div>
</main>

<c:if test="${staffRole ne 'ADMIN'}">
<%-- Add Warehouse Modal --%>
<div id="addModal" class="hidden fixed inset-0 bg-[#0f1629]/70 backdrop-blur-sm z-50 items-center justify-center">
    <div class="bg-white rounded-2xl shadow-2xl w-full max-w-md mx-4 overflow-hidden">
        <div class="flex items-center justify-between px-6 py-5 border-b border-slate-100">
            <div class="flex items-center gap-3">
                <div class="w-9 h-9 bg-indigo-50 rounded-xl flex items-center justify-center">
                    <svg class="w-5 h-5 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/>
                    </svg>
                </div>
                <h3 class="font-bold text-slate-900 text-lg">New Warehouse</h3>
            </div>
            <button onclick="closeModal('addModal')" class="text-slate-400 hover:text-slate-600 transition p-1 rounded-lg hover:bg-slate-100">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>
        <%-- FIX: action=add, posts to /admin/warehouses --%>
        <form action="${pageContext.request.contextPath}/admin/warehouses" method="POST" class="p-6 space-y-5">
            <input type="hidden" name="action" value="add"/>
            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">
                    Warehouse Name <span class="text-rose-500">*</span>
                </label>
                <input type="text" name="name" required
                       placeholder="e.g. Colombo North Hub"
                       class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
            </div>
            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">
                    Location <span class="text-rose-500">*</span>
                </label>
                <input type="text" name="location" required
                       placeholder="e.g. Colombo, Sri Lanka"
                       class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
            </div>
            <div class="flex gap-3 pt-2">
                <button type="button" onclick="closeModal('addModal')"
                        class="flex-1 px-4 py-3 border border-slate-200 text-slate-600 hover:bg-slate-50 rounded-xl font-semibold text-sm transition">
                    Cancel
                </button>
                <button type="submit"
                        class="flex-1 px-4 py-3 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl font-semibold text-sm transition shadow-lg shadow-indigo-600/20">
                    Add Warehouse
                </button>
            </div>
        </form>
    </div>
</div>

<%-- Edit Warehouse Modal --%>
<div id="editModal" class="hidden fixed inset-0 bg-[#0f1629]/70 backdrop-blur-sm z-50 items-center justify-center">
    <div class="bg-white rounded-2xl shadow-2xl w-full max-w-md mx-4 overflow-hidden">
        <div class="flex items-center justify-between px-6 py-5 border-b border-slate-100">
            <div class="flex items-center gap-3">
                <div class="w-9 h-9 bg-indigo-50 rounded-xl flex items-center justify-center">
                    <svg class="w-5 h-5 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                    </svg>
                </div>
                <h3 class="font-bold text-slate-900 text-lg">Edit Warehouse</h3>
            </div>
            <button onclick="closeModal('editModal')" class="text-slate-400 hover:text-slate-600 transition p-1 rounded-lg hover:bg-slate-100">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>
        <%-- FIX: action=update (matches servlet), posts to /admin/warehouses --%>
        <form action="${pageContext.request.contextPath}/admin/warehouses" method="POST" class="p-6 space-y-5">
            <input type="hidden" name="action" value="update"/>
            <input type="hidden" name="id" id="edit_id"/>
            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">
                    Warehouse Name <span class="text-rose-500">*</span>
                </label>
                <input type="text" name="name" id="edit_name" required
                       class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
            </div>
            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">
                    Location <span class="text-rose-500">*</span>
                </label>
                <input type="text" name="location" id="edit_location" required
                       class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
            </div>
            <div class="flex gap-3 pt-2">
                <button type="button" onclick="closeModal('editModal')"
                        class="flex-1 px-4 py-3 border border-slate-200 text-slate-600 hover:bg-slate-50 rounded-xl font-semibold text-sm transition">
                    Cancel
                </button>
                <button type="submit"
                        class="flex-1 px-4 py-3 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl font-semibold text-sm transition shadow-lg shadow-indigo-600/20">
                    Save Changes
                </button>
            </div>
        </form>
    </div>
</div>

 </c:if>

<script>
    function openModal(id) {
        document.getElementById(id).classList.remove('hidden');
        document.getElementById(id).classList.add('flex');
    }
    function closeModal(id) {
        document.getElementById(id).classList.remove('flex');
        document.getElementById(id).classList.add('hidden');
    }
    function openEditModal(id, name, location) {
        document.getElementById('edit_id').value = id;
        document.getElementById('edit_name').value = name;
        document.getElementById('edit_location').value = location;
        openModal('editModal');
    }
    document.querySelectorAll('[id$="Modal"]').forEach(modal => {
        modal.addEventListener('click', function(e) {
            if (e.target === this) closeModal(this.id);
        });
    });
</script>
<script src="${pageContext.request.contextPath}/js/list-tools.js"></script>

</body>
</html>
