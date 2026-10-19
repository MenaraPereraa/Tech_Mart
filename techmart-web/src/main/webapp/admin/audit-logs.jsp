<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-100">
<jsp:include page="sidebar.jsp"/>
<main class="ml-64 p-8">
    <h1 class="text-2xl font-bold mb-6">Stock Movement Audit Log</h1>
    <div class="bg-white rounded-2xl border border-slate-200 overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-slate-50">
            <tr>
                <th class="p-4 text-left font-bold text-slate-400 uppercase">Date</th>
                <th class="p-4 text-left font-bold text-slate-400 uppercase">Warehouse</th>
                <th class="p-4 text-left font-bold text-slate-400 uppercase">Type</th>
                <th class="p-4 text-left font-bold text-slate-400 uppercase">Remarks</th>
            </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
            <c:forEach var="m" items="${movements}">
                <tr class="hover:bg-slate-50">
                    <td class="p-4 text-slate-500">${m.timestamp}</td>
                    <td class="p-4 font-semibold">${m.warehouse.name}</td>
                    <td class="p-4">
                        <span class="px-2 py-1 rounded-full text-xs font-bold ${m.type == 'IN' ? 'bg-emerald-100 text-emerald-700' : 'bg-rose-100 text-rose-700'}">${m.type}</span>
                    </td>
                    <td class="p-4 text-slate-600">${m.remarks}</td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</main>
</body>
</html>