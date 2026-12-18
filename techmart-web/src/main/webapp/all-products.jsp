<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="header.jsp" %>

<div class="max-w-7xl mx-auto px-6 lg:px-8 py-16">
    <div class="mb-10 flex flex-col md:flex-row md:items-center justify-between gap-6">
        <div>
            <h2 class="text-3xl lg:text-4xl font-bold text-slate-900">All Products</h2>
            <p class="text-slate-500 mt-2">Browse through our entire collection of premium gadgets.</p>
        </div>

        <div class="flex flex-col sm:flex-row gap-3 w-full md:w-auto">
        <div class="relative w-full md:w-96">
            <input type="search" data-list-search="store-products" placeholder="Search products..."
                   class="w-full pl-12 pr-4 py-3 bg-white border border-slate-200 rounded-xl focus:ring-2 focus:ring-indigo-500 focus:outline-none transition shadow-sm">
            <svg class="absolute left-4 top-3.5 h-5 w-5 text-slate-400" fill="none" stroke="currentColor"
                 viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                      d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"></path>
            </svg>
        </div>
            <select data-list-filter="store-products" data-filter-field="category"
                    class="w-full sm:w-48 px-4 py-3 bg-white border border-slate-200 rounded-xl focus:ring-2 focus:ring-indigo-500 focus:outline-none transition shadow-sm">
                <option value="">All Categories</option>
                <c:forEach var="category" items="${categories}">
                    <option value="${fn:escapeXml(category.name)}">${category.name}</option>
                </c:forEach>
            </select>
            <select data-list-filter="store-products" data-filter-field="stockstatus"
                    class="w-full sm:w-44 px-4 py-3 bg-white border border-slate-200 rounded-xl focus:ring-2 focus:ring-indigo-500 focus:outline-none transition shadow-sm">
                <option value="">All Stock</option>
                <option value="available">In Stock</option>
                <option value="out-of-stock">Out of Stock</option>
            </select>
        </div>
    </div>

    <div data-list-page="store-products">
    <div id="productGrid" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        <c:forEach var="p" items="${products}">
            <div data-list-item data-search="${fn:escapeXml(p.title)} ${fn:escapeXml(p.brand)} ${fn:escapeXml(p.model)} ${fn:escapeXml(p.categoryName)}"
                 data-category="${fn:escapeXml(p.categoryName)}"
                 data-stockstatus="${p.stock == 0 ? 'out-of-stock' : 'available'}"
                 class="product-card bg-white rounded-2xl border border-slate-200 hover:border-indigo-300 hover:shadow-xl transition-all duration-300 group overflow-hidden flex flex-col ${p.stock == 0 ? 'opacity-70 grayscale-[0.4]' : ''}">

                <div class="relative h-48 overflow-hidden bg-slate-100">
                    <img src="${pageContext.request.contextPath}/uploads/products/${p.imagePath}"
                         alt="${p.title}"
                         class="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
                         onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/products/default.png';">

                    <c:choose>
                        <c:when test="${p.stock == 0}">
                            <div class="absolute top-3 left-3 bg-red-500 text-white text-xs font-bold px-2.5 py-1 rounded-full">Out of Stock</div>
                        </c:when>
                        <c:when test="${p.stock < 10}">
                            <div class="absolute top-3 left-3 bg-amber-500 text-white text-xs font-bold px-2.5 py-1 rounded-full">Low Stock</div>
                        </c:when>
                        <c:otherwise>
                            <div class="absolute top-3 left-3 bg-green-500 text-white text-xs font-bold px-2.5 py-1 rounded-full">In Stock</div>
                        </c:otherwise>
                    </c:choose>

                    <c:if test="${not empty p.categoryName}">
                        <div class="absolute top-3 right-3 bg-white/90 backdrop-blur text-slate-700 text-xs font-semibold px-2.5 py-1 rounded-full">
                                ${p.categoryName}
                        </div>
                    </c:if>
                </div>

                <div class="p-5 flex-grow">
                    <h3 class="product-name text-base font-bold text-slate-900 truncate">${p.title}</h3>

                    <p class="text-xs text-slate-400 mt-0.5">
                        <c:choose>
                            <c:when test="${not empty p.brand or not empty p.model}">
                                ${empty p.brand ? '—' : p.brand}<c:if test="${not empty p.model}"> · ${p.model}</c:if>
                            </c:when>
                            <c:otherwise>No brand info</c:otherwise>
                        </c:choose>
                    </p>

                    <p class="text-indigo-600 font-bold text-xl mt-2">
                        LKR <fmt:formatNumber value="${p.price}" pattern="#,##0.00"/>
                    </p>

                    <c:if test="${not empty p.warrantyMonths and p.warrantyMonths > 0}">
                        <div class="inline-flex items-center gap-1.5 mt-2 bg-indigo-50 text-indigo-600 text-xs font-semibold px-2.5 py-1 rounded-full">
                            <i class="fas fa-shield-halved text-[10px]"></i>
                                ${p.warrantyMonths} month warranty
                        </div>
                    </c:if>

                    <div class="mt-4">
                        <div class="flex justify-between text-xs mb-1">
                            <span class="${p.stock < 10 ? 'text-rose-600 font-bold' : 'text-slate-400'}">
                                    ${p.stock == 0 ? 'Out of Stock' : (p.stock < 10 ? 'Low Stock' : 'In Stock')}
                            </span>
                            <span id="stock-${p.id}" class="font-medium text-slate-600">${p.stock} units</span>
                        </div>
                        <div class="w-full bg-slate-100 rounded-full h-1.5">
                            <div class="h-1.5 rounded-full transition-all duration-300 ${p.stock < 10 ? 'bg-rose-500' : 'bg-emerald-500'}"
                                 style="width:${p.stock > 100 ? 100 : (p.stock < 0 ? 0 : p.stock)}%"></div>
                        </div>
                    </div>
                </div>

                <div class="px-5 pb-5 space-y-2">
                    <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}"
                       class="block w-full text-center py-2.5 rounded-xl font-semibold transition text-sm ${p.stock == 0 ? 'bg-slate-200 cursor-not-allowed text-slate-400 pointer-events-none' : 'bg-indigo-600 hover:bg-indigo-700 text-white'}">
                            ${p.stock == 0 ? 'Unavailable' : 'Buy Now'}
                    </a>
                    <button type="button"
                        ${p.stock == 0 ? 'disabled' : ''}
                            data-product-id="${p.id}"
                            data-product-title="${fn:escapeXml(p.title)}"
                            onclick="addToCartAjax(this)"
                            class="w-full py-2.5 rounded-xl font-semibold transition text-sm flex items-center justify-center gap-2 ${p.stock == 0 ? 'bg-slate-200 text-slate-400 cursor-not-allowed' : 'bg-slate-900 hover:bg-slate-700 text-white'}">
                        <i class="fas fa-cart-plus"></i>${p.stock == 0 ? 'Out of Stock' : 'Add to Cart'}
                    </button>
                </div>
            </div>
        </c:forEach>
    </div>

    <div data-list-empty class="text-center py-20">
        <p class="text-slate-500 text-xl">No products available at the moment.</p>
    </div>
    <div data-list-no-results class="hidden text-center py-16">
        <p class="text-slate-500 text-lg">No products match your search.</p>
    </div>
    <div data-list-pagination class="mt-8 flex flex-col sm:flex-row items-center justify-between gap-4">
        <p data-list-count="store-products" class="text-sm text-slate-500"></p>
        <div class="flex items-center gap-3">
            <label class="text-sm text-slate-500">Rows:
                <select data-list-page-size class="ml-1 border border-slate-200 rounded-lg px-2 py-1.5 bg-white">
                    <option value="10">10</option><option value="25">25</option><option value="50">50</option>
                </select>
            </label>
            <button type="button" data-page-action="prev" class="px-3 py-1.5 border border-slate-200 rounded-lg disabled:opacity-40">Previous</button>
            <span data-page-info class="text-sm text-slate-600 min-w-12 text-center"></span>
            <button type="button" data-page-action="next" class="px-3 py-1.5 border border-slate-200 rounded-lg disabled:opacity-40">Next</button>
        </div>
    </div>
    </div>
</div>

<div id="toastContainer" class="fixed top-5 right-5 z-[9999] space-y-2"></div>

<script>
    function showToast(message, type = "success") {
        const container = document.getElementById("toastContainer");
        const toast = document.createElement("div");

        const borderColor = (type === 'success') ? 'border-green-500' : 'border-red-500';
        const bgColor = (type === 'success') ? 'bg-green-500' : 'bg-red-500';
        const iconClass = (type === 'success') ? 'fa-check' : 'fa-times';

        toast.className = "pointer-events-auto flex items-center gap-3 bg-white border " + borderColor + " text-slate-700 px-5 py-3 rounded-lg shadow-lg min-w-[250px]";
        toast.innerHTML = '<div class="w-6 h-6 rounded-full ' + bgColor + ' flex items-center justify-center"><i class="fas ' + iconClass + ' text-white text-xs"></i></div><span>' + message + '</span>';

        container.appendChild(toast);

        setTimeout(() => {
            toast.style.opacity = "0";
            toast.style.transform = "translateY(-10px)";
            toast.style.transition = "all 0.3s ease";
            setTimeout(() => toast.remove(), 300);
        }, 2500);
    }

    function addToCartAjax(btn) {
        const productId = btn.dataset.productId;
        const originalHTML = btn.innerHTML;
        btn.disabled = true;
        btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Adding...';

        const params = new URLSearchParams();
        params.append("action", "add");
        params.append("productId", productId);

        fetch("${pageContext.request.contextPath}/CartServlet", {
            method: "POST",
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: params.toString()
        })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    showToast(data.message, "success");
                    const cartCount = document.getElementById("cartCount");
                    if (cartCount) cartCount.innerText = data.cartTotal;
                    btn.innerHTML = '<i class="fas fa-check"></i> Added';
                    btn.classList.replace("bg-slate-900", "bg-green-600");
                    setTimeout(() => {
                        btn.innerHTML = originalHTML;
                        btn.classList.replace("bg-green-600", "bg-slate-900");
                        btn.disabled = false;
                    }, 1500);
                } else {
                    showToast(data.message, "error");
                    btn.innerHTML = originalHTML;
                    btn.disabled = false;
                }
            })
            .catch(() => {
                showToast("Network error", "error");
                btn.innerHTML = originalHTML;
                btn.disabled = false;
            });
    }

    const socket = new WebSocket("ws://" + window.location.host + "/techmart/stock-updates");

    socket.onmessage = function (event) {
        const data = event.data.split(":");
        const pid = data[0];
        const newStock = data[1];

        const elements = document.querySelectorAll(`[id='stock-\${pid}']`);
        elements.forEach(el => {
            el.innerText = newStock + " units";
        });
    };
</script>
<script src="${pageContext.request.contextPath}/js/list-tools.js"></script>
</body>
</html>
