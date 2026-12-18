<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Staff Management — TechMart Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"/>
</head>
<body class="bg-slate-50 text-slate-800">
<jsp:include page="sidebar.jsp"/>
<main class="ml-64 min-h-screen">
    <header class="sticky top-0 z-30 bg-white border-b border-slate-200 px-8 h-16 flex items-center">
        <div>
            <p class="text-xs text-slate-400 font-medium">Admin Portal</p>
            <h1 class="text-slate-800 font-bold text-sm">Staff Management</h1>
        </div>
    </header>

    <div class="p-8">
        <nav class="flex items-center gap-2 text-xs text-slate-400 mb-6">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="hover:text-slate-600">Dashboard</a>
            <span>/</span><span class="text-slate-600 font-medium">Staff</span>
        </nav>

        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
            <div class="px-6 py-4 border-b border-slate-100">
                <h2 class="font-bold text-slate-900">Staff Accounts</h2>
                <p class="text-xs text-slate-400 mt-0.5">${staffAccounts.size()} accounts</p>
            </div>
            <table class="w-full text-sm">
                <thead>
                <tr class="bg-slate-50 border-b border-slate-200 text-xs font-bold text-slate-400 uppercase">
                    <th class="px-6 py-3.5 text-left">Username</th>
                    <th class="px-6 py-3.5 text-left">Email</th>
                    <th class="px-6 py-3.5 text-left">Role</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                <c:forEach var="staff" items="${staffAccounts}">
                    <tr class="hover:bg-slate-50/70">
                        <td class="px-6 py-4 font-semibold text-slate-900">${fn:escapeXml(staff.username)}</td>
                        <td class="px-6 py-4 text-slate-600">${fn:escapeXml(staff.email)}</td>
                        <td class="px-6 py-4">
                            <span class="inline-flex px-2.5 py-1 rounded-lg text-xs font-bold bg-indigo-100 text-indigo-700">
                                ${fn:escapeXml(fn:toUpperCase(fn:trim(staff.role.roleName)))}
                            </span>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty staffAccounts}">
                    <tr><td colspan="3" class="px-6 py-16 text-center text-slate-500">No staff accounts found.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>
</body>
</html>
