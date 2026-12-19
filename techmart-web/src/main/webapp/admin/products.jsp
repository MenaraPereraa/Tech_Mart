<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Product Management — TechMart Admin</title>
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
<c:set var="staffRole" value="${not empty sessionScope.staffUser.role.roleName ? fn:toUpperCase(fn:trim(sessionScope.staffUser.role.roleName)) : not empty sessionScope.role ? fn:toUpperCase(fn:trim(sessionScope.role)) : ''}" scope="page"/>

<jsp:include page="sidebar.jsp"/>

<main class="ml-64 min-h-screen flex flex-col">

    <header class="sticky top-0 z-30 bg-white border-b border-slate-200 px-8 h-16 flex items-center gap-4 shadow-sm">
        <div class="flex-1">
            <p class="text-xs text-slate-400 font-medium">Admin Portal</p>
            <h2 class="text-slate-800 font-bold text-sm leading-tight">Product Catalog</h2>
        </div>
        <div class="flex items-center gap-2 bg-slate-50 border border-slate-200 rounded-xl px-3 py-2 w-64 focus-within:ring-2 focus-within:ring-blue-500 focus-within:border-blue-400 transition">
            <i class="bi bi-search text-slate-400 text-sm"></i>
            <input data-list-search="admin-products" type="search" placeholder="Search products…"
                   class="bg-transparent text-sm text-slate-700 outline-none w-full placeholder-slate-400"
                   />
        </div>
        <c:if test="${staffRole ne 'ADMIN'}">
            <button onclick="openPanel('add')"
                    class="flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-xl font-semibold text-sm transition shadow-md shadow-blue-600/20">
                <i class="bi bi-plus-lg"></i>
                Add Product
            </button>
        </c:if>
        <c:if test="${staffRole eq 'SELLER' or staffRole eq 'ADMIN'}">
            <a href="${pageContext.request.contextPath}/admin/reports/pdf?type=products"
               target="_blank" rel="noopener"
               class="inline-flex items-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 px-4 py-2 text-sm font-semibold text-white transition">
                <i class="bi bi-file-earmark-pdf"></i> View PDF
            </a>
        </c:if>
    </header>

    <div class="p-8 flex-1">

        <nav class="flex items-center gap-2 text-xs text-slate-400 mb-6">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="hover:text-slate-600 transition">Dashboard</a>
            <i class="bi bi-chevron-right text-slate-300 text-[10px]"></i>
            <span class="text-slate-600 font-medium">Products</span>
        </nav>

        <div class="flex items-start justify-between mb-8">
            <div>
                <h1 class="text-2xl font-bold text-slate-900">Product Catalog</h1>
                <p class="text-slate-500 text-sm mt-1">Manage master product data, pricing, and initial stock levels.</p>
            </div>
            <div class="flex items-center gap-3">
                <div class="bg-white border border-slate-200 rounded-xl px-4 py-2.5 text-center shadow-sm min-w-[80px]">
                    <p class="text-xs font-bold text-slate-400 uppercase tracking-wide">Total</p>
                    <p class="text-xl font-bold text-slate-900">${products.size()}</p>
                </div>
                <div class="bg-white border border-slate-200 rounded-xl px-4 py-2.5 text-center shadow-sm min-w-[80px]">
                    <c:set var="lowStock" value="0"/>
                    <c:forEach var="p" items="${products}">
                        <c:if test="${p.stock lt 10}"><c:set var="lowStock" value="${lowStock + 1}"/></c:if>
                    </c:forEach>
                    <p class="text-xs font-bold text-slate-400 uppercase tracking-wide">Low Stock</p>
                    <p class="text-xl font-bold text-red-500">${lowStock}</p>
                </div>
            </div>
        </div>

        <c:if test="${not empty message}">
            <div class="mb-6 flex items-center gap-3 bg-emerald-50 border border-emerald-200 text-emerald-800 px-5 py-3.5 rounded-xl text-sm font-medium">
                <i class="bi bi-check-circle-fill text-emerald-500"></i>
                    ${message}
            </div>
        </c:if>

        <div data-list-page="admin-products" class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">

            <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
                <div>
                    <h2 class="font-bold text-slate-900">All Products</h2>
                    <p class="text-xs text-slate-400 mt-0.5" data-list-count="admin-products">${products.size()} products</p>
                </div>
                <div class="flex items-center gap-2">
                    <label class="text-xs text-slate-500 font-medium">Filter:</label>
                    <select data-list-filter="admin-products" data-filter-field="category"
                            class="text-xs border border-slate-200 bg-slate-50 rounded-lg px-3 py-1.5 text-slate-700 outline-none focus:ring-2 focus:ring-blue-500 transition">
                        <option value="">All Categories</option>
                        <c:forEach var="c" items="${categories}">
                            <option value="${fn:escapeXml(c.name)}">${c.name}</option>
                        </c:forEach>
                    </select>
                    <select data-list-filter="admin-products" data-filter-field="status"
                            class="text-xs border border-slate-200 bg-slate-50 rounded-lg px-3 py-1.5 text-slate-700 outline-none focus:ring-2 focus:ring-blue-500 transition">
                        <option value="">All Statuses</option>
                        <option value="active">Active</option>
                        <option value="inactive">Inactive</option>
                    </select>
                </div>
            </div>

            <table class="w-full text-sm" id="productTable">
                <thead>
                <tr class="bg-slate-50 border-b border-slate-200 text-xs font-bold text-slate-400 uppercase tracking-wider">
                    <th class="px-6 py-3.5 text-left">ID</th>
                    <th class="px-6 py-3.5 text-left">Product Info</th>
                    <th class="px-6 py-3.5 text-left">Category</th>
                    <th class="px-6 py-3.5 text-right">Latest Price</th>
                    <th class="px-6 py-3.5 text-right">Total Stock</th>
                    <th class="px-6 py-3.5 text-right">${staffRole eq 'ADMIN' ? 'Status' : 'Actions'}</th>
                </tr>
                </thead>
                <tbody class="divide-y divide-slate-100" id="tableBody">
                <c:forEach var="p" items="${products}">
                    <tr data-list-item data-search="${p.id} ${fn:escapeXml(p.title)} ${fn:escapeXml(p.brand)} ${fn:escapeXml(p.model)} ${fn:escapeXml(p.categoryName)}"
                        data-category="${fn:escapeXml(p.categoryName)}" data-status="${p.active ? 'active' : 'inactive'}"
                        class="hover:bg-slate-50/70 transition product-row">
                        <td class="px-6 py-4">
                            <span class="font-mono text-xs bg-slate-100 text-slate-500 px-2 py-1 rounded-lg">#${p.id}</span>
                        </td>
                        <td class="px-6 py-4">
                            <div class="flex items-center gap-3">
                                <div class="h-11 w-11 rounded-xl bg-slate-50 border border-slate-200 overflow-hidden flex-shrink-0 shadow-sm">
                                    <img src="${pageContext.request.contextPath}/uploads/products/${not empty p.imagePath ? p.imagePath : 'default.png'}"
                                         alt="${p.title}"
                                         class="w-full h-full object-cover"
                                         onerror="this.src='${pageContext.request.contextPath}/uploads/products/default.png'"/>
                                </div>
                                <div>
                                    <div class="font-semibold text-slate-900 leading-tight">${p.title}</div>
                                    <div class="text-xs text-slate-400 mt-0.5">
                                        <c:choose>
                                            <c:when test="${not empty p.brand or not empty p.model}">
                                                ${empty p.brand ? '—' : p.brand} · ${empty p.model ? '—' : p.model}
                                            </c:when>
                                            <c:otherwise>No brand / model info</c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                        </td>
                        <td class="px-6 py-4">
                            <c:choose>
                                <c:when test="${not empty p.categoryName}">
                                    <span class="inline-flex items-center px-2.5 py-1 bg-blue-50 text-blue-700 text-xs font-semibold rounded-lg">
                                            ${p.categoryName}
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="inline-flex items-center px-2.5 py-1 bg-slate-100 text-slate-400 text-xs font-semibold rounded-lg">
                                        —
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 text-right font-semibold text-slate-700">
                            <c:choose>
                                <c:when test="${not empty p.price and p.price gt 0}">LKR ${p.price}</c:when>
                                <c:otherwise><span class="text-slate-300 font-normal text-xs">—</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 text-right">
                            <c:choose>
                                <c:when test="${p.stock lt 10}">
                                    <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg text-xs font-bold bg-red-100 text-red-700">
                                        <span class="w-1.5 h-1.5 rounded-full bg-red-500"></span>
                                        ${p.stock} Units
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg text-xs font-bold bg-emerald-100 text-emerald-700">
                                        <span class="w-1.5 h-1.5 rounded-full bg-emerald-500"></span>
                                        ${p.stock} Units
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="px-6 py-4 text-right">
                            <c:choose>
                                <c:when test="${staffRole eq 'ADMIN'}">
                                    <c:choose>
                                        <c:when test="${p.active}">
                                            <span class="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-bold bg-emerald-100 text-emerald-700">Active</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-bold bg-slate-100 text-slate-500">Inactive</span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:when>
                                <c:otherwise>
                            <div class="flex items-center justify-end gap-1">
                                <button
                                        data-id="${p.id}"
                                        data-title="${p.title}"
                                        data-desc="${empty p.description ? '' : p.description}"
                                        data-brand="${empty p.brand ? '' : p.brand}"
                                        data-model="${empty p.model ? '' : p.model}"
                                        data-warranty="${empty p.warrantyMonths ? '0' : p.warrantyMonths}"
                                        data-category="${empty p.categoryName ? '' : p.categoryName}"
                                        data-price="${empty p.price ? '0' : p.price}"
                                        data-stock="${empty p.stock ? '0' : p.stock}"
                                        data-image="${empty p.imagePath ? '' : p.imagePath}"
                                        onclick="openPanelFromBtn(this)"
                                        class="inline-flex items-center gap-1.5 text-xs font-semibold text-blue-600 hover:text-blue-800 hover:bg-blue-50 px-3 py-1.5 rounded-lg transition">
                                    <i class="bi bi-pencil-square"></i> Edit
                                </button>
                                <c:choose>
                                    <c:when test="${p.active}">
                                        <button type="button"
                                                onclick="openToggleModal('${p.id}', '${p.title}', true)"
                                                class="inline-flex items-center gap-1.5 text-xs font-semibold text-green-600 hover:bg-green-50 px-3 py-1.5 rounded-lg transition">
                                            <i class="bi bi-check-circle"></i> Active
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <button type="button"
                                                onclick="openToggleModal('${p.id}', '${p.title}', false)"
                                                class="inline-flex items-center gap-1.5 text-xs font-semibold text-amber-600 hover:text-amber-800 hover:bg-amber-50 px-3 py-1.5 rounded-lg transition">
                                            <i class="bi bi-slash-circle"></i> Inactive
                                        </button>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty products}">
                    <tr id="emptyRow" data-list-empty>
                        <td colspan="6" class="px-6 py-20 text-center">
                            <div class="w-14 h-14 bg-slate-100 rounded-2xl flex items-center justify-center mx-auto mb-3">
                                <i class="bi bi-box-seam text-2xl text-slate-300"></i>
                            </div>
                            <p class="font-semibold text-slate-600">No products yet</p>
                            <c:if test="${staffRole ne 'ADMIN'}">
                                <p class="text-slate-400 text-xs mt-1 mb-4">Click "Add Product" to get started.</p>
                                <button onclick="openPanel('add')"
                                        class="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-xl text-sm font-semibold transition">
                                    <i class="bi bi-plus-lg"></i> Add Product
                                </button>
                            </c:if>
                        </td>
                    </tr>
                </c:if>
                </tbody>
            </table>

            <c:if test="${staffRole ne 'ADMIN'}">
            <div id="toggle-modal" class="fixed inset-0 bg-slate-900/50 z-50 flex items-center justify-center hidden">
                <div class="bg-white rounded-2xl p-6 w-96 shadow-xl">
                    <div id="toggle-icon-wrap" class="w-16 h-16 bg-amber-50 rounded-full flex items-center justify-center mx-auto mb-4">
                        <i id="toggle-icon" class="bi bi-slash-circle text-amber-500 text-2xl"></i>
                    </div>
                    <h3 id="toggle-modal-title" class="text-lg font-bold text-center mb-2">Change Status</h3>
                    <p id="toggle-modal-desc" class="text-slate-600 text-center mb-6 text-sm">Are you sure?</p>
                    <form action="${pageContext.request.contextPath}/admin/products" method="POST">
                        <input type="hidden" name="action" id="toggle-action" value="toggle">
                        <input type="hidden" name="id" id="toggle-id">
                        <div class="flex gap-3">
                            <button type="button" onclick="closeToggleModal()"
                                    class="flex-1 py-2.5 rounded-xl bg-slate-100 font-semibold text-sm hover:bg-slate-200 transition">Cancel</button>
                            <button type="submit" id="toggle-submit-btn"
                                    class="flex-1 py-2.5 rounded-xl text-white font-semibold text-sm bg-blue-600 hover:bg-blue-700 transition">Confirm</button>
                        </div>
                    </form>
                </div>
            </div>
            </c:if>

            <div data-list-no-results class="hidden py-12 text-center text-slate-400 text-sm">
                <i class="bi bi-search text-2xl mb-2 block"></i>
                No products match your search.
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
<div id="oc-overlay"
     class="fixed inset-0 bg-slate-900/40 backdrop-blur-sm z-40 hidden opacity-0 transition-opacity duration-300"
     onclick="closePanel()"></div>

<aside id="oc-panel"
       class="fixed inset-y-0 right-0 w-[520px] bg-white shadow-2xl z-50 flex flex-col
              transform translate-x-full transition-transform duration-300 ease-in-out">

    <div class="flex items-center gap-4 px-6 py-5 border-b border-slate-100 bg-gradient-to-r from-blue-600 to-indigo-600">
        <div class="w-10 h-10 bg-white/15 rounded-xl flex items-center justify-center flex-shrink-0">
            <i id="panel-icon" class="bi bi-plus-lg text-white text-lg"></i>
        </div>
        <div class="flex-1 min-w-0">
            <h3 id="panel-title" class="font-bold text-white text-lg leading-tight">Add New Product</h3>
            <p id="panel-sub" class="text-blue-200 text-xs mt-0.5">Fill in the details below</p>
        </div>
        <button onclick="closePanel()"
                class="w-8 h-8 rounded-lg bg-white/15 hover:bg-white/25 flex items-center justify-center text-white transition">
            <i class="bi bi-x-lg text-sm"></i>
        </button>
    </div>

    <div class="flex items-center px-6 py-4 border-b border-slate-100 bg-slate-50">
        <div class="flex items-center gap-2">
            <div id="dot1" class="w-6 h-6 rounded-full text-xs flex items-center justify-center font-bold flex-shrink-0 bg-blue-600 text-white">1</div>
            <span id="label1" class="text-xs font-semibold text-blue-700">Basic Info</span>
        </div>
        <div class="flex-1 h-px bg-slate-200 mx-3"></div>
        <div class="flex items-center gap-2">
            <div id="dot2" class="w-6 h-6 rounded-full text-xs flex items-center justify-center font-bold flex-shrink-0 bg-slate-200 text-slate-500">2</div>
            <span id="label2" class="text-xs font-medium text-slate-400">Specs & Pricing</span>
        </div>
        <div class="flex-1 h-px bg-slate-200 mx-3"></div>
        <div class="flex items-center gap-2">
            <div id="dot3" class="w-6 h-6 rounded-full text-xs flex items-center justify-center font-bold flex-shrink-0 bg-slate-200 text-slate-500">3</div>
            <span id="label3" class="text-xs font-medium text-slate-400">Review</span>
        </div>
    </div>

    <div class="flex-1 overflow-y-auto">
        <form id="productForm" action="${pageContext.request.contextPath}/admin/products"
              method="POST" enctype="multipart/form-data">
            <input type="hidden" name="action" id="form-action" value="add"/>
            <input type="hidden" name="id" id="prod-id"/>

            <div id="step1" class="p-6 space-y-5">
                <div>
                    <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-2">Product Image</label>
                    <div class="relative group cursor-pointer" onclick="document.getElementById('prod-image').click()">
                        <div id="img-preview"
                             class="w-full h-36 rounded-xl border-2 border-dashed border-slate-300 group-hover:border-blue-400 bg-slate-50 flex flex-col items-center justify-center gap-2 transition overflow-hidden">
                            <i class="bi bi-cloud-arrow-up text-3xl text-slate-300 group-hover:text-blue-400 transition" id="upload-icon"></i>
                            <p class="text-xs text-slate-400 group-hover:text-blue-500 transition" id="upload-label">Click to upload image</p>
                            <img id="preview-img" src="" alt="" class="hidden w-full h-full object-cover absolute inset-0 rounded-xl"/>
                        </div>
                        <input type="file" name="image" id="prod-image" accept="image/*" class="hidden" onchange="previewImage(this)"/>
                    </div>
                    <p class="text-xs text-slate-400 mt-1.5">PNG, JPG up to 5MB. Leave empty when editing to keep current image.</p>
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Product Title <span class="text-red-500">*</span></label>
                    <input type="text" name="title" id="prod-title" required placeholder="e.g. Samsung Galaxy S24 Ultra"
                           class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition"/>
                </div>
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Category <span class="text-red-500">*</span></label>
                        <select name="category_id" id="prod-category" required
                                class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-800 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition">
                            <option value="">Select Category</option>
                            <c:forEach var="c" items="${categories}">
                                <option value="${c.id}">${c.name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Brand <span class="text-red-500">*</span></label>
                        <input type="text" name="brand" id="prod-brand" required placeholder="e.g. Samsung"
                               class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition"/>
                    </div>
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Description</label>
                    <textarea name="description" id="prod-desc" rows="3" placeholder="Brief product description…"
                              class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition resize-none"></textarea>
                </div>
                <button type="button" onclick="goStep(2)"
                        class="w-full py-3 bg-blue-600 hover:bg-blue-700 text-white rounded-xl font-semibold text-sm transition flex items-center justify-center gap-2 shadow-md shadow-blue-600/20">
                    Next: Specs & Pricing <i class="bi bi-arrow-right"></i>
                </button>
            </div>

            <div id="step2" class="p-6 space-y-5 hidden">
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Model <span class="text-red-500">*</span></label>
                        <input type="text" name="model" id="prod-model" required placeholder="e.g. SM-S928B"
                               class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition"/>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Warranty (Months)</label>
                        <input type="number" name="warranty" id="prod-warranty" min="0" value="0"
                               class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition"/>
                    </div>
                </div>
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Price (LKR) <span class="text-red-500">*</span></label>
                        <div class="relative">
                            <span class="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400 text-xs font-bold">LKR</span>
                            <input type="number" name="price" id="prod-price" required min="0" step="0.01" value="0.00"
                                   class="w-full pl-12 pr-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition"/>
                        </div>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-slate-600 uppercase tracking-wider mb-1.5">Initial Stock <span class="text-red-500">*</span></label>
                        <div class="relative">
                            <input type="number" name="stock" id="prod-stock" required min="0" value="0"
                                   class="w-full px-4 py-2.5 border border-slate-200 rounded-xl bg-slate-50 text-slate-900 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-blue-400 focus:bg-white text-sm transition"/>
                            <span class="absolute right-3.5 top-1/2 -translate-y-1/2 text-slate-400 text-xs">units</span>
                        </div>
                    </div>
                </div>
                <div id="stock-hint" class="hidden rounded-xl p-3.5 border text-xs font-medium flex items-center gap-2"></div>
                <div class="flex gap-3 pt-2">
                    <button type="button" onclick="goStep(1)"
                            class="flex-1 py-3 border border-slate-200 text-slate-600 hover:bg-slate-50 rounded-xl font-semibold text-sm transition flex items-center justify-center gap-2">
                        <i class="bi bi-arrow-left"></i> Back
                    </button>
                    <button type="button" onclick="goStep(3)"
                            class="flex-1 py-3 bg-blue-600 hover:bg-blue-700 text-white rounded-xl font-semibold text-sm transition flex items-center justify-center gap-2 shadow-md shadow-blue-600/20">
                        Review <i class="bi bi-arrow-right"></i>
                    </button>
                </div>
            </div>

            <div id="step3" class="p-6 space-y-5 hidden">
                <div class="bg-slate-50 border border-slate-200 rounded-2xl p-5 space-y-4">
                    <h4 class="text-xs font-bold text-slate-500 uppercase tracking-widest">Review Before Saving</h4>
                    <div class="flex items-center gap-4">
                        <div class="w-16 h-16 rounded-xl border border-slate-200 bg-white overflow-hidden flex-shrink-0">
                            <img id="review-img" src="" alt="" class="w-full h-full object-cover hidden"/>
                            <div id="review-img-placeholder" class="w-full h-full flex items-center justify-center">
                                <i class="bi bi-image text-2xl text-slate-300"></i>
                            </div>
                        </div>
                        <div>
                            <p id="rv-title" class="font-bold text-slate-900 text-base">—</p>
                            <p id="rv-brand-model" class="text-xs text-slate-400 mt-0.5">—</p>
                        </div>
                    </div>
                    <div class="grid grid-cols-2 gap-3 text-sm">
                        <div class="bg-white border border-slate-200 rounded-xl p-3">
                            <p class="text-xs text-slate-400 mb-0.5">Category</p>
                            <p id="rv-category" class="font-semibold text-slate-800">—</p>
                        </div>
                        <div class="bg-white border border-slate-200 rounded-xl p-3">
                            <p class="text-xs text-slate-400 mb-0.5">Warranty</p>
                            <p id="rv-warranty" class="font-semibold text-slate-800">—</p>
                        </div>
                        <div class="bg-white border border-slate-200 rounded-xl p-3">
                            <p class="text-xs text-slate-400 mb-0.5">Price</p>
                            <p id="rv-price" class="font-bold text-blue-700">—</p>
                        </div>
                        <div class="bg-white border border-slate-200 rounded-xl p-3">
                            <p class="text-xs text-slate-400 mb-0.5">Initial Stock</p>
                            <p id="rv-stock" class="font-semibold text-slate-800">—</p>
                        </div>
                    </div>
                    <div class="bg-white border border-slate-200 rounded-xl p-3">
                        <p class="text-xs text-slate-400 mb-0.5">Description</p>
                        <p id="rv-desc" class="text-slate-700 text-sm leading-relaxed">—</p>
                    </div>
                </div>
                <div class="flex gap-3">
                    <button type="button" onclick="goStep(2)"
                            class="flex-1 py-3 border border-slate-200 text-slate-600 hover:bg-slate-50 rounded-xl font-semibold text-sm transition flex items-center justify-center gap-2">
                        <i class="bi bi-arrow-left"></i> Edit
                    </button>
                    <button type="submit"
                            class="flex-1 py-3 bg-blue-600 hover:bg-blue-700 text-white rounded-xl font-semibold text-sm transition flex items-center justify-center gap-2 shadow-md shadow-blue-600/20">
                        <i class="bi bi-check2-circle"></i> <span id="submit-label">Save Product</span>
                    </button>
                </div>
            </div>

        </form>
    </div>
</aside>
 </c:if>

<script>
    function openToggleModal(id, title, isCurrentlyActive) {
        document.getElementById('toggle-id').value = id;
        if (isCurrentlyActive) {
            document.getElementById('toggle-action').value = 'deactivate';
            document.getElementById('toggle-modal-title').innerText = 'Deactivate Product';
            document.getElementById('toggle-modal-desc').innerHTML = '<strong class="text-slate-800">' + title + '</strong> will be hidden from the storefront.';
            document.getElementById('toggle-icon-wrap').className = 'w-16 h-16 bg-amber-50 rounded-full flex items-center justify-center mx-auto mb-4';
            document.getElementById('toggle-icon').className = 'bi bi-slash-circle text-amber-500 text-2xl';
            document.getElementById('toggle-submit-btn').className = 'flex-1 py-2.5 rounded-xl text-white font-semibold text-sm bg-amber-500 hover:bg-amber-600 transition';
            document.getElementById('toggle-submit-btn').innerText = 'Deactivate';
        } else {
            document.getElementById('toggle-action').value = 'activate';
            document.getElementById('toggle-modal-title').innerText = 'Activate Product';
            document.getElementById('toggle-modal-desc').innerHTML = '<strong class="text-slate-800">' + title + '</strong> will be visible on the storefront.';
            document.getElementById('toggle-icon-wrap').className = 'w-16 h-16 bg-green-50 rounded-full flex items-center justify-center mx-auto mb-4';
            document.getElementById('toggle-icon').className = 'bi bi-check-circle text-green-500 text-2xl';
            document.getElementById('toggle-submit-btn').className = 'flex-1 py-2.5 rounded-xl text-white font-semibold text-sm bg-green-600 hover:bg-green-700 transition';
            document.getElementById('toggle-submit-btn').innerText = 'Activate';
        }
        document.getElementById('toggle-modal').classList.remove('hidden');
    }

    function closeToggleModal() {
        document.getElementById('toggle-modal').classList.add('hidden');
    }

    function openPanelFromBtn(btn) {
        openPanel('update', btn.dataset.id, btn.dataset.title, btn.dataset.desc,
            btn.dataset.brand, btn.dataset.model, btn.dataset.warranty, btn.dataset.category,
            btn.dataset.price, btn.dataset.stock, btn.dataset.image);
    }

    function openPanel(mode, id = '', title = '', desc = '', brand = '', model = '', warranty = '0', catName = '', price = '0', stock = '0', imagePath = '') {
        const isAdd = mode === 'add';
        document.getElementById('panel-title').innerText = isAdd ? 'Add New Product' : 'Edit Product';
        document.getElementById('panel-sub').innerText = isAdd ? 'Fill in the details below' : 'Editing #' + id;
        document.getElementById('panel-icon').className = isAdd ? 'bi bi-plus-lg text-white text-lg' : 'bi bi-pencil-square text-white text-lg';
        document.getElementById('submit-label').innerText = isAdd ? 'Save Product' : 'Update Product';
        document.getElementById('form-action').value = isAdd ? 'add' : 'update';
        document.getElementById('prod-id').value = id;
        document.getElementById('prod-title').value = title;
        document.getElementById('prod-desc').value = desc;
        document.getElementById('prod-brand').value = brand;
        document.getElementById('prod-model').value = model;
        document.getElementById('prod-warranty').value = warranty;
        document.getElementById('prod-price').value = price;
        document.getElementById('prod-stock').value = stock;
        document.getElementById('prod-image').value = '';

        const previewImg   = document.getElementById('preview-img');
        const uploadIcon   = document.getElementById('upload-icon');
        const uploadLabel  = document.getElementById('upload-label');

        if (!isAdd && imagePath) {
            previewImg.src = '${pageContext.request.contextPath}/uploads/products/' + imagePath;
            previewImg.classList.remove('hidden');
            uploadIcon.classList.add('hidden');
            uploadLabel.innerText = 'Click to replace image';
        } else {
            previewImg.src = '';
            previewImg.classList.add('hidden');
            uploadIcon.classList.remove('hidden');
            uploadLabel.innerText = 'Click to upload image';
        }

        const catSelect = document.getElementById('prod-category');
        if (!isAdd) {
            for (let i = 0; i < catSelect.options.length; i++) {
                if (catSelect.options[i].text === catName) {
                    catSelect.selectedIndex = i;
                    break;
                }
            }
        } else {
            catSelect.selectedIndex = 0;
        }

        goStep(1);
        document.getElementById('oc-overlay').classList.remove('hidden');
        setTimeout(() => {
            document.getElementById('oc-overlay').classList.remove('opacity-0');
            document.getElementById('oc-panel').classList.remove('translate-x-full');
        }, 10);
    }

    function closePanel() {
        document.getElementById('oc-panel').classList.add('translate-x-full');
        document.getElementById('oc-overlay').classList.add('opacity-0');
        setTimeout(() => document.getElementById('oc-overlay').classList.add('hidden'), 300);
    }

    function goStep(n) {
        [1, 2, 3].forEach(i => {
            document.getElementById('step' + i).classList.toggle('hidden', i !== n);
            const dot = document.getElementById('dot' + i);
            const label = document.getElementById('label' + i);
            if (i < n) {
                dot.className = 'w-6 h-6 rounded-full text-xs flex items-center justify-center font-bold flex-shrink-0 bg-emerald-500 text-white';
                label.className = 'text-xs font-semibold text-emerald-600';
            } else if (i === n) {
                dot.className = 'w-6 h-6 rounded-full text-xs flex items-center justify-center font-bold flex-shrink-0 bg-blue-600 text-white';
                label.className = 'text-xs font-semibold text-blue-700';
            } else {
                dot.className = 'w-6 h-6 rounded-full text-xs flex items-center justify-center font-bold flex-shrink-0 bg-slate-200 text-slate-500';
                label.className = 'text-xs font-medium text-slate-400';
            }
        });

        if (n === 2) {
            const stock = parseInt(document.getElementById('prod-stock')?.value || 0);
            showStockHint(stock);
        }

        if (n === 3) {
            const catSel = document.getElementById('prod-category');
            document.getElementById('rv-title').innerText = document.getElementById('prod-title').value || '—';
            document.getElementById('rv-brand-model').innerText = (document.getElementById('prod-brand').value || '') + ' · ' + (document.getElementById('prod-model').value || '');
            document.getElementById('rv-category').innerText = catSel.options[catSel.selectedIndex]?.text || '—';
            document.getElementById('rv-warranty').innerText = (document.getElementById('prod-warranty').value || '0') + ' months';
            document.getElementById('rv-price').innerText = 'LKR ' + (parseFloat(document.getElementById('prod-price')?.value || 0).toFixed(2));
            document.getElementById('rv-stock').innerText = (document.getElementById('prod-stock')?.value || '0') + ' units';
            document.getElementById('rv-desc').innerText = document.getElementById('prod-desc').value || 'No description.';

            const prevImg = document.getElementById('preview-img');
            const rvImg = document.getElementById('review-img');
            if (!prevImg.classList.contains('hidden') && prevImg.src) {
                rvImg.src = prevImg.src;
                rvImg.classList.remove('hidden');
                document.getElementById('review-img-placeholder').classList.add('hidden');
            } else {
                rvImg.classList.add('hidden');
                document.getElementById('review-img-placeholder').classList.remove('hidden');
            }
        }
    }

    function showStockHint(val) {
        const hint = document.getElementById('stock-hint');
        if (!hint) return;
        if (val < 10) {
            hint.className = 'rounded-xl p-3.5 border text-xs font-medium flex items-center gap-2 bg-red-50 border-red-200 text-red-700';
            hint.innerHTML = '<i class="bi bi-exclamation-triangle-fill"></i> Low stock warning: items below 10 units are flagged.';
            hint.classList.remove('hidden');
        } else {
            hint.classList.add('hidden');
        }
    }

    document.getElementById('prod-stock')?.addEventListener('input', function () {
        showStockHint(parseInt(this.value || 0));
    });

    function previewImage(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = e => {
                const img = document.getElementById('preview-img');
                img.src = e.target.result;
                img.classList.remove('hidden');
                document.getElementById('upload-icon').classList.add('hidden');
                document.getElementById('upload-label').innerText = input.files[0].name;
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

</script>
<script src="${pageContext.request.contextPath}/js/list-tools.js"></script>
</body>
</html>
