<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Stocks & Inventory — TechMart Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"/>
    <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="bg-slate-50 text-slate-800 overflow-x-hidden">

<jsp:include page="sidebar.jsp"/>

<main class="ml-64 min-h-screen p-8">
    <div class="flex items-center justify-between mb-8">
        <div>
            <p class="text-xs font-bold text-indigo-600 uppercase tracking-widest mb-1">Management</p>
            <h1 class="text-2xl font-bold text-slate-900">Stocks & Inventory</h1>
        </div>
        <button onclick="openOffcanvas()"
                class="flex items-center gap-2 bg-indigo-600 hover:bg-indigo-700 text-white px-5 py-2.5 rounded-xl font-semibold text-sm transition shadow-lg shadow-indigo-600/20">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/>
            </svg>
            Inbound Stock (GRN)
        </button>
    </div>

    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
        <table class="w-full text-sm" id="stockTable">
            <thead>
            <tr class="bg-slate-50 border-b border-slate-100">
                <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Batch Code</th>
                <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Product</th>
                <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Warehouse</th>
                <th class="px-6 py-3.5 text-left text-xs font-bold text-slate-400 uppercase tracking-wider">Quantity</th>
            </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
            <c:forEach var="s" items="${stocks}">
                <tr class="stock-row">
                    <td class="px-6 py-4 font-mono text-xs font-bold text-indigo-600">${s.batchCode}</td>
                    <td class="px-6 py-4 font-semibold text-slate-900">${s.product.title}</td>
                    <td class="px-6 py-4 text-slate-500">${s.warehouse.name}</td>
                    <td class="px-6 py-4 font-bold">${s.stock} units</td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</main>

<div id="offcanvas-overlay" class="fixed inset-0 bg-slate-900/50 backdrop-blur-sm z-40 hidden opacity-0 transition-opacity duration-300" onclick="closeOffcanvas()"></div>

<div id="offcanvas-panel" class="fixed inset-y-0 right-0 w-[440px] bg-white shadow-2xl z-50 transform translate-x-full transition-transform duration-300 ease-in-out flex flex-col">
    <div class="flex items-center justify-between px-6 py-5 border-b border-slate-100">
        <div>
            <h3 class="font-bold text-slate-900 text-lg">Inbound Stock (GRN)</h3>
            <p class="text-xs text-slate-400 mt-0.5">Fill in the details to receive stock</p>
        </div>
        <button onclick="closeOffcanvas()" class="text-slate-400 hover:text-slate-600 transition p-1 bg-slate-100 rounded-lg">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
        </button>
    </div>

    <div class="flex-1 overflow-y-auto p-6">
        <form id="stockForm" action="${pageContext.request.contextPath}/admin/stock" method="POST" class="space-y-5">
            <input type="hidden" name="action" value="add"/>

            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Product</label>
                <select name="product_id" required class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:ring-2 focus:ring-indigo-500 outline-none">
                    <option value="">— Select Product —</option>
                    <c:forEach var="p" items="${products}">
                        <option value="${p.id}">${p.title}</option>
                    </c:forEach>
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Warehouse</label>
                <select name="warehouse_id" required class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:ring-2 focus:ring-indigo-500 outline-none">
                    <option value="">— Select Warehouse —</option>
                    <c:forEach var="w" items="${warehouses}">
                        <option value="${w.id}">${w.name}</option>
                    </c:forEach>
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Quantity</label>
                <input type="number" name="stock" required placeholder="0" class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:ring-2 focus:ring-indigo-500 outline-none"/>
            </div>

            <div class="grid grid-cols-2 gap-4">
                <div>
                    <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Cost Price (LKR)</label>
                    <input type="number" step="0.01" name="cost_price" required placeholder="0.00" class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:ring-2 focus:ring-indigo-500 outline-none"/>
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Selling Price (LKR)</label>
                    <input type="number" step="0.01" name="selling_price" required placeholder="0.00" class="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:ring-2 focus:ring-indigo-500 outline-none"/>
                </div>
            </div>
            <button type="submit" id="hidden-submit" class="hidden"></button>
        </form>
    </div>

    <div class="p-6 border-t border-slate-100 flex gap-3">
        <button type="button" onclick="closeOffcanvas()"
                class="flex-1 px-4 py-3 border border-slate-200 text-slate-600 hover:bg-slate-50 rounded-xl font-semibold text-sm transition">
            Cancel
        </button>
        <button type="button" onclick="document.getElementById('hidden-submit').click()"
                class="flex-1 px-4 py-3 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl font-semibold text-sm transition shadow-lg shadow-indigo-600/20">
            Receive Stock
        </button>
    </div>
</div>

<script>
    function openOffcanvas() {
        document.getElementById('offcanvas-overlay').classList.remove('hidden');
        setTimeout(() => {
            document.getElementById('offcanvas-overlay').classList.remove('opacity-0');
            document.getElementById('offcanvas-panel').classList.remove('translate-x-full');
        }, 10);
    }
    function closeOffcanvas() {
        document.getElementById('offcanvas-panel').classList.add('translate-x-full');
        document.getElementById('offcanvas-overlay').classList.add('opacity-0');
        setTimeout(() => document.getElementById('offcanvas-overlay').classList.add('hidden'), 300);
    }
</script>
</body>
</html>