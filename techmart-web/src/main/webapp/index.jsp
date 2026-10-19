<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="header.jsp" %>

<div class="max-w-7xl mx-auto px-6 lg:px-8 pt-12 pb-4">
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
        <div class="lg:col-span-7 space-y-6">
            <h1 class="text-5xl lg:text-6xl font-extrabold text-slate-950 tracking-tight leading-tight">
                Modern gadgets for <br>
                <span class="text-indigo-600">the digital age</span>
            </h1>
            <p class="text-lg text-slate-500 max-w-lg leading-relaxed">
                Experience seamless tech shopping with TechMart. Secure, fast,
                and intuitive marketplace designed for today's tech enthusiasts.
            </p>
            <div class="flex flex-wrap gap-4 pt-2">
                <a href="${pageContext.request.contextPath}/SignUp.jsp"
                   class="bg-indigo-600 hover:bg-indigo-700 text-white px-8 py-3.5 rounded-xl font-semibold transition shadow-lg shadow-indigo-600/20">
                    Get Started
                </a>
            </div>
        </div>
        <div class="lg:col-span-5">
            <div class="overflow-hidden rounded-3xl shadow-2xl shadow-slate-200 border border-slate-100">
                <img src="${pageContext.request.contextPath}/resources/images/indexPage.jpg"
                     alt="TechMart"
                     class="w-full h-[420px] object-cover">
            </div>
        </div>
    </div>
</div>

<hr class="border-slate-200 max-w-7xl mx-auto px-6 lg:px-8 my-10">

<div id="products" class="max-w-7xl mx-auto px-6 lg:px-8 pt-12 pb-20">
    <div class="mb-12 text-center">
        <h2 class="text-3xl lg:text-4xl font-bold text-slate-900">Popular Products</h2>
        <p class="text-slate-500 mt-2">Check out our trending tech gadgets this week.</p>
    </div>

    <c:if test="${empty products}">
        <p class="text-center text-slate-500 text-lg">No products found in the database.</p>
    </c:if>

    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        <c:forEach var="p" items="${products}">
            <div class="bg-white rounded-2xl border border-slate-200 hover:border-indigo-300 hover:shadow-xl transition-all duration-300 group overflow-hidden flex flex-col ${p.stock == 0 ? 'opacity-70 grayscale-[0.4]' : ''}">

                <!-- Image -->
                <div class="relative h-48 overflow-hidden bg-slate-100">
                    <img src="${pageContext.request.contextPath}/uploads/products/${p.imagePath}"
                         alt="${p.title}"
                         class="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
                         onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/products/default.png';">

                    <!-- Stock badge -->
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

                    <!-- Category badge -->
                    <c:if test="${not empty p.categoryName}">
                        <div class="absolute top-3 right-3 bg-white/90 backdrop-blur text-slate-700 text-xs font-semibold px-2.5 py-1 rounded-full">
                                ${p.categoryName}
                        </div>
                    </c:if>
                </div>

                <!-- Info -->
                <div class="p-5 flex-grow">
                    <h3 class="text-base font-bold text-slate-900 truncate">${p.title}</h3>

                    <!-- Brand / Model -->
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

                    <!-- Warranty -->
                    <c:if test="${not empty p.warrantyMonths and p.warrantyMonths > 0}">
                        <div class="inline-flex items-center gap-1.5 mt-2 bg-indigo-50 text-indigo-600 text-xs font-semibold px-2.5 py-1 rounded-full">
                            <i class="fas fa-shield-halved text-[10px]"></i>
                                ${p.warrantyMonths} month warranty
                        </div>
                    </c:if>

                    <!-- Stock bar -->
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

                <!-- Actions -->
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

    <div class="text-center mt-12">
        <a href="${pageContext.request.contextPath}/all-products"
           class="inline-flex items-center px-8 py-3 rounded-xl border border-slate-900 text-slate-900 font-semibold hover:bg-slate-900 hover:text-white transition duration-300">
            See All Products
        </a>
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
        document.querySelectorAll(`[id='stock-${pid}']`).forEach(el => {
            el.innerText = newStock + " units";
        });
    };
</script>
</body>
</html>