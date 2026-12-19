<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="staffRole" value="${not empty sessionScope.staffUser.role.roleName ? fn:toUpperCase(fn:trim(sessionScope.staffUser.role.roleName)) : not empty sessionScope.role ? fn:toUpperCase(fn:trim(sessionScope.role)) : ''}" scope="page"/>
<!DOCTYPE html>
<html>
<head>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-100">
<jsp:include page="sidebar.jsp"/>
<main class="ml-64 p-8">
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <h1 class="text-2xl font-bold">Stock Movement Audit Log</h1>
        <div class="flex flex-col sm:flex-row gap-3">
            <input type="search" data-list-search="audit-logs" placeholder="Search audit logs…"
                   class="px-4 py-2.5 bg-white border border-slate-200 rounded-xl text-sm outline-none focus:ring-2 focus:ring-indigo-500"/>
            <select data-list-filter="audit-logs" data-filter-field="type"
                    class="px-4 py-2.5 bg-white border border-slate-200 rounded-xl text-sm outline-none focus:ring-2 focus:ring-indigo-500">
                <option value="">All Movement Types</option>
                <option value="IN">Inbound</option>
                <option value="OUT">Outbound</option>
                <option value="LOG">Log</option>
            </select>
            <c:if test="${staffRole eq 'WAREHOUSE_ADMIN' or staffRole eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=audit"
                   target="_blank" rel="noopener"
                   class="inline-flex items-center justify-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 px-4 py-2.5 text-sm font-semibold text-white transition">
                    View PDF
                </a>
            </c:if>
        </div>
    </div>
    <div data-list-page="audit-logs" class="bg-white rounded-2xl border border-slate-200 overflow-hidden">
        <div class="px-6 py-3 border-b border-slate-100">
            <p data-list-count="audit-logs" class="text-sm text-slate-500">${movements.size()} stock movements</p>
        </div>
        <table class="w-full text-sm">
            <thead class="bg-slate-50">
            <tr>
                <th class="p-4 text-left font-bold text-slate-400">Date</th>
                <th class="p-4 text-left font-bold text-slate-400">Warehouse</th>
                <th class="p-4 text-left font-bold text-slate-400">Type</th>
                <th class="p-4 text-left font-bold text-slate-400">Remarks</th>
            </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
            <c:forEach var="m" items="${movements}">
                <tr data-list-item data-search="${m.timestamp} ${fn:escapeXml(m.warehouse.name)} ${m.type} ${fn:escapeXml(m.remarks)} ${empty m.product ? '' : fn:escapeXml(m.product.title)}"
                    data-type="${fn:escapeXml(m.type)}" class="hover:bg-slate-50">
                    <td class="p-4 text-slate-500">${m.timestamp}</td>
                    <td class="p-4 font-semibold">${m.warehouse.name}</td>
                    <td class="p-4">
                        <c:set var="movementType" value="${fn:toUpperCase(fn:trim(m.type))}"/>
                        <span class="px-2 py-1 rounded-full text-xs font-bold ${movementType == 'IN' ? 'bg-emerald-100 text-emerald-700' : movementType == 'OUT' ? 'bg-rose-100 text-rose-700' : 'bg-indigo-100 text-indigo-700'}">
                            <c:choose>
                                <c:when test="${movementType == 'IN'}">Inbound</c:when>
                                <c:when test="${movementType == 'OUT'}">Outbound</c:when>
                                <c:when test="${movementType == 'LOG'}">Log</c:when>
                                <c:otherwise><c:out value="${fn:toLowerCase(m.type)}"/></c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td class="p-4 text-slate-600">${m.remarks}</td>
                </tr>
            </c:forEach>
            <tr data-list-empty>
                <td colspan="4" class="p-12 text-center text-slate-500">No stock movements recorded.</td>
            </tr>
            </tbody>
        </table>
        <div data-list-no-results class="hidden py-8 text-center text-slate-500">No audit entries match your search or filter.</div>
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
</main>
<script src="${pageContext.request.contextPath}/js/list-tools.js"></script>
</body>
</html>